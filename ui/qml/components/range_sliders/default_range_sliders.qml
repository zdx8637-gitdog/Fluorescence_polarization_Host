import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Shapes 6.0

pragma ComponentBehavior: Bound

Slider {
    id: control

    enum ColorVariant {
        Default, Neutral, Primary, Secondary, Accent, Info, Success, Warning, Error
    }

    enum SizeVariant {
        XS, SM, MD, LG, XL
    }

    property string colorVariant: ""
    property string sizeVariant: "md"
    property color thumbColor: internal.thumbColorBinding
    property color trackColor: internal.trackColorBinding
    property color fillColor: internal.fillColorBinding
    property bool showSteps: false
    property int stepCount: 4

    property string renderStatus: "UI_RENDER_OK"
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minWidth: 200
    readonly property real minHeight: internal.thumbSize + 10

    QtObject {
        id: internal

        readonly property color colorBase100: "#f3f4f6"
        readonly property color colorBase300: "#d1d5db"
        readonly property color colorBaseContent: "#1f2937"

        readonly property color colorNeutral: "#6b7280"
        readonly property color colorPrimary: "#3b82f6"
        readonly property color colorSecondary: "#8b5cf6"
        readonly property color colorAccent: "#10b981"
        readonly property color colorInfo: "#06b6d4"
        readonly property color colorSuccess: "#22c55e"
        readonly property color colorWarning: "#f59e0b"
        readonly property color colorError: "#ef4444"

        readonly property color colorNeutralContent: "#ffffff"
        readonly property color colorPrimaryContent: "#ffffff"
        readonly property color colorSecondaryContent: "#ffffff"
        readonly property color colorAccentContent: "#ffffff"
        readonly property color colorInfoContent: "#ffffff"
        readonly property color colorSuccessContent: "#ffffff"
        readonly property color colorWarningContent: "#ffffff"
        readonly property color colorErrorContent: "#ffffff"

        readonly property color baseColor: {
            switch (control.colorVariant) {
                case "": return colorBaseContent
                case "neutral": return colorNeutral
                case "primary": return colorPrimary
                case "secondary": return colorSecondary
                case "accent": return colorAccent
                case "info": return colorInfo
                case "success": return colorSuccess
                case "warning": return colorWarning
                case "error": return colorError
                default: return colorBaseContent
            }
        }

        readonly property color thumbColorBinding: {
            switch (control.colorVariant) {
                case "": return colorBase100
                case "neutral": return colorNeutralContent
                case "primary": return colorPrimaryContent
                case "secondary": return colorSecondaryContent
                case "accent": return colorAccentContent
                case "info": return colorInfoContent
                case "success": return colorSuccessContent
                case "warning": return colorWarningContent
                case "error": return colorErrorContent
                default: return colorBase100
            }
        }

        readonly property color trackColorBinding: {
            return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, 0.1)
        }

        readonly property color fillColorBinding: {
            return baseColor
        }

        readonly property real sizeSelector: 4
        readonly property real thumbSize: {
            switch (control.sizeVariant) {
                case "xs": return sizeSelector * 4
                case "sm": return sizeSelector * 5
                case "md": return sizeSelector * 6
                case "lg": return sizeSelector * 7
                case "xl": return sizeSelector * 8
                default: return sizeSelector * 6
            }
        }

        readonly property real trackHeight: thumbSize * 0.5
        readonly property real trackRadius: 4
        readonly property real thumbRadius: thumbSize / 2
    }

    // [Fix]: 添加最小尺寸保护
    implicitWidth: Math.max(200, minWidth)
    implicitHeight: Math.max(internal.thumbSize + 10, minHeight)

    background: Rectangle {
        id: track
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: internal.trackHeight
        radius: internal.trackRadius
        color: control.trackColor

        // [Fix]: 添加位置计算保护，确保width不会为负或无效
        Rectangle {
            width: Math.max(0, control.visualPosition * parent.width)
            height: parent.height
            radius: internal.trackRadius
            color: control.fillColor
        }

        Repeater {
            model: control.showSteps ? control.stepCount + 1 : 0
            Rectangle {
                required property int index
                x: (index * (track.width - 1)) / control.stepCount
                y: -internal.trackHeight
                width: 1
                height: internal.trackHeight * 2
                color: control.fillColor
                opacity: 0.3
            }
        }
    }

    // [Fix]: 添加位置计算保护，防止无效坐标
    handle: Rectangle {
        id: thumb
        x: {
            var availWidth = control.availableWidth - width
            if (availWidth <= 0) return control.leftPadding
            return control.leftPadding + control.visualPosition * availWidth
        }
        y: {
            var calculatedY = control.topPadding + (control.availableHeight - height) / 2
            return Math.max(control.topPadding, calculatedY)
        }
        width: internal.thumbSize
        height: internal.thumbSize
        radius: internal.thumbRadius
        color: control.thumbColor
        border.width: 2
        border.color: control.fillColor
    }

    Timer {
        id: renderCheckTimer
        interval: 100
        repeat: false
        onTriggered: updateRenderStatus()
    }

    onWidthChanged: { if (width > 0) updateRenderStatus() }
    onHeightChanged: { if (height > 0) updateRenderStatus() }
    onVisibleChanged: { if (visible) updateRenderStatus() }

    function updateRenderStatus() {
        var widthValid = width > 0;
        var heightValid = height > 0;
        var visibleValid = visible;

        if (!widthValid || !heightValid || !visibleValid) {
            renderStatus = "UI_RENDER_FAIL";
            console.log("UI_RENDER_FAIL: DefaultRangeSlider rendering failed - width:", width, "height:", height, "visible:", visible);
        } else if (width < minWidth || height < minHeight) {
            renderStatus = "UI_RENDER_WARN";
            console.log("UI_RENDER_WARN: DefaultRangeSlider rendering warning - size may be too small", "width:", width, "height:", height, "minWidth:", minWidth, "minHeight:", minHeight);
        } else {
            renderStatus = "UI_RENDER_OK";
            console.log("UI_RENDER_OK: DefaultRangeSlider rendering successful - width:", width, "height:", height);
        }
    }
}
