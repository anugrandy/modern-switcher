// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

// Wheel center: app name, window thumbnail, window title.
// The thumbnail is drawn by the compositor, so nothing can be layered on top of it.
// The window icon sits behind it and is what you see when compositing is off.
Item {
    id: root

    required property var theme
    property var entry
    property real diameter: 400
    property real screenAspect: 1.78
    property int selectedKey: 0  // changes on every selection -> crossfade

    readonly property real thumbW: diameter * theme.thumbWidthFactor
    readonly property real thumbH: thumbW / Math.max(1.3, Math.min(2.0, screenAspect))
    readonly property real gap: diameter * theme.centerGapFactor
    // Max text width = inner circle chord at the top/bottom edge of the center block, so text never leaves the circle.
    readonly property real innerR: theme.innerRingRadius * diameter / (theme.bodyRadius * 2)
    readonly property real textEdgeY: column.implicitHeight / 2 + diameter * 0.012
    readonly property real chordWidth: Math.max(diameter * 0.2,
        2 * Math.sqrt(Math.max(0, innerR * innerR - textEdgeY * textEdgeY)) * theme.textFitFactor)

    width: diameter * theme.centerTextWidthFactor
    height: column.implicitHeight

    property double lastChange: 0
    onSelectedKeyChanged: {
        // Skip the fade when the selection changes rapidly (avoids flicker)
        var now = Date.now();
        if (now - lastChange < theme.rapidThresholdMs) {
            fade.stop();
            column.opacity = 1;
            shift.y = 0;
        } else {
            fade.restart();
        }
        lastChange = now;
    }

    ParallelAnimation {
        id: fade
        NumberAnimation { target: column; property: "opacity"; from: 0.2; to: 1; duration: root.theme.centerFadeDuration; easing.type: Easing.OutQuad }
        NumberAnimation { target: shift; property: "y"; from: root.diameter * root.theme.centerShiftFactor; to: 0; duration: root.theme.centerFadeDuration; easing.type: Easing.OutQuad }
    }

    Column {
        id: column
        width: parent.width
        spacing: root.gap
        transform: Translate { id: shift }

        Text {
            width: Math.min(parent.width, root.chordWidth)
            anchors.horizontalCenter: parent.horizontalCenter
            wrapMode: Text.NoWrap
            text: root.entry ? root.entry.appName : ""
            color: root.theme.centerNameColor
            font.pixelSize: Math.max(10, Math.round(root.diameter * root.theme.centerNameFactor))
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Item {
            id: frame
            width: root.thumbW
            height: root.thumbH
            anchors.horizontalCenter: parent.horizontalCenter

            Rectangle {
                anchors.fill: parent
                color: root.theme.thumbBg
                border.width: 1
                border.color: root.theme.thumbBorder
            }

            Kirigami.Icon {
                visible: root.entry !== undefined
                source: root.entry ? root.entry.icon : ""
                width: parent.height * 0.42
                height: width
                anchors.centerIn: parent
            }

            Loader {
                anchors.fill: parent
                active: root.entry !== undefined
                sourceComponent: KWin.WindowThumbnail {
                    wId: root.entry ? root.entry.wid : 0
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: Math.max(2, root.diameter * root.theme.thumbUnderlineFactor)
                color: root.theme.thumbUnderline
            }
        }

        Text {
            width: Math.min(parent.width, root.chordWidth)
            anchors.horizontalCenter: parent.horizontalCenter
            wrapMode: Text.NoWrap
            text: root.entry ? root.entry.title : ""
            color: root.theme.centerTitleColor
            font.pixelSize: Math.max(9, Math.round(root.diameter * root.theme.centerTitleFactor))
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            maximumLineCount: 1
            textFormat: Text.PlainText
        }
    }
}
