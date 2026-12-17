/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore-CLA-applies
 *
 * MuseScore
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

import QtQuick

import Muse.Ui
import Muse.UiComponents
import Muse.Cloud
import MuseScore.Project

import "internal"

ScoresView {
    id: root

    // When true, shows scores shared with this account instead of own scores.
    property bool sharedWithMe: false

    CloudScoresModel {
        id: cloudScoresModel

        sharedWithMe: root.sharedWithMe
    }

    Component.onCompleted: {
        cloudScoresModel.load()
    }

    readonly property string emptyStateUrl: ""

    function refresh() {
        cloudScoresModel.reload()
    }

    sourceComponent: {
        switch (cloudScoresModel.state) {
        case CloudScoresModel.NotSignedIn:
            return notSignedInComp
        case CloudScoresModel.Error:
            return errorComp
        case CloudScoresModel.Fine:
        case CloudScoresModel.Loading:
            break;
        }

        if (cloudScoresModel.rowCount == 0 && !cloudScoresModel.hasMore && cloudScoresModel.state != CloudScoresModel.Loading) {
            return emptyComp
        }

        return root.viewType === ScoresPageModel.List ? listComp : gridComp
    }

    Component {
        id: gridComp

        CloudScoresGridView {
            anchors.fill: parent

            model: cloudScoresModel
            searchText: root.searchText

            backgroundColor: root.backgroundColor
            sideMargin: root.sideMargin

            navigation.section: root.navigationSection
            navigation.order: root.navigationOrder

            onCreateNewScoreRequested: {
                root.createNewScoreRequested()
            }

            onOpenScoreRequested: function(scorePath, displayName) {
                root.openScoreRequested(scorePath, displayName)
            }

            onRevealInFileBrowserRequested: function(scorePath) {
                root.revealInFileBrowserRequested(scorePath)
            }

            onViewOnlineRequested: function(scoreId) {
                root.viewOnlineRequested(scoreId)
            }

            onDeleteScoreRequested: function(scoreId, scoreName) {
                root.deleteScoreRequested(scoreId, scoreName)
            }

            onHistoryRequested: function(scoreId, scoreName) {
                root.historyRequested(scoreId, scoreName)
            }
        }
    }

    Component {
        id: listComp

        CloudScoresListView {
            anchors.fill: parent

            model: cloudScoresModel
            searchText: root.searchText

            backgroundColor: root.backgroundColor
            sideMargin: root.sideMargin

            navigation.section: root.navigationSection
            navigation.order: root.navigationOrder

            onCreateNewScoreRequested: {
                root.createNewScoreRequested()
            }

            onOpenScoreRequested: function(scorePath, displayName) {
                root.openScoreRequested(scorePath, displayName)
            }

            onRevealInFileBrowserRequested: function(scorePath) {
                root.revealInFileBrowserRequested(scorePath)
            }

            onViewOnlineRequested: function(scoreId) {
                root.viewOnlineRequested(scoreId)
            }

            onDeleteScoreRequested: function(scoreId, scoreName) {
                root.deleteScoreRequested(scoreId, scoreName)
            }
        }
    }

    Component {
        id: emptyComp

        Item {
            anchors.fill: parent

            Message {
                anchors.top: parent.top
                anchors.topMargin: Math.max(parent.height / 3 - height / 2, 0)
                anchors.left: parent.left
                anchors.leftMargin: root.sideMargin
                anchors.right: parent.right
                anchors.rightMargin: root.sideMargin

                title: root.sharedWithMe
                    ? qsTrc("project", "No scores shared with you yet")
                    : qsTrc("project", "You don’t have any online scores yet")
                body: root.sharedWithMe
                    ? qsTrc("project", "Scores will appear here when another musician shares one with you on Nzumari Cloud.")
                    : qsTrc("project", "Scores will appear here when you save a file to the cloud, or publish a score.")
            }
        }
    }

    Component {
        id: notSignedInComp

        Item {
            anchors.fill: parent

            Column {
                anchors.top: parent.top
                anchors.topMargin: Math.max(parent.height / 3 - height / 2, 0)
                anchors.left: parent.left
                anchors.leftMargin: root.sideMargin
                anchors.right: parent.right
                anchors.rightMargin: root.sideMargin

                spacing: 32

                Message {
                    width: parent.width

                    title: qsTrc("project", "You are not signed in")
                    body: qsTrc("project", "Log in or create a new account to view online scores.")
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: implicitWidth
                    spacing: 12

                    MuseScoreComAuthorizationModel {
                        id: authorizationModel
                    }

                    Component.onCompleted: {
                        authorizationModel.load()
                    }

                    NavigationPanel {
                        id: navPanel
                        name: "SignInButtons"
                        section: root.navigationSection
                        order: root.navigationOrder
                        direction: NavigationPanel.Horizontal
                        accessible.name: qsTrc("cloud", "Sign in buttons")
                    }

                    FlatButton {
                        navigation.panel: navPanel
                        navigation.order: 1

                        text: qsTrc("cloud", "Create account")
                        onClicked: {
                            authorizationModel.createAccount()
                        }
                    }

                    FlatButton {
                        navigation.panel: navPanel
                        navigation.order: 2

                        text: qsTrc("cloud", "Sign in")
                        onClicked: {
                            authorizationModel.signIn()
                        }
                    }
                }
            }
        }
    }

    Component {
        id: errorComp

        Item {
            anchors.fill: parent

            Message {
                anchors.top: parent.top
                anchors.topMargin: Math.max(parent.height / 3 - height / 2, 0)
                anchors.left: parent.left
                anchors.leftMargin: root.sideMargin
                anchors.right: parent.right
                anchors.rightMargin: root.sideMargin

                title: qsTrc("project", "Unable to load online scores")
                body: qsTrc("global", "Please check your internet connection or try again later.")
            }
        }
    }
}
