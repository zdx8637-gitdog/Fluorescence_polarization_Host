import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

Button {
    id: control

    // ==================== Qt6 枚举定义 ====================
    enum ColorVariant {
        Default = 0,
        Neutral = 1,
        Primary = 2,
        Secondary = 3,
        Accent = 4,
        Info = 5,
        Success = 6,
        Warning = 7,
        Error = 8
    }

    enum SizeVariant {
        XS = 0,
        SM = 1,
        MD = 2,
        LG = 3,
        XL = 4
    }

    enum StyleVariant {
        Default = 0,
        Outline = 1,
        Dash = 2,
        Soft = 3,
        Ghost = 4,
        Link = 5
    }

    // ==================== Default Button Properties ====================
    property string colorVariant: "" // empty for default button
    property string sizeVariant: "md" // medium size (default)
    property string styleVariant: "default" // default style

    // Shape properties
    property bool square: false
    property bool circle: false
    property bool wide: false
    property bool block: false

    // Basic button properties
    property bool active: false
    property bool disabled: false

    // Render verification properties
    property string renderStatus: "UI_RENDER_OK"
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minWidth: 40
    readonly property real minHeight: 24

    // Press effect using scale and opacity
    property real _pressedScale: control.pressed ? 0.98 : 1.0
    property real _pressedOpacity: control.pressed ? 0.95 : 1.0
    scale: _pressedScale
    opacity: control.disabled ? 0.6 : _pressedOpacity

    Behavior on _pressedScale {
        NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
    }
    Behavior on _pressedOpacity {
        NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
    }

    // Internal computed properties
    QtObject {
        id: internal

        readonly property color colorBase200: "#e5e7eb"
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

        readonly property var _colorMap: ({
            "": colorBase200,
            "neutral": colorNeutral,
            "primary": colorPrimary,
            "secondary": colorSecondary,
            "accent": colorAccent,
            "info": colorInfo,
            "success": colorSuccess,
            "warning": colorWarning,
            "error": colorError
        })

        readonly property var _contentColorMap: ({
            "": colorBaseContent,
            "neutral": colorNeutralContent,
            "primary": colorPrimaryContent,
            "secondary": colorSecondaryContent,
            "accent": colorAccentContent,
            "info": colorInfoContent,
            "success": colorSuccessContent,
            "warning": colorWarningContent,
            "error": colorErrorContent
        })

        readonly property color baseColor: _colorMap[control.colorVariant] || colorBase200
        readonly property color contentColor: _contentColorMap[control.colorVariant] || colorBaseContent

        readonly property real sizeBase: 10
        readonly property real sizeMultiplier: {
            switch (control.sizeVariant) {
                case "xs": return 0.6
                case "sm": return 0.8
                case "md": return 1.0
                case "lg": return 1.2
                case "xl": return 1.4
                default: return 1.0
            }
        }

        readonly property real fontSize: {
            switch (control.sizeVariant) {
                case "xs": return 11
                case "sm": return 12
                case "md": return 14
                case "lg": return 18
                case "xl": return 22
                default: return 14
            }
        }

        readonly property real horizontalPadding: {
            switch (control.sizeVariant) {
                case "xs": return 8
                case "sm": return 12
                case "md": return 16
                case "lg": return 20
                case "xl": return 24
                default: return 16
            }
        }

        readonly property real verticalPadding: horizontalPadding * 0.5

        readonly property color backgroundColor: {
            if (control.disabled) {
                return Qt.rgba(0, 0, 0, 0.1)
            }
            if (control.active) {
                return Qt.darker(internal.baseColor, 1.07)
            }
            if ((control.styleVariant === "outline" || control.styleVariant === "dash") && control.hovered && !control.pressed) {
                return internal.baseColor
            }
            switch (control.styleVariant) {
                case "outline":
                case "dash":
                case "ghost":
                case "link":
                    return "transparent"
                case "soft":
                    return Qt.lighter(internal.baseColor, 1.5)
                default:
                    return internal.baseColor
            }
        }

        readonly property color borderColor: {
            if (control.disabled) return "transparent"
            if (control.active) return Qt.darker(internal.baseColor, 1.07)
            switch (control.styleVariant) {
                case "outline":
                case "dash":
                    if (control.colorVariant === "") {
                        return colorBaseContent
                    }
                    return internal.baseColor
                case "ghost":
                case "link":
                    return "transparent"
                case "soft":
                    return Qt.lighter(internal.baseColor, 1.3)
                default:
                    return Qt.darker(internal.baseColor, 1.05)
            }
        }

        readonly property color textColor: {
            if (control.disabled) return Qt.rgba(0, 0, 0, 0.2)
            switch (control.styleVariant) {
                case "outline":
                case "dash":
                    if (control.colorVariant === "") {
                        if (control.hovered && !control.pressed) {
                            return internal.contentColor
                        }
                        return colorBaseContent
                    }
                    if (control.hovered && !control.pressed) {
                        return internal.contentColor
                    }
                    return internal.baseColor
                case "soft":
                    return internal.baseColor
                case "ghost":
                case "link":
                    return internal.baseColor
                default:
                    return internal.contentColor
            }
        }

        readonly property color pressedBackgroundColor: {
            if (control.disabled) return Qt.rgba(0, 0, 0, 0.1)
            if (control.styleVariant === "outline" || control.styleVariant === "dash") {
                return internal.baseColor
            } else if (control.styleVariant === "ghost" || control.styleVariant === "link") {
                return Qt.rgba(internal.baseColor.r, internal.baseColor.g, internal.baseColor.b, 0.1)
            } else if (control.styleVariant === "soft") {
                return Qt.lighter(internal.baseColor, 1.3)
            } else {
                return Qt.darker(internal.baseColor, 1.05)
            }
        }

        readonly property color pressedBorderColor: {
            if (control.disabled) return "transparent"
            if (control.styleVariant === "outline" || control.styleVariant === "dash") {
                return internal.baseColor
            } else if (control.styleVariant === "ghost" || control.styleVariant === "link") {
                return "transparent"
            } else if (control.styleVariant === "soft") {
                return Qt.lighter(internal.baseColor, 1.3)
            } else {
                return Qt.darker(internal.baseColor, 1.07)
            }
        }

        readonly property real borderWidth: control.styleVariant === "dash" ? 1 : 1
        readonly property string borderStyle: control.styleVariant === "dash" ? "dashed" : "solid"
        readonly property real radius: control.circle ? width / 2 : 4
    }

    // Button appearance
    // [Fix]: 添加最小尺寸保护，防止零或负值
    implicitWidth: {
        var calculatedWidth
        if (control.block) calculatedWidth = 200
        else if (control.wide) calculatedWidth = 256
        else if (control.square || control.circle) calculatedWidth = internal.sizeBase * internal.sizeMultiplier * 10
        else calculatedWidth = (implicitBackgroundWidth || 0) + leftInset + rightInset
        return Math.max(calculatedWidth, minWidth)
    }
    implicitHeight: {
        var calculatedHeight
        if (control.square || control.circle) calculatedHeight = internal.sizeBase * internal.sizeMultiplier * 10
        else calculatedHeight = (implicitBackgroundHeight || 0) + topInset + bottomInset
        return Math.max(calculatedHeight, minHeight)
    }

    enabled: !control.disabled

    // Background
    background: Rectangle {
        id: bg
        implicitWidth: internal.sizeBase * internal.sizeMultiplier * 10
        implicitHeight: internal.sizeBase * internal.sizeMultiplier * 4
        radius: internal.radius
        color: internal.backgroundColor
        border.width: internal.borderWidth
        border.color: internal.borderColor

        states: [
            State {
                name: "hovered"
                when: control.hovered && !control.disabled && !control.pressed
                PropertyChanges {
                    target: bg
                    color: {
                        if (control.styleVariant === "ghost" || control.styleVariant === "link") {
                            return Qt.rgba(internal.baseColor.r, internal.baseColor.g, internal.baseColor.b, 0.1)
                        } else if (control.styleVariant === "soft") {
                            return Qt.lighter(internal.baseColor, 1.3)
                        } else if (control.styleVariant !== "outline" && control.styleVariant !== "dash") {
                            return Qt.darker(internal.backgroundColor, 1.07)
                        }
                        return internal.backgroundColor
                    }
                }
            },
            State {
                name: "pressed"
                when: control.pressed && !control.disabled
                PropertyChanges {
                    target: bg
                    color: internal.pressedBackgroundColor
                    border.color: internal.pressedBorderColor
                }
            }
        ]

        transitions: Transition {
            ColorAnimation { duration: 200 }
        }
    }

    // Content
    contentItem: Text {
        id: buttonText
        text: control.text
        font.pixelSize: internal.fontSize
        font.weight: Font.Medium
        font.underline: control.styleVariant === "link"
        color: internal.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Padding
    topPadding: internal.verticalPadding
    bottomPadding: internal.verticalPadding
    leftPadding: internal.horizontalPadding
    rightPadding: internal.horizontalPadding

    spacing: 6

    // Render verification logic with debounce Timer
    Timer {
        id: renderCheckTimer
        interval: 50
        repeat: false
        onTriggered: {
            if (!control.renderValid) {
                control.renderStatus = "UI_RENDER_FAIL"
                console.warn("[UI_RENDER_FAIL] DefaultButton is not renderable: width=" + width + ", height=" + height + ", visible=" + visible)
            } else if (width < control.minWidth) {
                control.renderStatus = "UI_RENDER_WARN"
                console.warn("[UI_RENDER_WARN] DefaultButton width " + width + " is less than minimum " + control.minWidth)
            } else if (height < control.minHeight) {
                control.renderStatus = "UI_RENDER_WARN"
                console.warn("[UI_RENDER_WARN] DefaultButton height " + height + " is less than minimum " + control.minHeight)
            }
        }
    }

    // Trigger render check on property changes only
    onWidthChanged: renderCheckTimer.restart()
    onHeightChanged: renderCheckTimer.restart()
    onVisibleChanged: renderCheckTimer.restart()
}
