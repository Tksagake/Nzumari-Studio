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
import QtQuick
import QtQuick.Controls

import Muse.Ui
import Muse.UiComponents

import MuseScore.Project

StyledDialogView {
    id: root

    property int scoreId: 0
    property string scoreName: ""
    // Restore is owner-only on the server; hidden for shared scores
    property bool canRestore: true

    objectName: "ScoreHistoryDialog"

    title: qsTrc("project/cloud", "Version history")

    contentWidth: 560
    contentHeight: Math.min(content.implicitHeight, 600)
    margins: 16

    modal: true

    function openWith(scoreId, scoreName, canRestore) {
        root.scoreId = scoreId
        root.scoreName = scoreName
        root.canRestore = canRestore

        historyModel.load(scoreId)
        root.show()
    }

    ScoreHistoryModel {
        id: historyModel

        onOperationFinished: function(success, operation, message) {
            if (success) {
                noticeLabel.text = message
                noticeLabel.visible = true
            }
        }
    }

    function dismiss() {
        root.ret = { errcode: 0, value: {} }
        root.hide()
    }

    Column {
        id: content

        width: parent.width
        spacing: 16

        Column {
            width: parent.width
            spacing: 4

            StyledTextLabel {
                width: parent.width

                //: %1 is the name of the score whose history is shown
                text: root.scoreName !== ""
                      ? qsTrc("project/cloud", "Saved versions of “%1”").arg(root.scoreName)
                      : qsTrc("project/cloud", "Saved versions")
                textFormat: Text.PlainText
                font: ui.theme.largeBodyBoldFont
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
            }

            StyledTextLabel {
                width: parent.width

                text: qsTrc("project/cloud", "Every save from Nzumari Studio is kept here. Restore an older version at any time.")
                font: ui.theme.bodyFont
                opacity: 0.7
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
            }
        }

        // Branch pills
        Row {
            width: parent.width
            spacing: 8
            visible: historyModel.branches.length > 0

            Repeater {
                model: historyModel.branches

                delegate: Rectangle {
                    id: branchPill

                    required property var modelData

                    readonly property bool isActive: modelData["status"] === "active"
                    readonly property bool isMain: modelData["branch"] === "main"

                    width: branchRow.implicitWidth + 20
                    height: 26
                    radius: 13

                    color: isMain ? ui.theme.accentColor
                          : !isActive ? ui.theme.buttonColor
                          : ui.theme.strokeColor

                    opacity: isActive || isMain ? 1.0 : 0.5

                    Row {
                        id: branchRow

                        anchors.centerIn: parent
                        spacing: 6

                        StyledIconLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            iconCode: isMain ? IconCode.TICK : IconCode.CLOCK
                            font.pixelSize: 12
                            visible: isMain || !isActive
                        }

                        StyledTextLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData["branch"] + (!isActive ? qsTrc("project/cloud", " · merged") : "")
                            font: ui.theme.bodyFont
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !branchPill.isMain && branchPill.isActive && !historyModel.busy
                        cursorShape: Qt.PointingHandCursor
                        onClicked: historyModel.mergeBranch(branchPill.modelData["branch"])
                    }
                }
            }

            StyledTextLabel {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTrc("project/cloud", "Click a branch to merge it into main")
                font: ui.theme.bodyFont
                opacity: 0.6
                visible: {
                    for (var i = 0; i < historyModel.branches.length; ++i) {
                        var b = historyModel.branches[i]
                        if (b["branch"] !== "main" && b["status"] === "active") {
                            return true
                        }
                    }
                    return false
                }
            }
        }

        // Loading / busy indicator
        StyledBusyIndicator {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: historyModel.loading || historyModel.busy
        }

        // Error message
        Row {
            width: parent.width
            spacing: 8
            visible: historyModel.errorText !== "" && !historyModel.loading

            StyledIconLabel {
                iconCode: IconCode.WARNING
                font.pixelSize: 16
            }

            StyledTextLabel {
                width: parent.width - parent.spacing - 16

                text: historyModel.errorText
                font: ui.theme.bodyFont
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
            }
        }

        // Success feedback (e.g. after restore)
        StyledTextLabel {
            id: noticeLabel

            width: parent.width

            text: ""
            font: ui.theme.bodyFont
            color: ui.theme.accentColor
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            visible: false
        }

        // Commits list
        ListView {
            id: commitsList

            width: parent.width
            height: Math.min(contentHeight, 380)

            spacing: 4
            clip: true

            model: historyModel.commits

            ScrollBar.vertical: StyledScrollBar {
            }

            delegate: Rectangle {
                id: commitItem

                required property var modelData
                required property int index

                width: commitsList.width
                height: commitRow.implicitHeight + 20
                radius: 6

                color: commitMouseArea.containsMouse ? ui.theme.buttonColor : ui.theme.backgroundPrimaryColor
                border.color: ui.theme.strokeColor
                border.width: 1

                Row {
                    id: commitRow

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: 10
                    spacing: 12

                    Column {
                        width: commitRow.width - commitRow.spacing - restoreButton.width
                        spacing: 3

                        Row {
                            spacing: 8

                            StyledTextLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, parent.width - latestBadge.width - parent.spacing - 8)
                                text: commitItem.modelData["message"] !== ""
                                      ? commitItem.modelData["message"]
                                      : qsTrc("project/cloud", "Saved from Nzumari Studio")
                                textFormat: Text.PlainText
                                font: ui.theme.bodyBoldFont
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignLeft
                            }

                            Rectangle {
                                id: latestBadge

                                anchors.verticalCenter: parent.verticalCenter

                                width: latestLabel.implicitWidth + 12
                                height: 18
                                radius: 9

                                visible: commitItem.modelData["isHead"]

                                color: ui.theme.accentColor

                                StyledTextLabel {
                                    id: latestLabel

                                    anchors.centerIn: parent

                                    text: qsTrc("project/cloud", "Latest")
                                    font.pixelSize: 10
                                }
                            }
                        }

                        StyledTextLabel {
                            width: parent.width

                            text: {
                                var parts = []
                                if (commitItem.modelData["authorName"] !== "") {
                                    parts.push(commitItem.modelData["authorName"])
                                }
                                if (commitItem.modelData["deviceLabel"] !== "") {
                                    parts.push(commitItem.modelData["deviceLabel"])
                                }
                                if (commitItem.modelData["sizeLabel"] !== "") {
                                    parts.push(commitItem.modelData["sizeLabel"])
                                }
                                if (commitItem.modelData["branch"] !== "main") {
                                    parts.push(commitItem.modelData["branch"])
                                }
                                if (commitItem.modelData["createdAtLabel"] !== "") {
                                    parts.push(commitItem.modelData["createdAtLabel"])
                                }
                                return parts.join(" · ")
                            }

                            font: ui.theme.bodyFont
                            opacity: 0.7
                            elide: Text.ElideRight
                            horizontalAlignment: Text.AlignLeft
                        }
                    }

                    FlatButton {
                        id: restoreButton

                        anchors.verticalCenter: parent.verticalCenter

                        text: qsTrc("project/cloud", "Restore")
                        enabled: !historyModel.busy
                                 && root.canRestore
                                 && !commitItem.modelData["isHead"]
                                 && commitItem.modelData["revisionId"] > 0

                        minWidth: 76

                        navigation.panel: commitNavPanel
                        navigation.column: 1
                        navigation.accessible.name: text

                        onClicked: {
                            noticeLabel.visible = false
                            historyModel.restoreRevision(commitItem.modelData["revisionId"])
                        }
                    }
                }

                NavigationPanel {
                    id: commitNavPanel

                    name: "ScoreHistoryCommit" + commitItem.index
                    section: root.navigationSection
                    direction: NavigationPanel.Horizontal
                    order: commitItem.index + 1

                    accessible.name: commitItem.modelData["message"]
                }

                MouseArea {
                    id: commitMouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }
            }
        }

        StyledTextLabel {
            width: parent.width

            text: qsTrc("project/cloud", "No saved versions yet")
            font: ui.theme.bodyFont
            opacity: 0.6
            horizontalAlignment: Text.AlignHCenter
            visible: !historyModel.loading && historyModel.commits.length === 0
                     && historyModel.errorText === ""
        }

        ButtonBox {
            width: parent.width

            navigationPanel.section: root.navigationSection
            navigationPanel.order: 1000

            FlatButton {
                text: qsTrc("global", "Close")

                buttonRole: ButtonBoxModel.RejectRole
                buttonId: ButtonBoxModel.CustomButton + 1

                onClicked: root.dismiss()
            }
        }
    }
}
