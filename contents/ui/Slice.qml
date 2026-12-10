// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// One slice: icon, glow, number and window-count badge.
// The item's (x, y) is the slot center; the item itself has size 0.
Item {
    id: root

    required property var theme
    property var entry  // undefined = empty slot
    property int number: 1
    property bool selected: false
    property color accent
    property real unit: 1
    property bool instant: false  // true while Alt+Tab is held: skip zoom/halo animation
    property real fit: 1  // 0.3 - 1: icons shrink when there are many windows

    width: 0
    height: 0

    readonly property real iconPx: theme.iconSize * unit * fit
    readonly property real iconCy: theme.iconCenterOffsetY * unit
    property real zoom: selected ? theme.selectedScale : 1.0
    Behavior on zoom {
        enabled: !root.instant
        NumberAnimation {
            duration: root.theme.zoomDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.theme.zoomCurve
        }
    }

    // Soft accent glow behind the selected icon
    Shape {
        id: halo
        width: root.iconPx * root.theme.haloFactor
        height: width
        x: -width / 2
        y: root.iconCy - height / 2
        opacity: root.selected ? 1 : 0
        visible: opacity > 0
        preferredRendererType: root.theme.curveRenderer ? Shape.CurveRenderer : Shape.GeometryRenderer
        Behavior on opacity {
            enabled: !root.instant
            NumberAnimation { duration: root.theme.zoomDuration }
        }
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: halo.width / 2
                centerY: halo.height / 2
                centerRadius: halo.width / 2
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.30; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, root.theme.haloAlpha) }
                GradientStop { position: 1.00; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0) }
            }
            PathSvg {
                path: root.theme.circleAt(halo.width / 2, halo.height / 2, halo.width / 2)
            }
        }
    }

    // Real icon from the user's icon theme (value from the KWin model)
    Kirigami.Icon {
        visible: root.entry !== undefined
        source: root.entry ? root.entry.icon : ""
        width: root.iconPx * root.zoom
        height: width
        x: -width / 2
        y: root.iconCy - height / 2
    }

    // Small dot for an empty slot
    Rectangle {
        visible: root.entry === undefined
        width: 5 * root.unit
        height: width
        radius: width / 2
        color: root.theme.emptyDotColor
        x: -width / 2
        y: root.iconCy - height / 2
    }

    // Window-count badge (only when the app has more than one window)
    Rectangle {
        visible: root.entry !== undefined && root.entry.group > 1
        width: root.theme.badgeRadius * 2 * root.unit * Math.max(0.7, root.fit)
        height: width
        radius: width / 2
        color: root.theme.badgeBg
        x: root.theme.badgeOffsetX * root.unit * root.fit - width / 2
        y: root.theme.badgeOffsetY * root.unit * root.fit + root.iconCy * (1 - root.fit) - height / 2
        Text {
            anchors.centerIn: parent
            text: root.entry ? root.entry.group : ""
            color: root.theme.badgeText
            font.pixelSize: Math.max(8, Math.round(root.theme.badgeFont * root.unit * Math.max(0.7, root.fit)))
            font.bold: true
        }
    }

    // Number 1-8
    Text {
        visible: root.entry !== undefined && root.number <= 8 && root.fit > 0.7
        text: root.number
        color: root.theme.numberColor
        font.pixelSize: Math.max(8, Math.round(root.theme.numberFont * root.unit))
        x: -width / 2
        y: root.iconCy + (22 * root.fit + 11) * root.unit - height / 2
    }
}
