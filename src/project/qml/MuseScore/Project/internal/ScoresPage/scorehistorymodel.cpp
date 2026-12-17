/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-Studio-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2026 Vivace Music Consultancy
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

#include "scorehistorymodel.h"

#include <QLocale>

#include "translation.h"
#include "log.h"

using namespace mu::project;
using namespace muse;
using namespace muse::cloud;

static const char* COMMIT_ID("id");
static const char* COMMIT_BRANCH("branch");
static const char* COMMIT_AUTHOR("authorName");
static const char* COMMIT_MESSAGE("message");
static const char* COMMIT_CREATED_AT("createdAtLabel");
static const char* COMMIT_REVISION_ID("revisionId");
static const char* COMMIT_SIZE("sizeLabel");
static const char* COMMIT_DEVICE("deviceLabel");
static const char* COMMIT_IS_HEAD("isHead");

static const char* BRANCH_NAME("branch");
static const char* BRANCH_STATUS("status");

ScoreHistoryModel::ScoreHistoryModel(QObject* parent)
    : QObject(parent), Contextable(muse::iocCtxForQmlObject(this))
{
}

bool ScoreHistoryModel::loading() const
{
    return m_loading;
}

bool ScoreHistoryModel::busy() const
{
    return m_busy;
}

QString ScoreHistoryModel::errorText() const
{
    return m_errorText;
}

QVariantList ScoreHistoryModel::commits() const
{
    return m_commits;
}

QVariantList ScoreHistoryModel::branches() const
{
    return m_branches;
}

QVariantMap ScoreHistoryModel::commitToMap(const ScoreHistoryEntry& entry) const
{
    QVariantMap obj;
    obj[COMMIT_ID] = entry.id;
    obj[COMMIT_BRANCH] = entry.branch;
    obj[COMMIT_AUTHOR] = entry.authorName;
    obj[COMMIT_MESSAGE] = entry.message;
    obj[COMMIT_CREATED_AT] = QLocale().toString(entry.createdAt.toLocalTime(), QLocale::ShortFormat);
    obj[COMMIT_REVISION_ID] = entry.revisionId;
    obj[COMMIT_SIZE] = entry.sizeLabel;
    obj[COMMIT_DEVICE] = entry.deviceLabel;
    obj[COMMIT_IS_HEAD] = entry.isHead;
    return obj;
}

void ScoreHistoryModel::setBusy(bool busy)
{
    if (m_busy == busy) {
        return;
    }

    m_busy = busy;
    emit busyChanged();
}

void ScoreHistoryModel::load(int scoreId)
{
    if (scoreId <= 0) {
        return;
    }

    m_scoreId = scoreId;
    m_loading = true;
    emit loadingChanged();
    m_errorText.clear();
    emit errorTextChanged();

    museScoreComService()->downloadScoreHistory(scoreId)
    .onResolve(this, [this](const ScoreHistoryList& list) {
        m_loading = false;
        emit loadingChanged();

        QVariantList commits;
        commits.reserve(static_cast<int>(list.size()));
        for (const ScoreHistoryEntry& entry : list) {
            commits.append(commitToMap(entry));
        }

        m_commits = std::move(commits);
        emit commitsChanged();

        museScoreComService()->downloadScoreBranches(m_scoreId)
        .onResolve(this, [this](const ScoreBranchList& branchesList) {
            QVariantList branches;

            for (const ScoreBranchEntry& entry : branchesList) {
                QVariantMap branch;
                branch[BRANCH_NAME] = entry.branch;
                branch[BRANCH_STATUS] = entry.status;
                branches.append(branch);
            }

            if (branches.isEmpty()) {
                // Fall back to a main-only indicator so the dialog still renders.
                QVariantMap mainBranch;
                mainBranch[BRANCH_NAME] = "main";
                mainBranch[BRANCH_STATUS] = "active";
                branches.append(mainBranch);
            } else {
                // Move main to the front so the branch indicator reads naturally.
                for (int i = 0; i < branches.size(); ++i) {
                    if (branches.at(i).toMap().value(BRANCH_NAME).toString() == "main") {
                        QVariantMap mainBranch = branches.takeAt(i).toMap();
                        branches.prepend(mainBranch);
                        break;
                    }
                }
            }

            m_branches = std::move(branches);
            emit branchesChanged();
        })
        .onReject(this, [this](int code, const std::string& err) {
            LOGE() << "Failed to load score branches: [" << code << "] " << err;

            // Fall back to a main-only indicator so the dialog still renders.
            QVariantList branches;
            QVariantMap mainBranch;
            mainBranch[BRANCH_NAME] = "main";
            mainBranch[BRANCH_STATUS] = "active";
            branches.append(mainBranch);

            m_branches = std::move(branches);
            emit branchesChanged();
        });
    })
    .onReject(this, [this](int code, const std::string& err) {
        m_loading = false;
        emit loadingChanged();

        m_commits.clear();
        m_branches.clear();
        emit commitsChanged();
        emit branchesChanged();

        m_errorText = muse::qtrc("project/cloud", "Could not load the version history. Please try again later.");
        emit errorTextChanged();

        LOGE() << "Failed to load score history: [" << code << "] " << err;
    });
}

void ScoreHistoryModel::restoreRevision(int revisionId)
{
    if (m_scoreId <= 0 || revisionId <= 0 || m_busy) {
        return;
    }

    setBusy(true);

    museScoreComService()->restoreScoreRevision(m_scoreId, revisionId)
    .onResolve(this, [this](const Ret& ret) {
        setBusy(false);

        if (!ret) {
            LOGE() << "Failed to restore revision: " << ret.toString();
            emit operationFinished(false, QStringLiteral("restore"),
                                   muse::qtrc("project/cloud", "The revision could not be restored. Please try again later."));
            return;
        }

        emit operationFinished(true, QStringLiteral("restore"),
                               muse::qtrc("project/cloud", "Revision restored. The restored content is now the newest version."));
        load(m_scoreId);
    });
}

void ScoreHistoryModel::mergeBranch(const QString& branch)
{
    if (m_scoreId <= 0 || branch.isEmpty() || m_busy) {
        return;
    }

    setBusy(true);

    museScoreComService()->mergeBranch(m_scoreId, branch)
    .onResolve(this, [this, branch](const Ret& ret) {
        setBusy(false);

        if (!ret) {
            LOGE() << "Failed to merge branch: " << ret.toString();
            emit operationFinished(false, QStringLiteral("merge"),
                                   muse::qtrc("project/cloud", "The branch could not be merged. Please try again later."));
            return;
        }

        emit operationFinished(true, QStringLiteral("merge"), branch);
        load(m_scoreId);
    });
}
