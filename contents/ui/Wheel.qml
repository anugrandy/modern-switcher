// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// The wheel: body, dividers, selected wedge, arcs, glow, icons, center preview, mouse and page counter.
Item {
    id: root

    required property var theme
    property var entries: []
    property int count: 0
    property int currentIndex: 0
    property real diameter: 400
    property real screenAspect: 1.78

    signal indexRequested(int index)
    signal activateRequested(int index)
    signal stepRequested(int delta)

    // No paging: all windows share one wheel, slice count = window count
    readonly property int pageSize: Math.max(1, count)
    readonly property int pageCount: Math.max(1, Math.ceil(count / pageSize))
    readonly property int safeIndex: Math.max(0, Math.min(currentIndex, Math.max(0, count - 1)))
    readonly property int page: Math.floor(safeIndex / pageSize)
    readonly property int slot: safeIndex % pageSize
    readonly property int slotsOnPage: Math.max(1, Math.min(pageSize, count - page * pageSize))
    readonly property real stepDeg: 360 / slotsOnPage
    readonly property real wedgeHalf: Math.min(179, stepDeg / 2 - Math.min(2, stepDeg * 0.09))
    readonly property real arcHalf: Math.min(theme.arcHalfDeg, wedgeHalf * 0.85)
    readonly property real curArcHalf: Math.min(theme.currentArcHalfDeg, wedgeHalf * 0.75)
    // Wide slices (few windows): effects are toned down
    readonly property real intensity: Math.min(1, theme.intensityRefDeg / stepDeg)
    readonly property real iconFit: slotsOnPage <= 2 ? 1 : Math.max(theme.minIconFit, Math.min(1,
        2 * theme.iconOrbit * Math.sin(Math.PI / slotsOnPage) / (theme.iconSize * 1.45)))
    readonly property real u: diameter / theme.bodyRadius / 2
    readonly property var current: entries[safeIndex]

    // Accent follows the selected app (or the configured mode), with a smooth transition
    readonly property color targetAccent: {
        if (theme.accentMode === "app")
            return current ? current.accent : theme.defaultAccent;
        if (theme.accentMode === "plasma")
            return theme.defaultAccent;
        return theme.fixedAccent;
    }
    property color accent: theme.defaultAccent
    onTargetAccentChanged: { rapid = isRapid(); accent = targetAccent; }
    Behavior on accent {
        enabled: root.animReady && !root.rapid
        ColorAnimation { duration: root.theme.colorDuration }
    }

    // Rotation angle: always the shortest path, with a small overshoot
    property real angle: 0
    property bool animReady: false
    property bool rapid: false
    property double lastMove: 0
    property int rapidDur: theme.rapidDuration
    Behavior on angle {
        enabled: root.animReady
        NumberAnimation {
            duration: root.rapid ? root.rapidDur : root.theme.moveDuration
            easing.type: root.rapid ? Easing.Linear : Easing.BezierSpline
            easing.bezierCurve: root.theme.moveCurve
        }
    }
    // Every new index immediately starts a new rotation; the Behavior interrupts the old animation (no queue).
    onSafeIndexChanged: {
        var now = Date.now();
        rapid = isRapid();
        // While spinning fast, duration = time between changes (max rapidDuration) so the wedge keeps up.
        rapidDur = theme.rapidDuration <= 0 ? 0 : Math.max(25, Math.min(theme.rapidDuration, now - lastMove));
        lastMove = now;
        if (theme.debug)
            console.warn("modernswitcher: index", safeIndex, "rapid", rapid,
                         "| app:", current ? current.appName : "-",
                         "| color:", current ? current.accent : "-",
                         "| iconName:", current ? "[" + current.iconName + "]" : "-",
                         "| title:", current ? "[" + current.title + "]" : "-");
        retarget();
    }
    onStepDegChanged: retarget()
    function isRapid() {
        return (Date.now() - lastMove) < theme.rapidThresholdMs;
    }
    function retarget() {
        // Computed from currentIndex and count directly (not from derived properties) so it never reads a stale value.
        var n = Math.max(1, count);
        var idx = Math.max(0, Math.min(currentIndex, n - 1));
        var d = (((idx * (360 / n) - angle) % 360) + 540) % 360 - 180;
        angle = angle + d;
    }

    // Appear animation (scale + fade)
    property real appear: 0
    Behavior on appear {
        NumberAnimation {
            duration: root.theme.showDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.theme.showCurve
        }
    }

    Component.onCompleted: {
        angle = Math.max(0, Math.min(currentIndex, Math.max(1, count) - 1)) * (360 / Math.max(1, count));
        accent = targetAccent;
        animReady = true;
        appear = 1;
    }

    // Logs frames slower than 40 ms (only when Theme.debug is true)
    FrameAnimation {
        running: root.theme.debug
        onTriggered: {
            if (frameTime > 0.04)
                console.warn("modernswitcher: slow frame", Math.round(frameTime * 1000), "ms");
        }
    }

    function withAlpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.appear
        scale: root.theme.showStartScale + (1 - root.theme.showStartScale) * root.appear
        transformOrigin: Item.Center

        // Soft outer shadow (currently hidden)
        Shape {
            id: shadow
            visible: false
            width: root.diameter * 1.4
            height: width
            x: (content.width - width) / 2
            y: (content.height - height) / 2 + root.diameter * 0.03
            preferredRendererType: root.theme.curveRenderer ? Shape.CurveRenderer : Shape.GeometryRenderer
            ShapePath {
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: shadow.width / 2
                    centerY: shadow.height / 2
                    centerRadius: shadow.width / 2
                    focalX: centerX
                    focalY: centerY
                    GradientStop { position: 0.00; color: "#00000000" }
                    GradientStop { position: 0.70; color: "#00000000" }
                    GradientStop { position: 0.715; color: root.theme.shadowColor }
                    GradientStop { position: 1.00; color: "#00000000" }
                }
                PathSvg {
                    path: root.theme.circleAt(shadow.width / 2, shadow.height / 2, shadow.width / 2)
                }
            }
        }

        // Wheel body (dark, transparent or solid)
        Rectangle {
            id: body
            width: root.diameter
            height: width
            anchors.centerIn: parent
            radius: width / 2
            color: root.theme.bodyColor
            border.width: 1
            border.color: root.theme.transparentMode ? root.theme.edgeGlass : root.theme.edgeSolid
        }

        // Frost: soft white highlight on top of the wheel (stand-in for real blur, see Theme.qml)
        Rectangle {
            width: root.diameter
            height: width
            anchors.centerIn: parent
            radius: width / 2
            visible: root.theme.frostAlpha > 0
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.theme.frostAlpha) }
                GradientStop { position: 0.6; color: Qt.rgba(1, 1, 1, 0) }
            }
        }

        // Glow at the top of the wheel, rotates with the selection
        Glow {
            theme: root.theme
            accent: root.accent
            diameter: root.diameter
            curve: root.theme.curveRenderer
            anchors.centerIn: parent
            rotation: root.angle
            strength: root.intensity
            visible: root.slotsOnPage >= 3
        }

        // Vector layer in design units (460 x 460)
        Item {
            id: design
            width: root.theme.designSize
            height: width
            anchors.centerIn: parent
            scale: root.u

            Shape {
                anchors.fill: parent
                preferredRendererType: root.theme.curveRenderer ? Shape.CurveRenderer : Shape.GeometryRenderer
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: root.theme.dividerColor
                    strokeWidth: 1
                    PathSvg { path: root.theme.dividersPath(root.slotsOnPage) }
                }
                ShapePath {
                    fillColor: root.theme.ringFill
                    strokeColor: root.theme.ringStroke
                    strokeWidth: 1
                    PathSvg { path: root.theme.circlePath(root.theme.innerRingRadius) }
                }
            }

            Item {
                id: rotor
                anchors.fill: parent
                rotation: root.angle
                visible: root.count > 0

                Shape {
                    anchors.fill: parent
                    preferredRendererType: root.theme.curveRenderer ? Shape.CurveRenderer : Shape.GeometryRenderer

                    // Current arc on the outer edge
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x1: root.theme.center - root.theme.currentArcFadeHalfWidth
                            y1: 0
                            x2: root.theme.center + root.theme.currentArcFadeHalfWidth
                            y2: 0
                            GradientStop { position: 0.0; color: root.withAlpha(root.accent, 0) }
                            GradientStop { position: 0.5; color: root.accent }
                            GradientStop { position: 1.0; color: root.withAlpha(root.accent, 0) }
                        }
                        PathSvg {
                            path: root.theme.sector(
                                root.theme.currentArcRadius - root.theme.currentArcWidth / 2,
                                root.theme.currentArcRadius + root.theme.currentArcWidth / 2,
                                -root.curArcHalf, root.curArcHalf)
                        }
                    }

                    // Selected wedge (inside the ring, never leaves the circle)
                    ShapePath {
                        strokeColor: root.theme.wedgeStroke
                        strokeWidth: 1
                        joinStyle: ShapePath.RoundJoin
                        fillGradient: RadialGradient {
                            centerX: root.theme.center
                            centerY: root.theme.center
                            centerRadius: root.theme.bodyRadius
                            focalX: centerX
                            focalY: centerY
                            GradientStop { position: root.theme.wedgeGradientStart; color: root.withAlpha(root.accent, root.theme.wedgeInnerAlpha * root.intensity) }
                            GradientStop { position: 1.0; color: root.withAlpha(root.accent, root.theme.wedgeOuterAlpha * root.intensity) }
                        }
                        PathSvg {
                            path: root.theme.sector(root.theme.wedgeInner, root.theme.wedgeOuter,
                                                    -root.wedgeHalf, root.wedgeHalf)
                        }
                    }

                    // Bright arc on the outer edge of the wedge
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x1: root.theme.center - root.theme.arcFadeHalfWidth
                            y1: 0
                            x2: root.theme.center + root.theme.arcFadeHalfWidth
                            y2: 0
                            GradientStop { position: 0.0; color: root.withAlpha(root.accent, 0) }
                            GradientStop { position: 0.5; color: Qt.tint(root.accent, Qt.rgba(1, 1, 1, 1 - root.theme.glowCoreMix)) }
                            GradientStop { position: 1.0; color: root.withAlpha(root.accent, 0) }
                        }
                        PathSvg {
                            path: root.theme.sector(
                                root.theme.arcRadius - root.theme.arcWidth / 2,
                                root.theme.arcRadius + root.theme.arcWidth / 2,
                                -root.arcHalf, root.arcHalf)
                        }
                    }
                }
            }
        }

        // Slices (icon + number + badge)
        Repeater {
            model: root.slotsOnPage
            delegate: Slice {
                id: slice
                required property int index
                readonly property real orbit: root.theme.iconOrbit * root.u
                readonly property real ang: index * root.stepDeg * Math.PI / 180
                theme: root.theme
                entry: root.entries[root.page * root.pageSize + index]
                number: index + 1
                selected: index === root.slot && entry !== undefined
                accent: root.accent
                unit: root.u
                fit: root.iconFit
                instant: root.rapid
                x: content.width / 2 + orbit * Math.sin(ang)
                y: content.height / 2 - orbit * Math.cos(ang)
            }
        }

        // Center preview
        CenterPreview {
            theme: root.theme
            entry: root.current
            diameter: root.diameter
            screenAspect: root.screenAspect
            selectedKey: root.safeIndex
            anchors.centerIn: parent
            visible: root.count > 0
        }

        // Page counter
        Rectangle {
            visible: root.pageCount > 1
            height: root.diameter * root.theme.pagerFontFactor * 1.9
            width: pagerText.implicitWidth + height
            radius: height / 2
            color: root.theme.pagerBg
            x: (content.width - width) / 2
            y: content.height / 2 + root.diameter * root.theme.pagerOffsetFactor - height / 2
            Text {
                id: pagerText
                anchors.centerIn: parent
                text: "\u2039   " + (root.page + 1) + " / " + root.pageCount + "   \u203a"
                color: root.theme.pagerText
                font.pixelSize: Math.max(10, Math.round(root.diameter * root.theme.pagerFontFactor))
            }
        }
    }

    // Mouse: hover selects (with deadzone), click activates, scroll moves the selection
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: root.theme.mouseHover
        acceptedButtons: root.theme.mouseClick ? Qt.LeftButton : Qt.NoButton

        property real startX: -1
        property real startY: -1
        property bool armed: false

        // -1 = center deadzone, -2 = outside the wheel, otherwise slice number
        function slotAt(mx, my) {
            var dx = mx - width / 2;
            var dy = my - height / 2;
            var dist = Math.sqrt(dx * dx + dy * dy);
            if (dist < root.theme.deadzone * root.diameter)
                return -1;
            if (dist > root.diameter / 2 * 1.04)
                return -2;
            var a = Math.atan2(dx, -dy) * 180 / Math.PI;
            if (a < 0)
                a += 360;
            return Math.round(a / root.stepDeg) % root.slotsOnPage;
        }

        onPositionChanged: (m) => {
            if (!root.theme.mouseHover)
                return;
            // Ignore the first position event and tiny moves: if the wheel appears under the cursor,
            // the Alt+Tab selection must not be overwritten.
            if (startX < 0) {
                startX = m.x;
                startY = m.y;
                return;
            }
            if (!armed) {
                var ddx = m.x - startX, ddy = m.y - startY;
                if (ddx * ddx + ddy * ddy < root.theme.hoverArmDistance * root.theme.hoverArmDistance)
                    return;
                armed = true;
            }
            var s = slotAt(m.x, m.y);
            if (s >= 0) {
                var idx = root.page * root.pageSize + s;
                if (idx < root.count && idx !== root.safeIndex)
                    root.indexRequested(idx);
            }
        }

        onClicked: (m) => {
            var s = slotAt(m.x, m.y);
            if (s >= 0) {
                var idx = root.page * root.pageSize + s;
                if (idx < root.count)
                    root.activateRequested(idx);
            } else if (s === -1 && root.count > 0) {
                root.activateRequested(root.safeIndex);
            }
        }

        onWheel: (w) => {
            if (!root.theme.mouseWheel)
                return;
            root.stepRequested(w.angleDelta.y > 0 ? -1 : 1);
        }
    }
}
