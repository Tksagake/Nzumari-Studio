/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-Studio-CLA-applies
 *
 * MuseScore Studio
 * Music Composition & Notation
 *
 * Copyright (C) 2021 Vivace Music Consultancy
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

#include <optional>
#include <unordered_set>

#include <qqmlintegration.h>

#include "abstractscoresmodel.h"

#include "async/asyncable.h"

#include "modularity/ioc.h"
#include "imscmetareader.h"
#include "project/iprojectconfiguration.h"
#include "project/iconvertfiletoscorescenario.h"
#include "project/ideletecloudscorescenario.h"
#include "cloud/musescorecom/imusescorecomservice.h"

namespace mu::project {
class CloudScoresModel : public AbstractScoresModel, public muse::async::Asyncable, public muse::Contextable
{
    Q_OBJECT

    Q_PROPERTY(State state READ state NOTIFY stateChanged)
    Q_PROPERTY(bool hasMore READ hasMore NOTIFY hasMoreChanged)

    // When true, lists scores shared with this account (collaborator view)
    // instead of the account's own scores.
    Q_PROPERTY(bool sharedWithMe READ sharedWithMe WRITE setSharedWithMe NOTIFY sharedWithMeChanged)

    Q_PROPERTY(int desiredRowCount READ desiredRowCount WRITE setDesiredRowCount NOTIFY desiredRowCountChanged)

    QML_ELEMENT

public:
    muse::GlobalInject<IProjectConfiguration> configuration;
    muse::GlobalInject<IMscMetaReader> mscMetaReader;
    muse::ContextInject<muse::cloud::IMuseScoreComService> museScoreComService = { this };
    muse::ContextInject<IConvertFileToScoreScenario> convertFileToScoreScenario = { this };
    muse::ContextInject<IDeleteCloudScoreScenario> deleteCloudScoreScenario = { this };

public:
    CloudScoresModel(QObject* parent = nullptr);

    enum class State {
        Fine,
        Loading,
        NotSignedIn,
        Error
    };
    Q_ENUM(State)

    // Divergence between the local copy of a cloud score and the cloud's head revision
    enum class CloudSyncStatus {
        Synced = 0,
        Outdated = 1,     // the cloud's main branch has a newer revision than the local copy
        NotDownloaded = 2 // no local copy of this score exists on this device
    };
    Q_ENUM(CloudSyncStatus)

    void load() override;
    Q_INVOKABLE void reload();

    Q_INVOKABLE void retryAllConversions();
    Q_INVOKABLE void cancelUpload(int uploadId);
    Q_INVOKABLE void cancelConversion(int convertType, int convertId);

    State state() const;
    bool hasMore() const;

    bool sharedWithMe() const;
    void setSharedWithMe(bool shared);

    // Used by the view to request more items
    int desiredRowCount() const;
    void setDesiredRowCount(int count);

signals:
    void stateChanged();
    void hasMoreChanged();

    void sharedWithMeChanged();

    void desiredRowCountChanged();

private:
    void setState(State state);

    enum class RequestState {
        Idle, // no request in flight
        Pending, // request is in flight
        PendingStale // request in flight when reload() reset the list - discard its result
    };

    void loadItemsIfNecessary(std::optional<int> refreshPage = std::nullopt);
    bool needsLoading();
    size_t loadedCloudItemCount() const;
    bool containsCloudScore(int scoreId) const;
    void removeScore(int scoreId);

    std::vector<QVariantMap> buildWatchedItems(const std::unordered_set<int>& downloadedScoreIds = {}) const;
    void updateWatchedItems(const std::unordered_set<int>& downloadedScoreIds = {}, bool allowRefresh = true);

    CloudSyncStatus computeSyncStatus(int scoreId, int headRevisionId) const;

    State m_state = State::Fine;
    RequestState m_requestState = RequestState::Idle;
    std::optional<int> m_queuedRefreshPage;

    bool m_sharedWithMe = false;

    size_t m_totalItems = muse::nidx;
    size_t m_watchedItemCount = 0;

    int m_desiredRowCount = 0;

    bool m_pollingGaveUp = false;
};
}
