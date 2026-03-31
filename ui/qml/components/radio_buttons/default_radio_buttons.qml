import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

Item {
    id: control

    // ==================== Enum Definitions ====================
    enum SizeVariant {
        XS = 0,
        SM = 1,
        MD = 2,
        LG = 3,
        XL = 4
    }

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

    // ==================== Public Properties ====================
    property string sizeVariant: "md"      // xs, sm, md, lg, xl
    property string colorVariant: ""       // empty (default), neutral, primary, secondary, accent, info, success, warning, error

    // Radio button states
    property bool checked: false
    property bool enabled: true
    property string text: ""

    // For grouping - radio buttons with the same groupId are mutually exclusive
    property string groupId: ""            // Group identifier for mutual exclusion
    property var __siblingRadios: []       // Internal: cached sibling radios in same group

    // Signals
    signal toggled(bool checked)
    signal clicked

    // ==================== Mutual Exclusion Logic ====================
    // When checked becomes true, uncheck others with the same groupId
    onCheckedChanged: {
        if (checked && groupId !== "") {
            // Uncheck other radios in the same group
            uncheckSiblings()
        }
    }

    // Uncheck other radios in the same group
    function uncheckSiblings() {
        if (groupId === "" || !parent) return

        // Find all sibling RadioButtons with the same groupId
        var siblings = []
        for (var i = 0; i < parent.children.length; i++) {
            var child = parent.children[i]
            // Check if it's a RadioButton (has groupId property) and same group
            if (child !== control && child.groupId !== undefined && child.groupId === groupId) {
                siblings.push(child)
            }
        }

        // Uncheck all siblings
        for (var j = 0; j < siblings.length; j++) {
            if (siblings[j].checked) {
                siblings[j].checked = false
            }
        }
    }

    // Render verification properties
    property string renderStatus: "UI_RENDER_OK"
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minSize: 16

    // ==================== Implicit Size ====================
    implicitWidth: Math.max(text ? internal.size + (radioLabel.implicitWidth > 0 ? radioLabel.implicitWidth + radioRow.spacing : 0) : internal.size, minSize)
    implicitHeight: Math.max(internal.size, minSize)

    // ==================== Internal Properties ====================
    QtObject {
        id: internal

        // Base size for medium variant
        readonly property real sizeBase: 20

        // Size multiplier lookup table
        readonly property var _sizeMultiplierMap: ({ "xs": 0.6, "sm": 0.8, "md": 1.0, "lg": 1.2, "xl": 1.4 })
        readonly property real sizeMultiplier: _sizeMultiplierMap[control.sizeVariant] || 1.0
        readonly property real size: sizeBase * sizeMultiplier

        // Border thickness proportional to size
        readonly property real borderWidth: Math.max(1.5, size / 12)

        // Inner dot size (when checked) - proportional to outer circle
        readonly property real innerDotSize: size * 0.4

        // Font size
        readonly property var _fontSizeMap: ({ "xs": 11, "sm": 12, "md": 14, "lg": 16, "xl": 18 })
        readonly property real fontSize: _fontSizeMap[control.sizeVariant] || 14

        // Color mapping for different variants
        readonly property var _colorMap: ({
            "": "#4b5563",
            "neutral": "#6b7280",
            "primary": "#3b82f6",
            "secondary": "#8b5cf6",
            "accent": "#10b981",
            "info": "#06b6d4",
            "success": "#22c55e",
            "warning": "#f59e0b",
            "error": "#ef4444"
        })

        readonly property color borderColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.5)
            }
            if (control.checked) {
                return _colorMap[control.colorVariant] || _colorMap[""]
            }
            return Qt.rgba(0.4, 0.4, 0.4, 0.6)
        }

        readonly property color innerDotColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.5)
            }
            return _colorMap[control.colorVariant] || _colorMap[""]
        }

        readonly property color backgroundColor: {
            if (!control.enabled) {
                return Qt.rgba(0.9, 0.9, 0.9, 0.3)
            }
            if (control.checked) {
                return Qt.rgba(innerDotColor.r, innerDotColor.g, innerDotColor.b, 0.1)
            }
            return "transparent"
        }

        readonly property color textColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.7)
            }
            return "#1f2937"
        }
    }

    // ==================== Click Handler ====================
    function handleClick() {
        if (!control.checked) {
            control.checked = true
            control.toggled(true)
            control.clicked()
        }
    }

    // ==================== Layout ====================
    RowLayout {
        id: radioRow
        width: parent.width
        height: parent.height
        spacing: 8

        // Radio circle container
        Item {
            id: radioContainer
            Layout.preferredWidth: internal.size
            Layout.preferredHeight: internal.size

            // Outer circle (the radio button border)
            Rectangle {
                id: outerCircle

                anchors.fill: parent
                radius: width / 2  // Perfect circle

                border.width: internal.borderWidth
                border.color: internal.borderColor
                color: internal.backgroundColor

                // Smooth color transitions
                Behavior on border.color {
                    ColorAnimation { duration: 150 }
                }
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }

            // Inner dot (shown when checked)
            Rectangle {
                id: innerDot

                anchors.centerIn: parent
                width: internal.innerDotSize
                height: internal.innerDotSize
                radius: width / 2  // Perfect circle

                color: internal.innerDotColor
                visible: control.checked

                // Scale animation for inner dot
                scale: visible ? 1.0 : 0.0
                Behavior on scale {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutBack
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }

            // Hover effect
            Rectangle {
                id: hoverEffect

                anchors.fill: parent
                radius: width / 2
                color: Qt.rgba(internal.borderColor.r, internal.borderColor.g, internal.borderColor.b, 0.1)
                visible: mouseArea.containsMouse && control.enabled
                opacity: visible ? 1.0 : 0.0

                Behavior on opacity {
                    NumberAnimation { duration: 100 }
                }
            }
        }

        // Text label
        Label {
            id: radioLabel
            text: control.text
            visible: control.text !== ""
            font.pixelSize: internal.fontSize
            color: internal.textColor
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true

            // Clicking label also toggles the radio
            MouseArea {
                anchors.fill: parent
                enabled: control.enabled && control.text !== ""
                onClicked: handleClick()
            }
        }
    }

    // ==================== Mouse Interaction ====================
    MouseArea {
        id: mouseArea

        x: 0
        y: 0
        width: internal.size
        height: internal.size
        hoverEnabled: true
        enabled: control.enabled

        onClicked: handleClick()

        // Press animation
        onPressedChanged: {
            if (pressed && control.enabled) {
                pressAnimation.start()
            }
        }
    }

    // Press animation
    SequentialAnimation {
        id: pressAnimation

        PropertyAnimation {
            target: outerCircle
            property: "scale"
            to: 0.95
            duration: 50
        }

        PropertyAnimation {
            target: outerCircle
            property: "scale"
            to: 1.0
            duration: 100
        }
    }

    // ==================== Render Verification ====================
    Timer {
        id: renderVerificationTimer
        interval: 50
        running: true
        repeat: false
        onTriggered: {
            if (!control.renderValid) {
                control.renderStatus = "UI_RENDER_FAIL"
                console.warn(`[UI_RENDER_FAIL] DefaultRadioButton is not renderable: width=${width}, height=${height}, visible=${visible}`)
            } else if (width < control.minSize || height < control.minSize) {
                control.renderStatus = "UI_RENDER_WARN"
                console.warn(`[UI_RENDER_WARN] DefaultRadioButton size ${width}x${height} is less than minimum ${control.minSize}`)
            }
        }
    }
}
