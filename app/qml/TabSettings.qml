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
import QtQuick
import CoolRetroTerm 1.0

import "utils.js" as Utils

/// The settings one tab's terminal is drawn with. TerminalContainer.qml
/// declares one as its `appSettings` property, which hides the app's
/// settings from everything inside the tab (PreprocessedTerminal.qml,
/// ShaderTerminal.qml, BurnInEffect.qml, TerminalFrame.qml), so they read
/// these values without being changed.
///
/// A tab with its own profile (`profileName`) takes the profile's colours,
/// font and effects from it; one without follows the app's settings, as
/// before. App-wide settings (text size, quality, keyboard and so on) always
/// come from the app's settings. Shared with Cool Retro Term SE, where each
/// tab's CRTTerminalView is given its own profile (TerminalSession.profile).
QtObject {
    id: tabSettings

    /// The app's settings (ApplicationSettings.qml).
    property QtObject base

    /// The tab's own profile, by name; "" follows the app's settings.
    property string profileName: ""

    /// Office mode: the monitor in the room has a real bezel, so the CRT
    /// effect draws no frame of its own (curvature stays as set).
    property bool officeMode: false

    /// The chosen profile's settings, or null to follow the app's settings
    /// (also when the profile no longer exists).
    readonly property var profile: {
        if (!base || profileName === "")
            return null
        const list = base.profilesList
        for (let i = 0; i < list.count; i++) {
            const entry = list.get(i)
            if (entry.text === profileName) {
                try {
                    return JSON.parse(entry.obj_string)
                } catch (e) {
                    return null
                }
            }
        }
        return null
    }
    readonly property bool own: profile !== null

    /// A value from the tab's profile, with the app's default for keys the
    /// profile doesn't have (as ApplicationSettings.loadProfileString() does).
    function pick(key, fallback) {
        return profile[key] !== undefined ? profile[key] : fallback
    }

    // APP-WIDE SETTINGS //////////////////////////////////////////////////////
    readonly property bool isMacOS: base.isMacOS
    readonly property bool showMenubar: base.showMenubar
    readonly property bool newLineKeys: base.newLineKeys
    readonly property int cursorShape: base.cursorShape
    readonly property bool useCustomCommand: base.useCustomCommand
    readonly property string customCommand: base.customCommand
    readonly property real windowScaling: base.windowScaling
    readonly property real bloomQuality: base.bloomQuality
    readonly property real burnInQuality: base.burnInQuality
    readonly property real screenCurvatureSize: base.screenCurvatureSize
    readonly property real minBurnInFadeTime: base.minBurnInFadeTime
    readonly property real maxBurnInFadeTime: base.maxBurnInFadeTime
    readonly property real baseFontScaling: base.baseFontScaling
    readonly property real fontScaling: base.fontScaling
    readonly property real totalFontScaling: base.totalFontScaling
    readonly property var profilesList: base.profilesList

    /// Choosing a profile from the terminal's menu sets the app's profile.
    function loadProfileString(profileString) {
        base.loadProfileString(profileString)
    }

    // PROFILE SETTINGS ///////////////////////////////////////////////////////
    readonly property real windowOpacity: own ? pick("windowOpacity", 1.0) : base.windowOpacity
    readonly property real ambientLight: own ? pick("ambientLight", 0.2) : base.ambientLight
    readonly property real contrast: own ? pick("contrast", 0.80) : base.contrast
    readonly property real brightness: own ? pick("brightness", 0.5) : base.brightness

    readonly property string _backgroundColor: own ? pick("backgroundColor", "#000000") : base._backgroundColor
    readonly property string _fontColor: own ? pick("fontColor", "#ff8100") : base._fontColor
    // In office mode, outside the curved picture is the tube's dark edge.
    readonly property string _frameColor: officeMode ? "#000000" : own ? pick("frameColor", "#ffffff") : base._frameColor
    readonly property real saturationColor: own ? pick("saturationColor", 0.25) : base.saturationColor
    // The same formulas as ApplicationSettings.qml.
    readonly property string saturatedColor: Utils.mix(Utils.strToColor(_fontColor), Utils.strToColor("#FFFFFF"), (saturationColor * 0.5))
    readonly property color fontColor: Utils.mix(Utils.strToColor(_backgroundColor), Utils.strToColor(saturatedColor), (0.7 + (contrast * 0.3)))
    readonly property color backgroundColor: Utils.mix(Utils.strToColor(saturatedColor), Utils.strToColor(_backgroundColor), (0.7 + (contrast * 0.3)))
    readonly property color frameColor: Utils.strToColor(_frameColor)

    readonly property real staticNoise: own ? pick("staticNoise", 0.12) : base.staticNoise
    readonly property real screenCurvature: own ? pick("screenCurvature", 0.3) : base.screenCurvature
    readonly property real glowingLine: own ? pick("glowingLine", 0.2) : base.glowingLine
    readonly property real burnIn: own ? pick("burnIn", 0.25) : base.burnIn
    readonly property real bloom: own ? pick("bloom", 0.55) : base.bloom
    readonly property real chromaColor: own ? pick("chromaColor", 0.25) : base.chromaColor
    readonly property real jitter: own ? pick("jitter", 0.2) : base.jitter
    readonly property real horizontalSync: own ? pick("horizontalSync", 0.08) : base.horizontalSync
    readonly property real flickering: own ? pick("flickering", 0.1) : base.flickering
    readonly property real rgbShift: own ? pick("rgbShift", 0.0) : base.rgbShift
    readonly property bool blinkingCursor: own ? pick("blinkingCursor", false) : base.blinkingCursor

    readonly property real _frameShininess: officeMode ? 0 : own ? pick("frameShininess", 0.2) : base._frameShininess
    readonly property real frameShininess: _frameShininess * 0.5

    readonly property real _frameSize: officeMode ? 0 : own ? pick("frameSize", 0.2) : base._frameSize
    readonly property real frameSize: _frameSize * 0.05

    readonly property real _screenRadius: own ? pick("screenRadius", 0.2) : base._screenRadius
    readonly property real screenRadius: Utils.lint(4.0, 120.0, _screenRadius)

    readonly property real _margin: own ? pick("margin", 0.5) : base._margin
    readonly property real margin: Utils.lint(1.0, 40.0, _margin) + (1.0 - Math.SQRT1_2) * screenRadius

    readonly property bool frameEnabled: !officeMode && (ambientLight > 0 || _frameSize > 0 || screenCurvature > 0)

    // FONT ///////////////////////////////////////////////////////////////////
    readonly property int rasterization: own ? pick("rasterization", 0) : base.rasterization
    readonly property int fontSource: own ? pick("fontSource", 0) : base.fontSource
    readonly property string fontName: own ? pick("fontName", "TERMINESS_SCALED") : base.fontName
    readonly property real fontWidth: own ? pick("fontWidth", 1.0) : base.fontWidth
    readonly property real lineSpacing: own ? pick("lineSpacing", 0.1) : base.lineSpacing

    /// A tab with its own profile has its own font manager, so it can use a
    /// different font; others share the app's.
    property QtObject _ownFontManager: null
    readonly property QtObject fontManager: _ownFontManager ? _ownFontManager : base.fontManager
    readonly property bool lowResolutionFont: fontManager ? fontManager.lowResolutionFont : false

    property Component _fontManagerComponent: Component {
        FontManager {
            baseFontScaling: tabSettings.baseFontScaling
            fontScaling: tabSettings.fontScaling
            fontSource: tabSettings.fontSource
            rasterization: tabSettings.rasterization
            fontName: tabSettings.fontName
            fontWidth: tabSettings.fontWidth
            lineSpacing: tabSettings.lineSpacing
        }
    }

    function updateFontManager() {
        if (own && !_ownFontManager) {
            _ownFontManager = _fontManagerComponent.createObject(tabSettings)
        } else if (!own && _ownFontManager) {
            const old = _ownFontManager
            _ownFontManager = null
            old.destroy()
        }
    }

    onOwnChanged: updateFontManager()
    Component.onCompleted: updateFontManager()
}
