import QtQuick 6.0
import QtQuick.Controls 6.0
import Qt5Compat.GraphicalEffects 6.0
import QtQuick.Shapes 6.0

pragma ComponentBehavior: Bound

Item {
    id: control

    // ==================== Ping Animation Status Indicator Properties ====================
    property string colorVariant: "neutral" // neutral, primary, secondary, accent, info, success, warning, error
    property string sizeVariant: "md" // xs, sm, md, lg, xl
    property bool ping: true
    property bool bounce: false
    property real depth: 0.6
    property real highlightGain: 4
    property int pingDuration: 1000
    property int bounceDuration: 1000
    property bool highPerformanceMode: false
    property int shadowSamples: highPerformanceMode ? 8 : 16
    property real bounceAmplitudeRatio: 0.25

    // Render verification properties
    property string renderStatus: "UI_RENDER_OK"
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minSize: 16

    // Internal computed properties
    QtObject {
        id: internal

        readonly property color colorNeutral: "#6b7280"
        readonly property color colorPrimary: "#3b82f6"
        readonly property color colorSecondary: "#8b5cf6"
        readonly property color colorAccent: "#10b981"
        readonly property color colorInfo: "#06b6d4"
        readonly property color colorSuccess: "#22c55e"
        readonly property color colorWarning: "#f59e0b"
        readonly property color colorError: "#ef4444"

        readonly property color baseColor: {
            switch (control.colorVariant) {
                case "primary": return colorPrimary
                case "secondary": return colorSecondary
                case "accent": return colorAccent
                case "info": return colorInfo
                case "success": return colorSuccess
                case "warning": return colorWarning
                case "error": return colorError
                default: return colorNeutral
            }
        }

        readonly property color shadowColor: {
            return Qt.rgba(
                baseColor.r,
                baseColor.g,
                baseColor.b,
                Math.max(0, Math.min(1, control.depth))
            )
        }

        readonly property real sizeBase: 16
        readonly property real sizeMultiplier: {
            switch (control.sizeVariant) {
                case "xs": return 0.25
                case "sm": return 0.5
                case "md": return 1.0
                case "lg": return 1.5
                case "xl": return 2.0
                default: return 1.0
            }
        }

        readonly property real currentSize: sizeBase * sizeMultiplier
        readonly property real shadowBlur: currentSize * 0.2
    }

    width: internal.currentSize
    height: internal.currentSize

    // Main content container
    Item {
        id: content
        x: 0
        y: 0
        width: parent.width
        height: parent.height
        clip: false

        // Main circle with shadow
        Rectangle {
            id: circle
            anchors.fill: parent
            radius: width / 2
            color: internal.baseColor

            // Qt6 shadow effect using DropShadow
            layer.enabled: true
            layer.smooth: true
            layer.effect: DropShadow {
                radius: 3
                samples: control.shadowSamples
                color: internal.shadowColor
                verticalOffset: 2
                horizontalOffset: 0
                transparentBorder: true
            }
        }

        // Radial gradient highlight layer
        Shape {
            id: highlight
            anchors.fill: parent
            z: 1
            ShapePath {
                strokeWidth: 0
                fillGradient: RadialGradient {
                    centerX: width * 0.35
                    centerY: height * 0.30
                    centerRadius: Math.max(width, height) * 0.5
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Math.min(1, Math.max(0, control.depth * 0.5 * control.highlightGain))) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
                startX: width / 2; startY: 0
                PathArc { x: width / 2; y: height; radiusX: width / 2; radiusY: height / 2 }
                PathArc { x: width / 2; y: 0; radiusX: width / 2; radiusY: height / 2 }
            }
        }
    }

    // Ping animation layer
    Rectangle {
        id: pingCircle
        anchors.fill: parent
        radius: width / 2
        color: internal.baseColor
        opacity: 1.0
        visible: control.ping
        z: -0.5
    }

    // Ping animation
    ParallelAnimation {
        id: pingAnim
        running: control.ping
        loops: Animation.Infinite
        PropertyAnimation {
            target: pingCircle
            property: "scale"
            from: 1.0; to: 2.0
            duration: control.pingDuration
            easing.type: Easing.OutCubic
        }
        PropertyAnimation {
            target: pingCircle
            property: "opacity"
            from: 1.0; to: 0.0
            duration: control.pingDuration
            easing.type: Easing.OutCubic
        }
    }

    // Bounce animation
    SequentialAnimation {
        id: bounceAnimation
        running: control.bounce
        loops: Animation.Infinite
        PropertyAnimation {
            target: content
            property: "y"
            from: -content.height * control.bounceAmplitudeRatio
            to: 0
            duration: control.bounceDuration / 2
            easing.type: Easing.OutCubic
        }
        PropertyAnimation {
            target: content
            property: "y"
            from: 0
            to: -content.height * control.bounceAmplitudeRatio
            duration: control.bounceDuration / 2
            easing.type: Easing.InCubic
        }
    }

    // Render verification logic with debounce Timer
    Timer {
        id: renderCheckTimer
        interval: 50
        repeat: false
        onTriggered: {
            if (!control.renderValid) {
                control.renderStatus = "UI_RENDER_FAIL"
                console.warn("[UI_RENDER_FAIL] PingAnimationStatusIndicator is not renderable: width=" + width + ", height=" + height + ", visible=" + visible)
            } else if (width < control.minSize || height < control.minSize) {
                control.renderStatus = "UI_RENDER_WARN"
                console.warn("[UI_RENDER_WARN] PingAnimationStatusIndicator size " + width + "x" + height + " is less than minimum " + control.minSize)
            } else {
                control.renderStatus = "UI_RENDER_OK"
            }
        }
    }

    // Trigger render check on property changes only (not in Component.onCompleted)
    onWidthChanged: renderCheckTimer.restart()
    onHeightChanged: renderCheckTimer.restart()
    onVisibleChanged: renderCheckTimer.restart()
}
