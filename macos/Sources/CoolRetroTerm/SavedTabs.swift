/*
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
 */

import AppKit

/// One saved tab, in the format both apps use (see app/qml/main.qml):
///
///     {"title": "make", "customTitle": "Build", "color": "#ff3b30",
///      "colorName": "Red", "profile": "Monochrome Green",
///      "directory": "/Users/me/src"}
///
/// Only "title" is always there. "customTitle" is the name the user gave
/// the tab; "color" and "colorName" the colour they chose (a Tab Color name,
/// or "Custom"); "profile" the tab's own profile; "directory" the shell's
/// working directory when it was saved.
struct SavedTab {
    var title = ""
    var customTitle: String?
    var color: String?
    var colorName: String?
    var profile: String?
    var directory: String?

    init() {}

    init(json: [String: Any]) {
        func text(_ key: String) -> String? {
            guard let value = json[key] as? String, !value.isEmpty else { return nil }
            return value
        }
        title = text("title") ?? ""
        customTitle = text("customTitle")
        color = text("color")
        colorName = text("colorName")
        profile = text("profile")
        directory = text("directory")
    }

    var json: [String: Any] {
        var json: [String: Any] = ["title": title]
        json["customTitle"] = customTitle
        json["color"] = color
        json["colorName"] = colorName
        json["profile"] = profile
        json["directory"] = directory
        return json
    }
}

/// A window's tabs: {"name": "Work", "selected": 0, "tabs": [...]}.
struct SavedTabSet {
    var name: String
    var tabs: [SavedTab]
    /// The tab that was in front.
    var selected: Int

    init(name: String, tabs: [SavedTab], selected: Int) {
        self.name = name
        self.tabs = tabs
        self.selected = selected
    }

    init(json: [String: Any]) {
        name = json["name"] as? String ?? ""
        tabs = (json["tabs"] as? [[String: Any]] ?? []).map(SavedTab.init(json:))
        selected = (json["selected"] as? NSNumber)?.intValue ?? 0
    }

    var json: [String: Any] {
        ["name": name, "selected": selected, "tabs": tabs.map(\.json)]
    }
}

/// Saved tab sets, kept in the Qt app's settings database so a set saved
/// in one app can be opened in the other:
///   _SAVED_TABS         JSON array of tab sets, saved with Save Tabs…
///   _LAST_SESSION_TABS  JSON array of tab sets, one per window, saved on
///                       quit when "Reopen tabs at launch" is on
enum SavedTabsStore {
    static let savedKey = "_SAVED_TABS"
    static let lastSessionKey = "_LAST_SESSION_TABS"

    private static var qt: QtSettings { QtSettings() }

    /// Read afresh each time, since the other app may have changed them.
    static var savedSets: [SavedTabSet] {
        (qt.jsonArray(for: savedKey) ?? []).map(SavedTabSet.init(json:))
    }

    /// Saves a set, replacing one with the same name.
    static func save(_ set: SavedTabSet) {
        var list = qt.jsonArray(for: savedKey) ?? []
        list.removeAll { ($0["name"] as? String) == set.name }
        list.append(set.json)
        qt.setJSON(list, for: savedKey)
    }

    static func deleteSet(named name: String) {
        var list = qt.jsonArray(for: savedKey) ?? []
        list.removeAll { ($0["name"] as? String) == name }
        qt.setJSON(list, for: savedKey)
    }

    static var lastSession: [SavedTabSet] {
        (qt.jsonArray(for: lastSessionKey) ?? []).map(SavedTabSet.init(json:)).filter { !$0.tabs.isEmpty }
    }

    static func setLastSession(_ sets: [SavedTabSet]) {
        qt.setJSON(sets.map(\.json), for: lastSessionKey)
    }

    // MARK: Colours

    /// "#rrggbb", as the Qt app stores colours.
    static func hex(_ color: NSColor) -> String? {
        guard let c = color.usingColorSpace(.sRGB) else { return nil }
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02x%02x%02x", byte(c.redComponent), byte(c.greenComponent), byte(c.blueComponent))
    }

    static func color(hex: String) -> NSColor? {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return nil }
        return NSColor(srgbRed: CGFloat((value >> 16) & 0xff) / 255, green: CGFloat((value >> 8) & 0xff) / 255,
                       blue: CGFloat(value & 0xff) / 255, alpha: 1)
    }
}

/// The shell's working directory, from the system.
func workingDirectory(ofProcess pid: pid_t) -> String? {
    guard pid > 0 else { return nil }
    var info = proc_vnodepathinfo()
    let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
    guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &info, size) == size else { return nil }
    let path = withUnsafeBytes(of: info.pvi_cdir.vip_path) { bytes in
        String(decoding: bytes.prefix(while: { $0 != 0 }), as: UTF8.self)
    }
    return path.isEmpty ? nil : path
}
