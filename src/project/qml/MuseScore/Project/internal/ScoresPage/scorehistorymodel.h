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

#pragma once

#include <qqmlintegration.h>

#include <QVariantList>

#include "modularity/ioc.h"
#include "async/asyncable.h"

#include "cloud/musescorecom/imusescorecomservice.h"

namespace mu::project {
/// Loads the saved-version history (commits) and branch list of a cloud score
/// and exposes restore/merge actions for the version history dialog.
class ScoreHistoryModel : public QObject, public muse::async::Asyncable, public muse::Contextable
{
    Q_OBJECT

    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(QString errorText READ errorText NOTIFY errorTextChanged)
    Q_PROPERTY(QVariantList commits READ commits NOTIFY commitsChanged)
    Q_PROPERTY(QVariantList branches READ branches NOTIFY branchesChanged)

    QML_ELEMENT

    muse::ContextInject<muse::cloud::IMuseScoreComService> museScoreComService = { this };

public:
    explicit ScoreHistoryModel(QObject* parent = nullptr);

    bool loading() const;
    bool busy() const;
    QString errorText() const;

    QVariantList commits() const;
    QVariantList branches() const;

    Q_INVOKABLE void load(int scoreId);
    Q_INVOKABLE void restoreRevision(int revisionId);
    Q_INVOKABLE void mergeBranch(const QString& branch);

signals:
    void loadingChanged();
    void busyChanged();
    void errorTextChanged();
    void commitsChanged();
    void branchesChanged();

    /// Emitted after a restore or merge completed; success indicates whether
    /// the cloud accepted the operation.
    void operationFinished(bool success, const QString& operation, const QString& message);

private:
    void setBusy(bool busy);

    QVariantMap commitToMap(const muse::cloud::ScoreHistoryEntry& entry) const;

    int m_scoreId = 0;
    bool m_loading = false;
    bool m_busy = false;
    QString m_errorText;
    QVariantList m_commits;
    QVariantList m_branches;
};
}
