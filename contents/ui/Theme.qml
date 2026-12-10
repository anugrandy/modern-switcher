// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

// All sizes, durations and colors live in this file.
// Geometry uses design units on a 460 x 460 canvas (same as the viewBox of the HTML reference).
// The wheel radius is 200 units, mapped to screen pixels by Wheel.u.
QtObject {
    id: theme

    // ===== 1. USER SETTINGS =====
    property bool transparentMode: true  // true = transparent, false = solid
    property real bgOpacity: 0.77  // 0.0 - 1.0 (transparent mode only)
    property real blurAmount: 12  // 0 - 24, drawn as a soft "frost" highlight (see section 5)
    readonly property real blurMax: 24

    // ===== 1a. ACCENT COLOR (glow, wedge, arcs) =====
    // accentMode: "fixed" = one fixed color (fixedAccent), default
    //             "app"   = follow each app's color (see AccentColors.qml)
    //             "plasma" = use the Plasma accent color
    // fixedAccent examples: blue "#2b9af3", purple "#8b5cf6", green "#22c55e", red "#ef4444", orange "#f97316", pink "#ec4899", white "#e5e7eb"
    readonly property string accentMode: "fixed"
    readonly property color fixedAccent: "#2b9af3"

    // ===== 1d. MANUAL ICON OVERRIDES =====
    // Use when KWin reports the wrong icon for a window (for example a website wrapped as an app).
    // match = part of the window title (case-insensitive) or the KWin icon name.
    // icon  = icon theme name (e.g. "firefox") or an image file URL ("file:///home/user/logo.png").
    // Example (remove the leading // to use it):
    //   { match: "My App", icon: "file:///home/user/Pictures/logo.png" },
    readonly property var iconOverrides: [
    ]
    function iconOverride(title, iconName) {
        var t = String(title || "").toLowerCase();
        var n = String(iconName || "").toLowerCase();
        for (var i = 0; i < iconOverrides.length; ++i) {
            var m = String(iconOverrides[i].match || "").toLowerCase();
            if (m !== "" && (t.indexOf(m) >= 0 || n === m))
                return iconOverrides[i].icon;
        }
        return "";
    }

    // ===== 1b. DIAGNOSTICS =====
    readonly property bool debug: false // true = log selection changes and slow frames to the journal (keep false for release)
    readonly property bool curveRenderer: true  // try false if the wheel is slow or freezes while Alt+Tab is held
    readonly property bool handleKeys: true  // false = QML ignores all keys (KWin only)

    // ===== 1c. MOUSE =====
    readonly property bool mouseHover: false  // true = hovering a slice selects it
    readonly property bool mouseWheel: false  // true = scroll wheel moves the selection
    readonly property bool mouseClick: true  // true = clicking a slice activates that window

    // ===== 2. GENERAL SIZES =====
    readonly property int sliceCount: 8
    readonly property real stepDeg: 360 / sliceCount
    readonly property real wheelGridUnits: 20  // wheel diameter = 20 x Kirigami gridUnit
    readonly property real maxScreenFraction: 0.5  // wheel is at most 50% of the shorter screen side
    readonly property real canvasFactor: 1.3  // dialog = diameter x 1.3 (room for the outer arc and glow)
    readonly property real deadzone: 0.28  // x wheel diameter; hover is ignored inside
    readonly property real intensityRefDeg: 50  // slices this wide (or narrower) get full effect strength; wider slices are toned down
    readonly property real minIconFit: 0.3  // smallest icon scale when there are very many windows
    readonly property real hoverArmDistance: 6  // px the mouse must move before hover may select

    // ===== 3. GEOMETRY (design units, center 230,230) =====
    readonly property real designSize: 460
    readonly property real center: 230
    readonly property real bodyRadius: 200
    readonly property real innerRingRadius: 112
    readonly property real dividerInner: 122
    readonly property real dividerOuter: 190
    readonly property real dividerOffsetDeg: 22.5
    readonly property real wedgeInner: 116
    readonly property real wedgeOuter: 196
    readonly property real wedgeHalfDeg: 20.5
    readonly property real arcRadius: 195
    readonly property real arcWidth: 3
    readonly property real arcHalfDeg: 17
    readonly property real arcFadeHalfWidth: 64  // half-width of the bright arc gradient
    readonly property real currentArcRadius: 200
    readonly property real currentArcWidth: 4
    readonly property real currentArcHalfDeg: 15
    readonly property real currentArcFadeHalfWidth: 52  // half-width of the current arc gradient
    readonly property real iconOrbit: 156  // distance from wheel center to icon center
    readonly property real iconSize: 44
    readonly property real iconCenterOffsetY: -2
    readonly property real selectedScale: 1.32
    readonly property real badgeRadius: 9.5
    readonly property real badgeOffsetX: 19
    readonly property real badgeOffsetY: -22
    readonly property real badgeFont: 12
    readonly property real numberFont: 11
    readonly property real numberOffsetY: 31
    readonly property real haloFactor: 2.2  // icon glow diameter = iconSize x 2.2

    // Center preview (fractions of the wheel diameter)
    readonly property real thumbWidthFactor: 0.3605
    readonly property real thumbUnderlineFactor: 0.0046
    readonly property real centerGapFactor: 0.021
    readonly property real centerNameFactor: 0.0474
    readonly property real centerTitleFactor: 0.0276
    readonly property real centerShiftFactor: 0.013
    readonly property real centerTextWidthFactor: 0.52
    readonly property real textFitFactor: 0.92  // text may use at most 92% of the inner circle width at its position

    // Page counter
    readonly property real pagerOffsetFactor: 0.575
    readonly property real pagerFontFactor: 0.03

    // ===== 4. COLORS =====
    readonly property color defaultAccent: Kirigami.Theme.highlightColor  // fallback when the app is unknown
    readonly property color bodyBase: Qt.rgba(16 / 255, 19 / 255, 28 / 255, 1)
    readonly property color edgeSolid: "#1fffffff"
    readonly property color edgeGlass: "#33ffffff"  // slightly brighter so the edge stays visible when transparent
    readonly property color dividerColor: "#14ffffff"
    readonly property color ringFill: "#05ffffff"
    readonly property color ringStroke: "#528fa3cc"
    readonly property color wedgeStroke: "#24ffffff"
    readonly property color numberColor: "#8cffffff"
    readonly property color emptyDotColor: "#26ffffff"
    readonly property color badgeBg: "#ffffff"
    readonly property color badgeText: "#111111"
    readonly property color centerNameColor: "#e7ebf4"
    readonly property color centerTitleColor: "#c9d1e3"
    readonly property color thumbBg: "#16181f"
    readonly property color thumbBorder: "#1cffffff"
    readonly property color thumbUnderline: "#b9c3d8"
    readonly property color pagerBg: "#b3101218"
    readonly property color pagerText: "#d9e0f0"
    readonly property color shadowColor: "#80000000"
    readonly property real wedgeInnerAlpha: 0.05
    readonly property real wedgeOuterAlpha: 0.20
    readonly property real wedgeGradientStart: 0.56
    readonly property real haloAlpha: 0.12
    readonly property real glowOpacity: 0.12
    readonly property real glowBroadAlpha: 0.30
    readonly property real glowCoreMix: 0.40  // accent vs white mix for the glow core

    // ===== 5. BACKGROUND EFFECTS =====
    readonly property real effectiveOpacity: transparentMode ? Math.max(0, Math.min(1, bgOpacity)) : 1.0
    readonly property real effectiveBlur: transparentMode ? Math.max(0, Math.min(blurMax, blurAmount)) : 0
    // NOTE: QML alone cannot blur the desktop behind a round window.
    // The blur value is used as a soft white "frost" highlight at the top of the wheel, not a real blur.
    readonly property real frostAlpha: (effectiveBlur / blurMax) * 0.10
    readonly property color bodyColor: Qt.rgba(bodyBase.r, bodyBase.g, bodyBase.b, effectiveOpacity)

    // ===== 6. ANIMATION (follows Plasma's animation settings) =====
    // Kirigami.Units.longDuration is 0 when animations are disabled in Plasma,
    // so every duration below becomes 0.
    readonly property real animFactor: Math.max(0, Math.min(1.5, Kirigami.Units.longDuration / 200))
    readonly property int showDuration: Math.round(300 * animFactor)
    readonly property int moveDuration: Math.round(420 * animFactor)
    // While Alt+Tab is held (selection changes faster than rapidThresholdMs) the wheel spins smoothly without overshoot
    readonly property int rapidThresholdMs: 300
    readonly property int rapidDuration: Math.round(110 * animFactor)
    readonly property int zoomDuration: Math.round(320 * animFactor)
    readonly property int colorDuration: Math.round(350 * animFactor)
    readonly property int centerFadeDuration: Math.round(220 * animFactor)
    // Same curves as the cubic-bezier values in the HTML reference
    readonly property var showCurve: [0.2, 0.9, 0.3, 1.0, 1.0, 1.0]
    readonly property var moveCurve: [0.3, 1.1, 0.4, 1.0, 1.0, 1.0]
    readonly property var zoomCurve: [0.3, 1.6, 0.4, 1.0, 1.0, 1.0]
    readonly property real showStartScale: 0.93

    // ===== 7. PATH BUILDERS (SVG) =====
    function pt(r, deg) {
        var t = deg * Math.PI / 180;
        return [center + r * Math.sin(t), center - r * Math.cos(t)];
    }
    function circleAt(cx, cy, r) {
        return "M " + (cx - r) + " " + cy
            + " A " + r + " " + r + " 0 1 1 " + (cx + r) + " " + cy
            + " A " + r + " " + r + " 0 1 1 " + (cx - r) + " " + cy + " Z";
    }
    function circlePath(r) {
        return circleAt(center, center, r);
    }
    // Ring sector from radius r1 to r2, angle a..b (degrees, 0 = top, clockwise)
    function sector(r1, r2, a, b) {
        var p = pt(r2, a), s = pt(r2, b), e = pt(r1, b), g = pt(r1, a);
        return "M " + p[0] + " " + p[1]
            + " A " + r2 + " " + r2 + " 0 " + ((b - a) > 180 ? 1 : 0) + " 1 " + s[0] + " " + s[1]
            + " L " + e[0] + " " + e[1]
            + " A " + r1 + " " + r1 + " 0 " + ((b - a) > 180 ? 1 : 0) + " 0 " + g[0] + " " + g[1] + " Z";
    }
    function dividersPath(n) {
        var d = "";
        if (n < 2)
            return "M 0 0";
        var step = 360 / n;
        for (var k = 0; k < n; ++k) {
            var deg = step / 2 + k * step;
            var a = pt(dividerInner, deg), b = pt(dividerOuter, deg);
            d += "M " + a[0] + " " + a[1] + " L " + b[0] + " " + b[1] + " ";
        }
        return d;
    }
}
