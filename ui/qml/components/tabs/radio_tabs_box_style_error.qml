import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

// ============================================
// Radio Tabs - Complete Implementation
// Supports all style variants: default, border, lift, box
// Supports all size variants: xs, sm, md, lg, xl
// Supports all color variants: default, neutral, primary, secondary, accent, info, success, warning, error
// ============================================

Control {
    id: tabsContainer

    // ===== Public API =====
    property var model: ["Tab 1", "Tab 2", "Tab 3"]
    property int currentIndex: 0
    property string styleVariant: "box" // default, border, lift, box
    property string sizeVariant: "md" // xs, sm, md, lg, xl
    property string colorVariant: "" // empty, neutral, primary, secondary, accent, info, success, warning, error
    property bool showContent: false
    property string radioGroupName: "tabs_group"

    // Single tab mode properties (for backward compatibility with main.qml)
    property string text: ""
    property bool checked: false
    signal clicked()

    // Internal properties
    property int tabCount: 0
    property int contentCount: 0

    // Render verification
    property string renderStatus: "UI_RENDER_OK"
    readonly property bool renderValid: width > 0 && height > 0 && visible
    readonly property real minWidth: 200
    readonly property real minHeight: Math.max(internal.tabHeight + (showContent ? 100 : 0), 40)
    // [Fix]: 添加最小尺寸保护
    implicitWidth: Math.max(minWidth, text !== "" ? internal.tabHeight * 3 : minWidth, 200)
    implicitHeight: Math.max(minHeight, 40)    // [Fix]: 确保至少40像素高

    // ===== Internal Calculations =====
    QtObject {
        id: internal

        // Base colors
        readonly property color colorBase200: "#e5e7eb"
        readonly property color colorBase100: "#f3f4f6"
        readonly property color colorBase300: "#d1d5db"
        readonly property color colorBaseContent: "#1f2937"

        // Box style specific colors
        readonly property color colorBoxBackground: "#e5e7eb"
        readonly property color colorBoxBorder: "#d1d5db"
        readonly property color colorTabInactive: "transparent"
        readonly property color colorTabActive: "#ffffff"

        // Color variants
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

        // Base color calculation
        readonly property color baseColor: {
            switch (tabsContainer.colorVariant) {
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

        readonly property color contentColor: {
            switch (tabsContainer.colorVariant) {
                case "": return colorBaseContent
                case "neutral": return colorNeutralContent
                case "primary": return colorPrimaryContent
                case "secondary": return colorSecondaryContent
                case "accent": return colorAccentContent
                case "info": return colorInfoContent
                case "success": return colorSuccessContent
                case "warning": return colorWarningContent
                case "error": return colorErrorContent
                default: return colorBaseContent
            }
        }

        // Size calculations
        readonly property real sizeField: 4
        readonly property real tabHeight: {
            switch (tabsContainer.sizeVariant) {
                case "xs": return sizeField * 6   // 24px
                case "sm": return sizeField * 8   // 32px
                case "md": return sizeField * 10  // 40px
                case "lg": return sizeField * 12  // 48px
                case "xl": return sizeField * 14  // 56px
                default: return sizeField * 10
            }
        }

        readonly property real fontSize: {
            switch (tabsContainer.sizeVariant) {
                case "xs": return 12
                case "sm": return 14
                case "md": return 14
                case "lg": return 18
                case "xl": return 18
                default: return 14
            }
        }

        readonly property real horizontalPadding: {
            switch (tabsContainer.sizeVariant) {
                case "xs": return 6
                case "sm": return 8
                case "md": return 12
                case "lg": return 16
                case "xl": return 20
                default: return 12
            }
        }

        readonly property real iconSize: {
            switch (tabsContainer.sizeVariant) {
                case "xs": return 12
                case "sm": return 14
                case "md": return 16
                case "lg": return 20
                case "xl": return 24
                default: return 16
            }
        }

        // Container styling for box variant
        readonly property real containerPadding: 4
        readonly property real containerRadius: {
            var radiusField = 4
            var tabsBoxRadius = 12
            var min1 = Math.min(tabHeight / 2, radiusField)
            var min2 = Math.min(4, tabsBoxRadius)
            return min1 + min2
        }
    }

    // ===== Model Processor =====
    QtObject {
        id: modelProcessor

        function processModel(rawModel) {
            if (!rawModel || !rawModel.length) return []
            var processed = []
            for (var i = 0; i < rawModel.length; i++) {
                var item = rawModel[i]
                if (typeof item === 'string') {
                    processed.push({
                        index: i,
                        type: 'tab',
                        text: item,
                        ariaLabel: item
                    })
                } else {
                    processed.push({
                        index: i,
                        type: item.type || 'tab',
                        text: item.text || "",
                        ariaLabel: item.ariaLabel || item.text || "",
                        icon: item.icon || ""
                    })
                }
            }
            return processed
        }

        function getContentTabIndex(contentIndex, rawModel) {
            for (var i = contentIndex - 1; i >= 0; i--) {
                var item = rawModel[i]
                var type = typeof item === 'string' ? 'tab' : (item.type || 'tab')
                if (type !== 'content') {
                    return i
                }
            }
            return -1
        }
    }

    readonly property var _processedModel: modelProcessor.processModel(model)

    // ===== Render Verification =====
    Timer {
        id: renderCheckTimer
        interval: 100
        running: false
        repeat: false
        onTriggered: updateRenderStatus()
    }

    onWidthChanged: { renderCheckTimer.restart() }
    onHeightChanged: { renderCheckTimer.restart() }
    onVisibleChanged: { renderCheckTimer.restart() }

    function updateCounts() {
        tabCount = 0
        contentCount = 0
        for (var i = 0; i < model.length; i++) {
            var item = model[i]
            if (typeof item === 'object' && item.type === 'content') {
                contentCount++
            } else {
                tabCount++
            }
        }
    }

    function updateRenderStatus() {
        if (!visible) {
            renderStatus = "UI_RENDER_FAIL"
            console.log("UI_RENDER_FAIL: RadioTabs not visible")
        } else if (width <= 0 || height <= 0) {
            renderStatus = "UI_RENDER_FAIL"
            console.log("UI_RENDER_FAIL: RadioTabs zero dimensions")
        } else if (width < minWidth || height < minHeight) {
            renderStatus = "UI_RENDER_WARN"
            console.log("UI_RENDER_WARN: RadioTabs below minimum size")
        } else {
            renderStatus = "UI_RENDER_OK"
            console.log("UI_RENDER_OK: RadioTabs rendered successfully")
        }
    }

    function handleTabClick(index) {
        tabsContainer.currentIndex = index
    }

    // ===== Radio Tab Component =====
    Component {
        id: radioTabComponent
        RadioButton {
            id: control
            property int tabIndex
            property var tabData

            text: tabData.text
            // [Fix]: checked绑定与ButtonGroup冲突，改为单向绑定
            // 当currentIndex变化时更新checked，但ButtonGroup也会更新checked
            checked: tabIndex === tabsContainer.currentIndex
            ButtonGroup.group: radioButtonGroup

            hoverEnabled: true

            // Visual appearance
            indicator: null

            // [Fix]: 使用z-order和阴影增强立体感
            background: Item {
                implicitWidth: control.contentItem ? control.contentItem.implicitWidth + internal.horizontalPadding * 2 : 40
                implicitHeight: internal.tabHeight

                // Enhanced shadow layer for checked box style tabs - adds 3D lift effect
                Rectangle {
                    id: shadowLayer
                    anchors.fill: parent
                    anchors.margins: control.checked ? -3 : 0
                    radius: parent.radius + (control.checked ? 3 : 0)
                    color: "transparent"
                    visible: tabsContainer.styleVariant === "box" && control.checked
                    z: -1
                    opacity: 0.6

                    // Outer glow shadow
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: parent.radius - 1
                        color: Qt.rgba(0, 0, 0, 0.15)
                    }
                }

                Rectangle {
                    id: mainBackground
                    anchors.fill: parent
                    radius: internal.radius
                    color: internal.backgroundColor
                    border.width: internal.borderWidth
                    border.color: internal.borderColor

                    // Enhanced inner shadow simulation for box style
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop {
                            position: 0.0
                            color: (tabsContainer.styleVariant === "box" && control.checked) ? Qt.rgba(1, 1, 1, 0.4) : "transparent"
                        }
                        GradientStop { position: 0.05; color: "transparent" }
                        GradientStop { position: 0.95; color: internal.backgroundColor }
                        GradientStop {
                            position: 1.0
                            color: (tabsContainer.styleVariant === "box" && control.checked) ? Qt.rgba(0, 0, 0, 0.08) : "transparent"
                        }
                    }
                }

                // Bottom highlight for checked state
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: control.checked ? 2 : 0
                    color: internal.baseColor
                    visible: tabsContainer.styleVariant === "box" && control.checked
                }

                // Hover effect
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: control.hovered ? Qt.rgba(0, 0, 0, 0.05) : "transparent"
                    visible: !control.checked && control.hovered
                }

                // Border style bottom border
                Rectangle {
                    visible: tabsContainer.styleVariant === "border" && !control.checked
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 2
                    color: internal.borderBottomColor
                }
                Rectangle {
                    visible: tabsContainer.styleVariant === "border" && control.checked
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 3
                    color: internal.baseColor
                }
            }

            contentItem: RowLayout {
                spacing: tabData.icon ? 6 : 0

                Image {
                    source: tabData.icon || ""
                    visible: tabData.icon !== undefined && tabData.icon !== ""
                    sourceSize.width: internal.iconSize
                    sourceSize.height: internal.iconSize
                    fillMode: Image.PreserveAspectFit
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: control.text
                    color: internal.textColor
                    font.pixelSize: internal.fontSize
                    font.weight: control.checked ? Font.Medium : Font.Normal
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            leftPadding: internal.horizontalPadding
            rightPadding: internal.horizontalPadding
            topPadding: 0
            bottomPadding: 0

            onCheckedChanged: {
                if (checked) tabsContainer.handleTabClick(tabIndex)
            }

            QtObject {
                id: internal

                readonly property color colorBase100: "#f3f4f6"
                readonly property color colorBase300: "#d1d5db"
                readonly property color colorBaseContent: "#1f2937"
                readonly property color colorTabActive: "#ffffff"
                readonly property color colorTabInactive: "transparent"

                readonly property color baseColor: {
                    switch (tabsContainer.colorVariant) {
                        case "": return colorBaseContent
                        case "neutral": return "#6b7280"
                        case "primary": return "#3b82f6"
                        case "secondary": return "#8b5cf6"
                        case "accent": return "#10b981"
                        case "info": return "#06b6d4"
                        case "success": return "#22c55e"
                        case "warning": return "#f59e0b"
                        case "error": return "#ef4444"
                        default: return colorBaseContent
                    }
                }

                readonly property real sizeField: 4
                readonly property real tabHeight: {
                    switch (tabsContainer.sizeVariant) {
                        case "xs": return sizeField * 6
                        case "sm": return sizeField * 8
                        case "md": return sizeField * 10
                        case "lg": return sizeField * 12
                        case "xl": return sizeField * 14
                        default: return sizeField * 10
                    }
                }

                readonly property real fontSize: {
                    switch (tabsContainer.sizeVariant) {
                        case "xs": return 12
                        case "sm": return 14
                        case "md": return 14
                        case "lg": return 18
                        case "xl": return 18
                        default: return 14
                    }
                }

                readonly property real horizontalPadding: {
                    switch (tabsContainer.sizeVariant) {
                        case "xs": return 6
                        case "sm": return 8
                        case "md": return 12
                        case "lg": return 16
                        case "xl": return 20
                        default: return 12
                    }
                }

                readonly property color backgroundColor: {
                    if (control.checked) {
                        if (tabsContainer.styleVariant === "border") return "transparent"
                        if (tabsContainer.styleVariant === "lift") return colorBase100
                        if (tabsContainer.styleVariant === "box") return colorTabActive
                        return colorBase300
                    } else {
                        if (tabsContainer.styleVariant === "box") return colorTabInactive
                        return "transparent"
                    }
                }

                readonly property color borderColor: {
                    if (control.checked) {
                        if (tabsContainer.styleVariant === "border") return baseColor
                        if (tabsContainer.styleVariant === "lift") return colorBase300
                        if (tabsContainer.styleVariant === "box") return colorBase300
                        return colorBase300
                    } else {
                        if (tabsContainer.styleVariant === "border") return colorBase300
                        if (tabsContainer.styleVariant === "lift") return colorBase300
                        if (tabsContainer.styleVariant === "box") return "transparent"
                        return colorBase300
                    }
                }

                readonly property int borderWidth: {
                    if (tabsContainer.styleVariant === "border") return 0
                    if (tabsContainer.styleVariant === "lift") return control.checked ? 1 : 0
                    if (tabsContainer.styleVariant === "box") return control.checked ? 1 : 0
                    return 1
                }

                readonly property real radius: {
                    if (tabsContainer.styleVariant === "box") return 4
                    if (tabsContainer.styleVariant === "lift") return control.checked ? 4 : 0
                    return 0
                }

                readonly property color textColor: {
                    if (control.checked) {
                        return baseColor
                    } else {
                        var baseColorValue = colorBaseContent
                        return Qt.rgba(baseColorValue.r, baseColorValue.g, baseColorValue.b, 0.5)
                    }
                }

                readonly property color borderBottomColor: control.checked ? baseColor : colorBase300
            }

            Accessible.role: Accessible.Button
            Accessible.name: control.text
            Accessible.description: tabData.ariaLabel || "Radio tab button"
        }
    }

    // ButtonGroup for radio behavior
    ButtonGroup {
        id: radioButtonGroup
    }

    // ===== Main Layout =====
    // Single Tab Mode (when text is set directly)
    Loader {
        id: mainLoader
        anchors.fill: parent
        sourceComponent: tabsContainer.text !== "" ? singleTabComponent : containerComponent
    }

    // Shared ButtonGroup storage for single tab mode
    property var _buttonGroups: ({})

    Component {
        id: singleTabComponent
        RadioButton {
            id: singleTab
            text: tabsContainer.text
            checked: tabsContainer.checked

            onClicked: tabsContainer.clicked()
            onCheckedChanged: {
                if (checked !== tabsContainer.checked) {
                    tabsContainer.checked = checked
                }
            }

            // Apply same styling as container tabs
            hoverEnabled: true
            indicator: null

            background: Item {
                implicitWidth: singleTab.contentItem ? singleTab.contentItem.implicitWidth + 24 : 40
                implicitHeight: internal.tabHeight

                // Enhanced shadow for single tab mode
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: singleTab.checked ? -2 : 0
                    radius: 6
                    color: "transparent"
                    visible: singleTab.checked
                    z: -1

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: 5
                        color: Qt.rgba(0, 0, 0, 0.12)
                    }
                }

                Rectangle {
                    id: singleTabBg
                    anchors.fill: parent
                    radius: 4
                    color: singleTab.checked ? internal.colorTabActive : "transparent"
                    border.width: singleTab.checked ? 1 : 0
                    border.color: internal.colorBase300

                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: singleTab.checked ? Qt.rgba(1, 1, 1, 0.3) : "transparent" }
                        GradientStop { position: 0.04; color: "transparent" }
                        GradientStop { position: 0.95; color: singleTab.checked ? internal.colorTabActive : "transparent" }
                        GradientStop { position: 1.0; color: singleTab.checked ? Qt.rgba(0, 0, 0, 0.05) : "transparent" }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 4
                    color: singleTab.hovered ? Qt.rgba(0, 0, 0, 0.05) : "transparent"
                    visible: !singleTab.checked && singleTab.hovered
                }

                // Bottom highlight for checked state
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: singleTab.checked ? 2 : 0
                    color: internal.baseColor
                    visible: singleTab.checked
                }
            }

            contentItem: Text {
                text: singleTab.text
                color: singleTab.checked ? internal.baseColor : Qt.rgba(internal.colorBaseContent.r, internal.colorBaseContent.g, internal.colorBaseContent.b, 0.5)
                font.pixelSize: internal.fontSize
                font.weight: singleTab.checked ? Font.Medium : Font.Normal
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            leftPadding: 12
            rightPadding: 12
        }
    }

            onClicked: tabsContainer.clicked()
            onCheckedChanged: {
                if (checked !== tabsContainer.checked) {
                    tabsContainer.checked = checked
                }
            }

            // Apply same styling as container tabs
            hoverEnabled: true
            indicator: null

            background: Item {
                implicitWidth: singleTab.contentItem ? singleTab.contentItem.implicitWidth + 24 : 40
                implicitHeight: internal.tabHeight

                // Enhanced shadow for single tab mode
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: singleTab.checked ? -2 : 0
                    radius: 6
                    color: "transparent"
                    visible: singleTab.checked
                    z: -1

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: 5
                        color: Qt.rgba(0, 0, 0, 0.12)
                    }
                }

                Rectangle {
                    id: singleTabBg
                    anchors.fill: parent
                    radius: 4
                    color: singleTab.checked ? internal.colorTabActive : "transparent"
                    border.width: singleTab.checked ? 1 : 0
                    border.color: internal.colorBase300

                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: singleTab.checked ? Qt.rgba(1, 1, 1, 0.3) : "transparent" }
                        GradientStop { position: 0.04; color: "transparent" }
                        GradientStop { position: 0.95; color: singleTab.checked ? internal.colorTabActive : "transparent" }
                        GradientStop { position: 1.0; color: singleTab.checked ? Qt.rgba(0, 0, 0, 0.05) : "transparent" }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 4
                    color: singleTab.hovered ? Qt.rgba(0, 0, 0, 0.05) : "transparent"
                    visible: !singleTab.checked && singleTab.hovered
                }

                // Bottom highlight for checked state
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: singleTab.checked ? 2 : 0
                    color: internal.baseColor
                    visible: singleTab.checked
                }
            }

            contentItem: Text {
                text: singleTab.text
                color: singleTab.checked ? internal.baseColor : Qt.rgba(internal.colorBaseContent.r, internal.colorBaseContent.g, internal.colorBaseContent.b, 0.5)
                font.pixelSize: internal.fontSize
                font.weight: singleTab.checked ? Font.Medium : Font.Normal
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            leftPadding: 12
            rightPadding: 12
        }
    }

    Component {
        id: containerComponent
        ColumnLayout {
            width: tabsContainer.width
            height: tabsContainer.height
            spacing: 0

            // Tabs Bar Area
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: internal.tabHeight + (tabsContainer.styleVariant === "box" ? internal.containerPadding * 2 : 0)

                // Box style background
                Rectangle {
                    id: boxBackground
                    anchors.fill: parent
                    visible: tabsContainer.styleVariant === "box"
                    color: internal.colorBoxBackground
                    radius: internal.containerRadius
                    border.width: 1
                    border.color: internal.colorBoxBorder

                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.1) }
                        GradientStop { position: 0.02; color: "transparent" }
                        GradientStop { position: 0.98; color: "transparent" }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.05) }
                    }
                }

                // Scrollable Tab List
                Flickable {
                    id: tabsFlickable
                    anchors.fill: parent
                    anchors.margins: tabsContainer.styleVariant === "box" ? internal.containerPadding : 0
                    contentWidth: tabsRow.implicitWidth
                    contentHeight: tabsRow.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.horizontal: ScrollBar {
                        policy: tabsFlickable.contentWidth > tabsFlickable.width ? ScrollBar.AlwaysOn : ScrollBar.AsNeeded
                    }

                    RowLayout {
                        id: tabsRow
                        // [Fix]: 减小box style的间隔，让标签更紧凑
                        spacing: tabsContainer.styleVariant === "box" ? 2 : 4

                        Repeater {
                            model: _processedModel.filter(function(item) { return item.type !== 'content' })

                            Loader {
                                Layout.fillHeight: true
                                property int tabIndex: modelData.index
                                property var tabData: modelData

                                sourceComponent: radioTabComponent

                                onLoaded: {
                                    if (item) {
                                        item.tabIndex = tabIndex
                                        item.tabData = tabData
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Content Area
            Loader {
                id: contentLoader
                Layout.fillWidth: true
                Layout.fillHeight: true
                active: tabsContainer.showContent && tabsContainer.contentCount > 0

                sourceComponent: ColumnLayout {
                    spacing: 0

                    Repeater {
                        model: _processedModel.filter(function(item) { return item.type === 'content' })

                        Loader {
                            Layout.fillWidth: true
                            active: {
                                var rawIndex = modelData.index
                                var tabIndex = modelProcessor.getContentTabIndex(rawIndex, tabsContainer.model)
                                return tabIndex === tabsContainer.currentIndex
                            }

                            sourceComponent: Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: childrenRect.height

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.topMargin: 1
                                    radius: 4
                                    color: "#f3f4f6"
                                    border.width: 1
                                    border.color: "#d1d5db"

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.text || "Tab content"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        updateCounts()
        renderCheckTimer.start()
    }
}
