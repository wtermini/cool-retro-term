/*******************************************************************************
* Copyright (c) 2026 cool-retro-term contributors
* https://github.com/Swordfish90/cool-retro-term
*
* This file is part of cool-retro-term.
*
* cool-retro-term is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with this program.  If not, see <http://www.gnu.org/licenses/>.
*******************************************************************************/
import QtQuick 2.2
import QtQuick.Controls 2.3

/// Open Saved Tabs: one item per saved set (each opens in a new window),
/// and Delete to remove one. See the saved tabs in main.qml.
Menu {
    id: savedTabsMenu
    title: qsTr("Open Saved Tabs")

    // The other app may have saved some since the menu was last shown.
    onAboutToShow: appRoot.reloadSavedTabSets()
    Component.onCompleted: appRoot.reloadSavedTabSets()

    Instantiator {
        model: appRoot.savedTabSets
        delegate: MenuItem {
            text: modelData.name + " (" + (modelData.tabs.length === 1 ? qsTr("1 tab") : qsTr("%1 tabs").arg(modelData.tabs.length)) + ")"
            onTriggered: appRoot.openTabSet(modelData.name)
        }
        onObjectAdded: (index, object) => savedTabsMenu.insertItem(index, object)
        onObjectRemoved: (index, object) => savedTabsMenu.removeItem(object)
    }
    Instantiator {
        model: appRoot.savedTabSets.length === 0 ? 1 : 0
        delegate: MenuItem {
            text: qsTr("No Saved Tabs")
            enabled: false
        }
        onObjectAdded: (index, object) => savedTabsMenu.insertItem(0, object)
        onObjectRemoved: (index, object) => savedTabsMenu.removeItem(object)
    }
    MenuSeparator { }
    Menu {
        id: deleteMenu
        title: qsTr("Delete")
        enabled: appRoot.savedTabSets.length > 0
        Instantiator {
            model: appRoot.savedTabSets
            delegate: MenuItem {
                text: modelData.name
                onTriggered: appRoot.deleteTabSet(modelData.name)
            }
            onObjectAdded: (index, object) => deleteMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => deleteMenu.removeItem(object)
        }
    }
}
