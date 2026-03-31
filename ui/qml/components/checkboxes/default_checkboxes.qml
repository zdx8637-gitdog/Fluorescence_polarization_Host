import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0
import QtQuick.Shapes 6.0

pragma ComponentBehavior: Bound
Item {
    id: control
    
    // [Fix]: 添加枚举定义增强类型安全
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
    
    // ==================== Default Checkbox Properties ====================
    // Default variant: colorVariant="" (empty), sizeVariant="md"
    property string sizeVariant: "md" // medium size (default)
    property string colorVariant: "" // empty for default color
    
    // Checkbox states
    property bool checked: false
    property bool indeterminate: false
    property bool enabled: true
    property string text: ""
    
    // Signals
    signal toggled(bool checked)
    signal clicked
    
    // Render verification properties
    property string renderStatus: "UI_RENDER_OK" // UI_RENDER_OK, UI_RENDER_WARN, UI_RENDER_FAIL
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minSize: 16 // minimum reasonable size for checkbox
    
    // Design rule: Square container with consistent width and height
    // When text is provided, width expands to accommodate label
    // [Fix]: 添加最小尺寸保护，避免依赖RowLayout的implicitWidth导致循环依赖
    implicitWidth: Math.max(text ? internal.size + (checkboxLabel.implicitWidth > 0 ? checkboxLabel.implicitWidth + checkboxRow.spacing : 0) : internal.size, minSize)
    implicitHeight: Math.max(internal.size, minSize)
    
    // Internal computed properties with lookup tables and cache optimization
    QtObject {
        id: internal
        
        // Size calculations based on sizeVariant
        readonly property real sizeBase: 20 // Base size for medium variant
        // [Fix]: 使用查找表替代switch语句，提升性能
        readonly property var _sizeMultiplierMap: ({ "xs": 0.6, "sm": 0.8, "md": 1.0, "lg": 1.2, "xl": 1.4 })
        readonly property real sizeMultiplier: _sizeMultiplierMap[control.sizeVariant] || 1.0
        readonly property real size: sizeBase * sizeMultiplier
        
        // Border thickness proportional to size
        readonly property real borderWidth: Math.max(1, size / 20)
        
        // Corner radius proportional to size
        readonly property real radius: size / 8
        
        // Font size proportional to size
        // [Fix]: 使用查找表替代switch语句，提升性能
        readonly property var _fontSizeMap: ({ "xs": 11, "sm": 12, "md": 14, "lg": 16, "xl": 18 })
        readonly property real fontSize: _fontSizeMap[control.sizeVariant] || 14
        
        // Color mapping for different variants
        // [Fix]: 使用查找表替代switch语句和单独颜色属性，提升性能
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
        readonly property var _colorCache: ({})
        readonly property color borderColor: {
            const key = control.colorVariant + "_" + control.enabled
            if (_colorCache[key]) return _colorCache[key]
            
            let color
            if (!control.enabled) {
                color = Qt.rgba(0.5, 0.5, 0.5, 0.5)
            } else {
                color = _colorMap[control.colorVariant] || _colorMap[""]
            }
            
            _colorCache[key] = color
            return color
        }
        
        readonly property color checkmarkColor: borderColor
        
        // Design rule: Container background remains transparent or lightly tinted
        readonly property color backgroundColor: {
            if (!control.enabled) {
                return Qt.rgba(0.9, 0.9, 0.9, 0.3)
            }
            if (control.checked || control.indeterminate) {
                return Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.1)
            }
            return "transparent"
        }
        
        readonly property color textColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.7)
            }
            return "black"
        }
    }
    
    // Unified click handler for Default variant
    function handleClick() {
        if (!control.indeterminate) {
            control.checked = !control.checked
        }
        control.toggled(control.checked)
        control.clicked()
    }
    
    // Design rule: Checkbox and label are arranged horizontally
    // QML requirement: Use Layout for structural arrangement, not anchors
    RowLayout {
        id: checkboxRow
        width: parent.width
        height: parent.height
        spacing: 8
        
        // Checkbox visual representation
        Item {
            id: checkboxContainer
            Layout.preferredWidth: internal.size
            Layout.preferredHeight: internal.size
            
            // Design rule: Square container with subtle rounded corners
            Rectangle {
                id: container
                
                anchors.fill: parent
                
                // Design rule: Border - thin, clearly visible outline surrounding the square
                border.width: internal.borderWidth
                border.color: internal.borderColor
                
                // Design rule: Shape - square container with subtle rounded corners
                radius: internal.radius
                
                // Design rule: Internal space - empty area inside the border
                color: internal.backgroundColor
                
                // Design rule: Smooth transitions for all state changes
                Behavior on border.color {
                    ColorAnimation { duration: 150 }
                }
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }
            
            // Design rule: Selection indicator - checkmark symbol when selected
            // Using Canvas for checkmark rendering
            Canvas {
                id: checkmark
                
                anchors.fill: parent
                visible: control.checked && !control.indeterminate
                
                // Design rule: Checkmark appears or disappears with smooth animation
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation { duration: 150 }
                }
                
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    
                    if (!visible) return
                    
                    ctx.strokeStyle = internal.checkmarkColor
                    ctx.lineWidth = internal.borderWidth * 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    
                    ctx.beginPath()
                    ctx.moveTo(internal.size * 0.3, internal.size * 0.5)
                    ctx.lineTo(internal.size * 0.45, internal.size * 0.7)
                    ctx.lineTo(internal.size * 0.7, internal.size * 0.3)
                    ctx.stroke()
                }
                
                // Repaint when relevant properties change
                Connections {
                    target: internal
                    function onCheckmarkColorChanged() { checkmark.requestPaint() }
                    function onBorderWidthChanged() { checkmark.requestPaint() }
                    function onSizeChanged() { checkmark.requestPaint() }
                }
                Connections {
                    target: control
                    function onCheckedChanged() { checkmark.requestPaint() }
                    function onIndeterminateChanged() { checkmark.requestPaint() }
                }
            }
            
            // Design rule: Indeterminate state - horizontal line for mixed or partial selections
            Rectangle {
                id: indeterminateIndicator
                
                anchors.centerIn: parent
                width: internal.size * 0.5
                height: internal.borderWidth * 1.5
                radius: height / 2
                color: internal.checkmarkColor
                visible: control.indeterminate && !control.checked
                
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation { duration: 150 }
                }
            }
            
            // Design rule: Hover state - slight visual enhancement
            Rectangle {
                id: hoverEffect
                
                anchors.fill: parent
                radius: container.radius
                color: Qt.rgba(internal.borderColor.r, internal.borderColor.g, internal.borderColor.b, 0.1)
                visible: mouseArea.containsMouse && control.enabled
                opacity: visible ? 1.0 : 0.0
                
                Behavior on opacity {
                    NumberAnimation { duration: 100 }
                }
            }
        }
        
        // Design rule: Text labels appear to the right of checkboxes
        // Labels are vertically aligned with the checkbox center
        Label {
            id: checkboxLabel
            text: control.text
            visible: control.text !== ""
            font.pixelSize: internal.fontSize
            color: internal.textColor
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true
            
            // Design rule: Clicking the label activates the associated checkbox
            MouseArea {
                anchors.fill: parent
                enabled: control.enabled && control.text !== ""
                onClicked: handleClick()
            }
        }
    }
    
    // Design rule: Clicking or tapping toggles between selected and unselected states
    MouseArea {
        id: mouseArea
        
        // Cover only the checkbox container, not the label
        x: 0
        y: 0
        width: internal.size
        height: internal.size
        hoverEnabled: true
        enabled: control.enabled
        
        onClicked: handleClick()
        
        // Design rule: Active state - momentary visual feedback during selection
        onPressedChanged: {
            if (pressed && control.enabled) {
                pressAnimation.start()
            }
        }
    }
    
    // Design rule: Active state visual feedback
    SequentialAnimation {
        id: pressAnimation
        
        PropertyAnimation {
            target: container
            property: "scale"
            to: 0.95
            duration: 50
        }
        
        PropertyAnimation {
            target: container
            property: "scale"
            to: 1.0
            duration: 100
        }
    }

    // [Fix]: 使用防抖Timer替代Component.onCompleted进行渲染验证，符合项目规范
    Timer {
        id: renderVerificationTimer
        interval: 50
        running: true
        repeat: false
        onTriggered: {
            if (!control.renderValid) {
                control.renderStatus = "UI_RENDER_FAIL"
                console.warn(`[UI_RENDER_FAIL] DefaultCheckbox is not renderable: width=${width}, height=${height}, visible=${visible}`)
            } else if (width < control.minSize || height < control.minSize) {
                control.renderStatus = "UI_RENDER_WARN"
                console.warn(`[UI_RENDER_WARN] DefaultCheckbox size ${width}x${height} is less than minimum ${control.minSize}`)
            }
        }
    }
}