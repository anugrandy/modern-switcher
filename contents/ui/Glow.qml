// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Shapes

// Soft light at the top of the wheel; the parent rotates this item to follow the selected slice.
// Ellipses are built as a round gradient on a stretched shape, then scaled back (QML has no elliptical gradient).
Item {
    id: root

    required property var theme
    property color accent
    property real diameter: 400
    property real strength: 1
    property bool curve: true

    width: diameter
    height: diameter
    opacity: theme.glowOpacity * strength

    readonly property color coreColor: Qt.tint(accent, Qt.rgba(1, 1, 1, 1 - theme.glowCoreMix))

    component GlowLayer: Shape {
        id: layer
        property real diameter
        property real rx
        property real ry
        property color tone
        property real stopEnd
        property bool curve: true
        readonly property real k: ry / rx
        readonly property real h: diameter / k

        width: diameter
        height: h
        transform: Scale { yScale: layer.k }
        preferredRendererType: layer.curve ? Shape.CurveRenderer : Shape.GeometryRenderer

        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: layer.width / 2
                centerY: 0
                centerRadius: layer.rx
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0; color: layer.tone }
                GradientStop { position: layer.stopEnd; color: Qt.rgba(layer.tone.r, layer.tone.g, layer.tone.b, 0) }
            }
            PathSvg {
                path: "M 0 " + (layer.h / 2)
                    + " A " + (layer.width / 2) + " " + (layer.h / 2) + " 0 1 1 " + layer.width + " " + (layer.h / 2)
                    + " A " + (layer.width / 2) + " " + (layer.h / 2) + " 0 1 1 0 " + (layer.h / 2) + " Z"
            }
        }
    }

    // Wide layer (60% x 32% ellipse)
    GlowLayer {
        diameter: root.diameter
        curve: root.curve
        rx: root.diameter * 0.60
        ry: root.diameter * 0.32
        tone: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, root.theme.glowBroadAlpha)
        stopEnd: 0.72
    }

    // Brighter core layer (34% x 14% ellipse)
    GlowLayer {
        diameter: root.diameter
        curve: root.curve
        rx: root.diameter * 0.34
        ry: root.diameter * 0.14
        tone: root.coreColor
        stopEnd: 0.80
    }
}
