/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-CLA-applies
 *
 * MuseScore
 * Music Composition & Notation
 *
 * Copyright (C) 2025 Vivace Music Consultancy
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

#pragma once

#include <QUrl>

#include "modularity/imoduleinterface.h"
#include "async/promise.h"
#include "progress.h"

#include "cloud/cloudtypes.h"
#include "cloud/iauthorizationservice.h"

#include "imusescorecomconvertservice.h"

class QIODevice;
class QString;

using DevicePtr = std::shared_ptr<QIODevice>;

namespace muse::cloud {
class IMuseScoreComService : MODULE_CONTEXT_INTERFACE
{
    INTERFACE_ID(IMuseScoreComService)

public:
    virtual ~IMuseScoreComService() = default;

    virtual IAuthorizationServicePtr authorization() = 0;

    virtual IMuseScoreComConvertServicePtr convert() = 0;

    virtual QUrl scoreManagerUrl() const = 0;

    virtual ProgressPtr uploadScore(DevicePtr scoreData, const QString& title, cloud::Visibility visibility = cloud::Visibility::Private,
                                    const QUrl& sourceUrl = QUrl(), int revisionId = 0) = 0;
    virtual ProgressPtr uploadAudio(DevicePtr audioData, const QString& audioFormat, const QUrl& sourceUrl) = 0;

    virtual RetVal<ScoreInfo> downloadScoreInfo(const QUrl& sourceUrl) = 0;
    virtual RetVal<ScoreInfo> downloadScoreInfo(int scoreId) = 0;

    /// The MuseScore.com API is a so-called paginated API, which means that
    /// you don't request all scores at once, but you request them in batches.
    /// It is similar to e.g. the list of issues on GitHub: you don't have one
    /// big list of all issues, but you have many pages, with 25 issues per page.
    virtual async::Promise<ScoresList> downloadScoresList(int scoresPerBatch, int batchNumber) = 0;

    // Scores shared with the current account (collaborator view).
    virtual async::Promise<ScoresList> downloadSharedScoresList(int scoresPerBatch, int batchNumber) = 0;

    virtual ProgressPtr downloadScore(int scoreId, DevicePtr scoreData, const QString& hash = QString(),
                                      const QString& secret = QString()) = 0;

    virtual async::Promise<Ret> deleteScore(int scoreId) = 0;

    /// Saved versions (commits) of a cloud score, newest first.
    virtual async::Promise<ScoreHistoryList> downloadScoreHistory(int scoreId) = 0;

    /// Branches of a cloud score's history with their merge status.
    virtual async::Promise<ScoreBranchList> downloadScoreBranches(int scoreId) = 0;

    /// Creates a new commit whose content equals the given old revision.
    /// Never deletes or rewrites existing commits.
    virtual async::Promise<Ret> restoreScoreRevision(int scoreId, int revisionId) = 0;

    /// Marks a conflict branch as merged (label only; commits are untouched).
    virtual async::Promise<Ret> mergeBranch(int scoreId, const QString& branch) = 0;
};
}
