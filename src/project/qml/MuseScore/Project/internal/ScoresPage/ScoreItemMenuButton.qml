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

import Muse.Ui
import Muse.UiComponents

FlatButton {
    id: root

    property bool isCreateNew: false
    property bool isNoResultsFound: false
    property bool isCloud: false
    property bool cloudShared: false
    property bool showRemoveFromRecentFiles: false
    property alias isMenuOpened: menuLoader.isMenuOpened
    property bool isMenuOpenedByButton: menuLoader.isMenuOpened && menuLoader.parent === root
    property alias menuAnchorItem: menuLoader.menuAnchorItem
    property alias parentWindow: menuLoader.parentWindow
    property int menuAlign: 0

    signal openRequested()
    signal viewOnlineRequested()
    signal revealInFileBrowserRequested()
    signal removeFromRecentFilesRequested()
    signal deleteScoreRequested()
    signal historyRequested()

    function show(position, item) {
        let target = item ? item : root
        menuLoader.parent = target

        if (menuLoader.isMenuOpened) {
            menuLoader.update(root.menuModel, position.x, position.y)
        } else {
            menuLoader.open(root.menuModel, position.x, position.y)
        }
    }

    function toggleMenu(item, x, y) {
        menuLoader.parent = item ? item : root
        menuLoader.toggleOpened(root.menuModel, x, y)
    }

    function closeMenu() {
        menuLoader.close()
    }

    readonly property string revealInFileBrowserTitle: {
        switch (Qt.platform.os) {
        case "windows": return qsTrc("project", "Show in Explorer")
        case "osx": return qsTrc("project", "Show in Finder")
        default: return qsTrc("project", "Show in File Manager")
        }
    }

    readonly property var menuModel: {
        if (root.isCreateNew || root.isNoResultsFound) {
            return []
        }

        let result = [
            { id: "open", title: qsTrc("project", "Open") }
        ]

        if (root.isCloud && !root.cloudShared) {
            result.push({ id: "view-online", title: qsTrc("project", "View online"), icon: IconCode.OPEN_LINK })
        }

        if (root.isCloud) {
            result.push({ id: "score-history", title: qsTrc("project", "Version history"), icon: IconCode.CLOCK })
        }

        result.push({ id: "reveal-in-file-browser", title: root.revealInFileBrowserTitle })

        if (root.showRemoveFromRecentFiles) {
            result.push({}) // separator
        }

        if (root.showRemoveFromRecentFiles) {
            result.push({ id: "remove-from-recent-files", title: qsTrc("project", "Remove from recent files list") })
        }

        // Only the score's owner can delete it; the server rejects deletion of
        // shared-with-me scores, so don't offer it.
        if (root.isCloud && !root.cloudShared) {
            result.push({}) // separator
            result.push({ id: "delete-score", title: qsTrc("project", "Delete score"), icon: IconCode.DELETE_TANK })
        }

        return result
    }

    enabled: root.menuModel.length > 0

    icon: IconCode.MENU_THREE_DOTS
    transparent: !isMenuOpenedByButton
    accentButton: isMenuOpenedByButton
    width: 20
    height: 20

    navigation.accessible.name: qsTrc("ui", "Menu")

    StyledMenuLoader {
        id: menuLoader

        onHandleMenuItem: function(itemId) {
            switch (itemId) {
            case "open":
                root.openRequested()
                break
            case "view-online":
                root.viewOnlineRequested()
                break
            case "score-history":
                root.historyRequested()
                break
            case "reveal-in-file-browser":
                root.revealInFileBrowserRequested()
                break
            case "remove-from-recent-files":
                root.removeFromRecentFilesRequested()
                break
            case "delete-score":
                root.deleteScoreRequested()
                break
            }
        }
    }

    onClicked: {
        menuLoader.parent = root

        if (root.menuAlign !== 0) {
            menuLoader.toggleOpenedWithAlign(root.menuModel, root.menuAlign)
        } else {
            menuLoader.toggleOpened(root.menuModel)
        }
    }
}
