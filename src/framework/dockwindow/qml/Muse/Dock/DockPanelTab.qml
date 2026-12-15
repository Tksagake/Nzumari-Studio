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

StyledTabButton {
    id: root

    property alias contextMenuModel: contextMenuButton.menuModel

    property bool isCutOff: false

    signal handleContextMenuItemRequested(string itemId)

    readonly property real actualHeight: 34
    height: actualHeight + 1 // For separator
    width: implicitWidth

    readonly property real textPadding: 10
    readonly property real buttonPadding: 6

    leftPadding: textPadding
    rightPadding: (contextMenuButton.visible ? buttonPadding : textPadding) + 1 // For separator
    topPadding: 0
    bottomPadding: 1 // For separator

    clip: true

    contentItem: Row {
        spacing: root.buttonPadding

        StyledTextLabel {
            anchors.verticalCenter: parent.verticalCenter

            horizontalAlignment: Qt.AlignLeft
            font: root.isCurrent ? ui.theme.bodyBoldFont : ui.theme.bodyFont
            color: root.isCurrent ? ui.theme.fontPrimaryColor : ui.theme.fontSecondaryColor

            text: root.text
        }

        MenuButton {
            id: contextMenuButton

            height: 20
            width: height

            anchors.verticalCenter: parent.verticalCenter
            visible: root.isCurrent

            navigation.panel: root.navigation.panel
            navigation.order: root.navigation.order + 1

            onHandleMenuItem: function(itemId) {
                root.handleContextMenuItemRequested(itemId)
            }
        }
    }

    background: Rectangle {
        id: backgroundRect
        anchors.fill: root

        color: ui.theme.backgroundSecondaryColor
        opacity: 1

        states: [
            State {
                name: "HOVERED"
                when: root.hovered && !root.isCurrent

                PropertyChanges {
                    target: backgroundRect
                    color: ui.theme.backgroundTertiaryColor
                    opacity: ui.theme.buttonOpacityHover
                }
            },

            State {
                name: "PRESSED"
                when: root.down && !root.isCurrent

                PropertyChanges {
                    target: backgroundRect
                    color: ui.theme.backgroundQuarternaryColor
                }
            },

            State {
                name: "SELECTED"
                when: root.isCurrent

                PropertyChanges {
                    target: backgroundRect
                    color: ui.theme.backgroundPrimaryColor
                    opacity: 1
                }
            }
        ]
    }

    // A clear accent marker makes the active panel tab easy to identify
    // without tinting the entire tab or changing the dock's content surface.
    Rectangle {
        anchors.left: root.left
        anchors.right: root.right
        anchors.bottom: root.bottom
        height: 2
        color: ui.theme.accentColor
        visible: root.isCurrent
    }

    Rectangle {
        visible: root.isCutOff

        anchors.top: root.top
        anchors.right: root.right
        anchors.rightMargin: 1
        anchors.bottom: root.bottom
        anchors.bottomMargin: root.isCurrent ? 0 : 1

        width: 20

        gradient: Gradient {
            orientation: Qt.Horizontal

            GradientStop {
                position: 0.0
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: Utils.colorWithAlpha(backgroundRect.color, 0.7)
            }
        }
    }

    SeparatorLine {
        id: rightSeparator
        anchors.right: root.right
        orientation: Qt.Vertical
    }

    SeparatorLine {
        id: bottomSeparator
        anchors.bottom: root.bottom
        visible: !root.isCurrent
    }

    NavigationFocusBorder {
        navigationCtrl: root.navigation
        drawOutsideParent: false
        anchors.rightMargin: 1
        anchors.bottomMargin: root.isCurrent ? 0 : 1
    }

    states: []
}
