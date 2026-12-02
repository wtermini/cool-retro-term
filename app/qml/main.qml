/*******************************************************************************
* Copyright (c) 2013-2021 "Filippo Scognamiglio"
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
import QtQuick.Window

import "menus"

QtObject {
    id: appRoot

    property ApplicationSettings appSettings: ApplicationSettings {
        onInitializedSettings: appRoot.openStartupWindows()
    }

    property TimeManager timeManager: TimeManager {
        // Effects animate while any window can be seen; they stop when every
        // window is minimised or hidden.
        enableTimer: appRoot.shownWindowCount > 0
    }

    property SettingsWindow settingsWindow: SettingsWindow {
        visible: false
    }

    property AboutDialog aboutDialog: AboutDialog {
        visible: false
    }

    property OfficeDeskWindow officeDeskWindow: OfficeDeskWindow { }

    property Component windowComponent: Component {
        TerminalWindow { }
    }

    property ListModel windowsModel: ListModel { }

    /// Windows that are neither minimised nor hidden.
    property int shownWindowCount: 0

    function updateShownWindowCount() {
        var shown = 0
        for (var i = 0; i < windowsModel.count; i++) {
            var w = windowsModel.get(i).window
            if (w && w.visible && w.visibility !== Window.Minimized && w.visibility !== Window.Hidden)
                shown++
        }
        shownWindowCount = shown
    }

    function createWindow() {
        createWindowWithTabs(null)
    }

    /// A new window with saved tabs (see savedTabSet() in TerminalTabs.qml),
    /// or one new tab when `tabs` is null.
    function createWindowWithTabs(tabs) {
        var window = windowComponent.createObject(null, { initialTabs: tabs })
        if (!window)
            return

        windowsModel.append({ window: window })
        window.visibilityChanged.connect(updateShownWindowCount)
        window.show()
        window.requestActivate()
        updateShownWindowCount()
    }

    function closeWindow(window) {
        // Closing the last window quits, so its tabs are the ones to reopen.
        if (windowsModel.count === 1 && windowsModel.get(0).window === window)
            saveLastSession()

        for (var i = 0; i < windowsModel.count; i++) {
            if (windowsModel.get(i).window === window) {
                windowsModel.remove(i)
                break
            }
        }

        window.destroy()
        updateShownWindowCount()

        if (windowsModel.count === 0) {
            appSettings.close()
        }
    }

    // SAVED TABS /////////////////////////////////////////////////////////////
    //
    // Saved in the settings database as JSON, in the same format as Cool
    // Retro Term SE (SavedTabs.swift), so a set saved in one app opens in the
    // other:
    //   _SAVED_TABS         array of tab sets, saved with Save Tabs…
    //   _LAST_SESSION_TABS  array of tab sets, one per window, saved on quit
    //                       when "Reopen tabs at launch" is on
    // A tab set is { "name", "selected", "tabs": [tab, ...] } and a tab is
    // { "title", "customTitle", "color", "colorName", "profile", "directory" },
    // where only "title" is always there.

    /// The saved sets, for the Open Saved Tabs menu.
    property var savedTabSets: []

    /// Read afresh each time, since the other app may have changed them.
    function readTabSets(key) {
        var text = appSettings.storage.getSetting(key)
        if (!text)
            return []
        try {
            var list = JSON.parse(text)
            if (!Array.isArray(list))
                return []
            return list.filter(set => set && typeof set.name === "string" && Array.isArray(set.tabs))
        } catch (e) {
            return []
        }
    }

    function writeTabSets(key, list) {
        appSettings.storage.setSetting(key, JSON.stringify(list, null, 2))
    }

    function reloadSavedTabSets() {
        savedTabSets = readTabSets("_SAVED_TABS")
    }

    /// Saves a set, replacing one with the same name.
    function saveTabSet(set) {
        if (!set.name)
            return
        var list = readTabSets("_SAVED_TABS").filter(other => other.name !== set.name)
        list.push(set)
        writeTabSets("_SAVED_TABS", list)
        reloadSavedTabSets()
    }

    function deleteTabSet(name) {
        writeTabSets("_SAVED_TABS", readTabSets("_SAVED_TABS").filter(set => set.name !== name))
        reloadSavedTabSets()
    }

    /// Opens a saved set's tabs in a new window.
    function openTabSet(name) {
        var set = readTabSets("_SAVED_TABS").find(set => set.name === name)
        if (set)
            createWindowWithTabs(set)
    }

    /// With "Reopen tabs at launch" on, saves every window's tabs for the
    /// next launch.
    function saveLastSession() {
        if (!appSettings.reopenTabsAtLaunch || Qt.application.arguments.indexOf("--default-settings") !== -1)
            return
        var sets = []
        for (var i = 0; i < windowsModel.count; i++) {
            var set = windowsModel.get(i).window.savedTabSet("")
            if (set.tabs.length > 0)
                sets.push(set)
        }
        writeTabSets("_LAST_SESSION_TABS", sets)
    }

    /// The first window: the tabs open when the app last quit, with "Reopen
    /// tabs at launch" on (unless a command or directory was given),
    /// otherwise a new one.
    function openStartupWindows() {
        var args = Qt.application.arguments
        if (appSettings.reopenTabsAtLaunch && args.indexOf("--default-settings") === -1
                && args.indexOf("-e") === -1 && args.indexOf("--workdir") === -1) {
            var sets = readTabSets("_LAST_SESSION_TABS").filter(set => set.tabs.length > 0)
            if (sets.length > 0) {
                sets.forEach(set => createWindowWithTabs(set))
                return
            }
        }
        createWindow()
    }

    // Quitting without closing the windows first (e.g. Quit on macOS).
    Component.onCompleted: Qt.application.aboutToQuit.connect(() => {
        if (windowsModel.count > 0)
            saveLastSession()
    })
}
