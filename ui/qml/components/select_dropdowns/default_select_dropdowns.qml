import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0
import QtQuick.Shapes 6.0

pragma ComponentBehavior: Bound

// Default Select Dropdown component - supports all variants
Item {
    id: control

    // ==================== Variant Properties ====================
    property string sizeVariant: "md" // xs, sm, md, lg, xl
    property string colorVariant: "" // empty for default, or: neutral, primary, secondary, accent, info, success, warning, error
    property string styleVariant: "default" // default, ghost, primary

    // ==================== Basic Properties ====================
    property string placeholderText: "Select an option..."
    property int selectedIndex: -1
    property var model: ListModel {}
    property bool enabled: true
    property string fieldsetLegend: ""
    property string fieldsetHelper: ""
    property bool open: false

    // Signals
    signal selected(int index)
    signal opened()
    signal closed()

    function toggle() {
        if (!enabled) return
        open = !open
        if (open) opened()
        else closed()
    }

    // ==================== Render Validation ====================
    property bool _finalValidationDone: false
    property real _lastWidth: 0
    property real _lastHeight: 0
    property string renderStatus: "UI_RENDER_PENDING"

    Timer {
        id: renderCheckTimer
        interval: 100
        repeat: false
        onTriggered: performFinalRenderValidation()
    }

    onWidthChanged: {
        if (width > 0) {
            _lastWidth = width
            if (!_finalValidationDone) {
                renderCheckTimer.restart()
            }
        }
    }

    onHeightChanged: {
        if (height > 0) {
            _lastHeight = height
            if (!_finalValidationDone) {
                renderCheckTimer.restart()
            }
        }
    }

    Timer {
        id: layoutStabilizeTimer
        interval: 50
        running: false
        repeat: false
        onTriggered: {
            internal._layoutStabilized = true
        }
    }

    implicitWidth: internal.widthBase * internal.sizeMultiplier
    implicitHeight: internal.fieldsetTotalHeight

    // ==================== Internal Computed Properties ====================
    QtObject {
        id: internal

        readonly property real widthBase: 200
        readonly property real heightBase: 40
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
        readonly property real currentWidth: widthBase * sizeMultiplier
        readonly property real currentHeight: heightBase * sizeMultiplier

        readonly property real fieldsetTotalHeight: {
            if (!control.fieldsetLegend && !control.fieldsetHelper) {
                return currentHeight
            }
            var total = currentHeight
            var labelLineHeight = 1.5
            var spacing = 4
            if (control.fieldsetLegend) {
                var legendHeight = fontSize * 0.9 * labelLineHeight
                total += legendHeight + 4 + spacing
            }
            if (control.fieldsetHelper) {
                var helperHeight = fontSize * 0.85 * labelLineHeight
                total += helperHeight + 2 + spacing
            }
            return total
        }

        readonly property real borderWidth: Math.max(1, currentHeight / 40)
        readonly property real radius: currentHeight / 8

        readonly property real fontSize: {
            switch (control.sizeVariant) {
                case "xs": return 11
                case "sm": return 12
                case "md": return 14
                case "lg": return 16
                case "xl": return 18
                default: return 14
            }
        }

        readonly property real paddingHorizontal: currentHeight * 0.375
        readonly property real paddingVertical: currentHeight * 0.25
        readonly property real indicatorSize: currentHeight * 0.4

        // Color mapping
        readonly property color colorNeutral: "#6b7280"
        readonly property color colorPrimary: "#3b82f6"
        readonly property color colorSecondary: "#8b5cf6"
        readonly property color colorAccent: "#10b981"
        readonly property color colorInfo: "#06b6d4"
        readonly property color colorSuccess: "#22c55e"
        readonly property color colorWarning: "#f59e0b"
        readonly property color colorError: "#ef4444"
        readonly property color colorDefault: "#4b5563"

        readonly property color borderColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.5)
            }
            if (control.styleVariant === "primary") {
                switch (control.colorVariant) {
                    case "neutral": return colorNeutral
                    case "primary": return colorPrimary
                    case "secondary": return colorSecondary
                    case "accent": return colorAccent
                    case "info": return colorInfo
                    case "success": return colorSuccess
                    case "warning": return colorWarning
                    case "error": return colorError
                    default: return colorPrimary
                }
            }
            switch (control.colorVariant) {
                case "neutral": return colorNeutral
                case "primary": return colorPrimary
                case "secondary": return colorSecondary
                case "accent": return colorAccent
                case "info": return colorInfo
                case "success": return colorSuccess
                case "warning": return colorWarning
                case "error": return colorError
                default: return colorDefault
            }
        }

        readonly property color backgroundColor: {
            if (!control.enabled) {
                return Qt.rgba(0.95, 0.95, 0.95, 0.5)
            }
            if (control.styleVariant === "ghost") {
                return "transparent"
            }
            if (control.styleVariant === "primary") {
                var baseColor = borderColor
                return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, 0.1)
            }
            return Qt.rgba(0.95, 0.95, 0.95, 1.0)
        }

        readonly property color textColor: {
            if (!control.enabled) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.7)
            }
            if (control.styleVariant === "primary") {
                return borderColor
            }
            if (control.selectedIndex === -1) {
                return Qt.rgba(0.5, 0.5, 0.5, 0.7)
            }
            return "black"
        }

        readonly property color indicatorColor: borderColor

        readonly property color hoverBackgroundColor: {
            if (control.styleVariant === "ghost") {
                return Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.1)
            }
            return Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.15)
        }

        readonly property color focusBorderColor: Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.8)

        property bool _layoutStabilized: false

        function calculateDropdownY() {
            if (!selectComponent || !control) {
                return selectComponent ? selectComponent.height + 2 : 0
            }
            if (!_layoutStabilized) {
                var legendOffset = (legendLabel && legendLabel.visible) ?
                    (internal.fontSize * 0.9 + 8) : 0
                return legendOffset + selectComponent.height + 2
            }
            try {
                var topPoint = selectComponent.mapToItem(control, 0, 0)
                return topPoint.y + selectComponent.height + 2
            } catch (error) {
                var legendOffset = (legendLabel && legendLabel.visible) ?
                    (internal.fontSize * 0.9 + 8) : 0
                return legendOffset + selectComponent.height + 2
            }
        }

        function calculateDropdownWidth() {
            if (!control) return 0
            var calculatedWidth = control.width
            if (fieldsetLegend || fieldsetHelper) {
                calculatedWidth = control.width
            } else {
                calculatedWidth = selectComponent ? selectComponent.width : control.width
            }
            return Math.max(calculatedWidth, internal.currentWidth)
        }
    }

    // ==================== Main Layout ====================
    ColumnLayout {
        id: fieldsetContainer
        width: parent.width
        height: parent.height
        spacing: 4

        Label {
            id: legendLabel
            text: control.fieldsetLegend
            visible: control.fieldsetLegend !== ""
            font.pixelSize: internal.fontSize * 0.9
            color: control.enabled ? "black" : Qt.rgba(0.5, 0.5, 0.5, 0.7)
            Layout.fillWidth: true
            Layout.bottomMargin: visible ? 4 : 0
        }

        Item {
            id: selectComponent
            Layout.fillWidth: true
            Layout.preferredHeight: internal.currentHeight

            Item {
                id: visualContainer
                anchors.fill: parent

                Rectangle {
                    id: borderRect
                    anchors.fill: parent
                    border.width: internal.borderWidth
                    border.color: internal.borderColor
                    radius: internal.radius
                    color: internal.backgroundColor

                    Behavior on border.color {
                        ColorAnimation { duration: 150 }
                    }
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                }

                Rectangle {
                    id: hoverEffect
                    anchors.fill: parent
                    radius: borderRect.radius
                    color: internal.hoverBackgroundColor
                    visible: mouseArea.containsMouse && control.enabled
                    opacity: visible ? 1.0 : 0.0

                    Behavior on opacity {
                        NumberAnimation { duration: 100 }
                    }
                }

                Rectangle {
                    id: focusIndicator
                    anchors.fill: parent
                    radius: borderRect.radius
                    color: "transparent"
                    border.width: internal.borderWidth * 2
                    border.color: internal.focusBorderColor
                    visible: selectComponent.activeFocus && control.enabled
                    opacity: visible ? 0.5 : 0.0

                    Behavior on opacity {
                        NumberAnimation { duration: 150 }
                    }
                }
            }

            Item {
                id: contentArea
                anchors.left: parent.left
                anchors.right: indicatorContainer.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: internal.paddingVertical
                anchors.bottomMargin: internal.paddingVertical
                anchors.leftMargin: internal.paddingHorizontal
                anchors.rightMargin: internal.paddingHorizontal

                Label {
                    id: contentLabel
                    anchors.fill: parent
                    text: {
                        if (control.selectedIndex >= 0 && control.selectedIndex < control.model.count) {
                            var item = control.model.get(control.selectedIndex)
                            return item.text
                        }
                        return control.placeholderText
                    }
                    font.pixelSize: internal.fontSize
                    color: internal.textColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1    // [Fix]: 限制单行显示
                    opacity: control.selectedIndex === -1 ? 0.7 : 1.0
                }
            }

            Item {
                id: indicatorContainer
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: internal.paddingVertical
                anchors.bottomMargin: internal.paddingVertical
                anchors.rightMargin: internal.paddingHorizontal
                width: internal.indicatorSize * 1.5

                Shape {
                    id: indicatorArrow
                    anchors.centerIn: parent
                    width: internal.indicatorSize
                    height: internal.indicatorSize
                    antialiasing: true

                    ShapePath {
                        fillColor: internal.indicatorColor
                        strokeColor: "transparent"
                        startX: internal.indicatorSize * 0.1
                        startY: internal.indicatorSize * 0.3

                        PathLine {
                            x: internal.indicatorSize * 0.5
                            y: internal.indicatorSize * 0.7
                        }
                        PathLine {
                            x: internal.indicatorSize * 0.9
                            y: internal.indicatorSize * 0.3
                        }
                        PathLine {
                            x: internal.indicatorSize * 0.1
                            y: internal.indicatorSize * 0.3
                        }
                    }

                    rotation: control.open ? 180 : 0
                    Behavior on rotation {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }
                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: control.enabled

                onClicked: {
                    if (control.enabled) {
                        control.toggle()
                    }
                }

                onPressedChanged: {
                    if (pressed && control.enabled) {
                        pressAnimation.start()
                    }
                }
            }

            SequentialAnimation {
                id: pressAnimation
                PropertyAnimation {
                    target: visualContainer
                    property: "scale"
                    to: 0.98
                    duration: 50
                }
                PropertyAnimation {
                    target: visualContainer
                    property: "scale"
                    to: 1.0
                    duration: 100
                }
            }
        }

        Label {
            id: helperLabel
            text: control.fieldsetHelper
            visible: control.fieldsetHelper !== ""
            font.pixelSize: internal.fontSize * 0.85
            color: control.enabled ? Qt.rgba(0.5, 0.5, 0.5, 0.8) : Qt.rgba(0.5, 0.5, 0.5, 0.5)
            Layout.fillWidth: true
            Layout.topMargin: visible ? 2 : 0
        }
    }

    // ==================== Dropdown Popup ====================
    Popup {
        id: dropdownPopup
        parent: control
        width: internal.calculateDropdownWidth()
        height: Math.min(dropdownList.contentHeight, 300)
        y: internal.calculateDropdownY()
        x: 0
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        visible: control.open

        onClosed: {
            control.open = false
            control.closed()
        }

        background: Rectangle {
            id: dropdownBackground
            border.width: internal.borderWidth
            border.color: internal.borderColor
            radius: internal.radius
            color: "white"
            layer.enabled: false
        }

        contentItem: ListView {
            id: dropdownList
            anchors.fill: parent
            anchors.margins: internal.borderWidth
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: control.model
            spacing: 1

            delegate: Item {
                id: optionDelegate
                required property int index
                required property var model
                width: ListView.view.width
                height: internal.currentHeight * 0.8

                Rectangle {
                    id: optionBackground
                    anchors.fill: parent
                    anchors.margins: 1
                    color: {
                        if (index === control.selectedIndex) {
                            return Qt.rgba(internal.borderColor.r, internal.borderColor.g, internal.borderColor.b, 0.15)
                        }
                        if (optionMouseArea.containsMouse) {
                            return Qt.rgba(internal.borderColor.r, internal.borderColor.g, internal.borderColor.b, 0.08)
                        }
                        return "transparent"
                    }
                    radius: internal.radius * 0.5
                }

                Label {
                    id: optionLabel
                    anchors.fill: parent
                    anchors.leftMargin: internal.paddingHorizontal
                    anchors.rightMargin: internal.paddingHorizontal
                    text: model.text !== undefined ? model.text : (model.display !== undefined ? model.display : "")
                    font.pixelSize: internal.fontSize
                    color: control.enabled ? "black" : Qt.rgba(0.5, 0.5, 0.5, 0.7)
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: optionSeparator
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Qt.rgba(0, 0, 0, 0.1)
                    visible: index < control.model.count - 1
                }

                MouseArea {
                    id: optionMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: control.enabled

                    onClicked: {
                        if (control.enabled) {
                            control.selectedIndex = index
                            control.selected(index)
                            control.open = false
                            control.closed()
                        }
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {
                id: dropdownScrollBar
                policy: ScrollBar.AsNeeded
                width: 6

                background: Rectangle {
                    implicitWidth: 6
                    color: Qt.rgba(0, 0, 0, 0.1)
                    radius: 3
                }

                contentItem: Rectangle {
                    implicitWidth: 6
                    radius: 3
                    color: internal.borderColor
                }
            }
        }
    }

    // ==================== Keyboard Navigation ====================
    Keys.onPressed: function(event) {
        if (!control.enabled) return

        if (event.key === Qt.Key_Space || event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
            control.toggle()
            event.accepted = true
        } else if (event.key === Qt.Key_Down && !control.open) {
            control.open = true
            control.opened()
            event.accepted = true
        } else if (event.key === Qt.Key_Escape && control.open) {
            control.open = false
            control.closed()
            event.accepted = true
        }
    }

    // ==================== Render Validation Function ====================
    function performFinalRenderValidation() {
        if (_finalValidationDone) return

        var widthValid = width > 0
        var heightValid = height > 0
        var visibleValid = visible
        var minWidth = 50
        var minHeight = 20
        var sizeValid = width >= minWidth && height >= minHeight

        if (!widthValid || !heightValid || !visibleValid) {
            renderStatus = "UI_RENDER_FAIL"
            console.log("UI_RENDER_FAIL: Select rendering failed")
        } else if (!sizeValid) {
            renderStatus = "UI_RENDER_WARN"
            console.log("UI_RENDER_WARN: Select below minimum size requirements")
        } else {
            renderStatus = "UI_RENDER_OK"
            console.log("UI_RENDER_OK: Select component successfully rendered")
        }

        _finalValidationDone = true
    }

    activeFocusOnTab: control.enabled
}
