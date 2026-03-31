import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

/**
 * Basic Table component - DaisyUI-style table with full features
 * Complete standalone implementation with inline theme system
 */
Item {
    id: root

    // [Fix]: 添加implicit尺寸，确保在Layout中正确显示
    implicitWidth: 400
    // [Fix]: 确保最小高度不为0
    implicitHeight: Math.max(300, headerRow.height + 100)

    // ==================== Public Interface Properties ====================
    property var model: []
    property var columns: []
    property var dataProvider: null

    // Theme properties (inline default theme)
    property string themeMode: "light"
    property string sizeVariant: "md"

    // Visual behavior properties
    property bool zebraStriped: false
    property bool hoverEnabled: true
    property bool sortEnabled: true
    property bool showHeader: true
    property bool showHorizontalScroll: true
    property bool showVerticalScroll: true
    property int rowHeight: 0 // 0 means use theme default

    // Selection state
    property int currentRow: -1

    // Sort state
    property int sortColumn: -1
    property bool sortAscending: true

    // Render verification
    property string renderStatus: "pending"
    property bool renderValid: false

    // ==================== Theme System ====================
    QtObject {
        id: theme

        property string themeMode: root.themeMode
        property string sizeVariant: root.sizeVariant

        property color base100: themeMode === "light" ? "#ffffff" : "#1a1a1a"
        property color base200: themeMode === "light" ? "#f2f2f2" : "#2a2a2a"
        property color base300: themeMode === "light" ? "#e5e7eb" : "#3a3a3a"

        property color contentPrimary: themeMode === "light" ? "#1f2937" : "#f9fafb"
        property color contentSecondary: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.6) : Qt.rgba(249/255, 250/255, 251/255, 0.6)
        property color contentTertiary: themeMode === "light" ? "#6b7280" : "#9ca3af"

        property color dividerStrong: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.2) : Qt.rgba(249/255, 250/255, 251/255, 0.2)
        property color dividerSoft: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.06) : Qt.rgba(249/255, 250/255, 251/255, 0.06)
        property color borderWeak: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.05) : Qt.rgba(249/255, 250/255, 251/255, 0.05)

        property color hoverColor: themeMode === "light" ? "#f3f4f6" : "#2a2a2a"
        property color focusColor: "#3b82f6"
        property color activeColor: "#2563eb"

        property color zebraColor: themeMode === "light" ? "#f9fafb" : "#1f1f1f"

        property int rowHeight: root.rowHeight > 0 ? root.rowHeight : _themeRowHeight

        readonly property int _themeRowHeight: {
            switch(sizeVariant) {
                case "xs": return 32
                case "sm": return 40
                case "md": return 50
                case "lg": return 60
                case "xl": return 72
                default: return 50
            }
        }

        property int cellPaddingHorizontal: {
            switch(sizeVariant) {
                case "xs": return 8
                case "sm": return 10
                case "md": return 12
                case "lg": return 14
                case "xl": return 16
                default: return 12
            }
        }

        property int fontSizeBody: {
            switch(sizeVariant) {
                case "xs": return 11
                case "sm": return 12
                case "md": return 14
                case "lg": return 16
                case "xl": return 18
                default: return 14
            }
        }

        property int fontSizeHeader: {
            switch(sizeVariant) {
                case "xs": return 11
                case "sm": return 12
                case "md": return 12
                case "lg": return 13
                case "xl": return 14
                default: return 12
            }
        }

        property int borderRadius: 8
        property int columnSpacing: 10
        property int fontWeightHeader: Font.DemiBold
        property int fontWeightBody: Font.Normal
        property int hoverTransitionDuration: 120
    }

    // Content width calculation
    property real contentWidth: {
        if (!columns || columns.length === 0) return 0
        var total = 0
        for (var i = 0; i < columns.length; i++) {
            var col = columns[i]
            total += col.width || 100
        }
        return total + (theme.columnSpacing * (columns.length - 1))
    }

    property bool needsHorizontalScroll: contentWidth > tableFlickable.width

    // ==================== Render Verification ====================
    Timer {
        id: renderCheckTimer
        interval: 100
        repeat: false
        onTriggered: performRenderValidation()
    }

    onWidthChanged: { if (width > 0) renderCheckTimer.restart() }
    onHeightChanged: { if (height > 0) renderCheckTimer.restart() }
    onVisibleChanged: { if (visible) renderCheckTimer.restart() }

    function performRenderValidation() {
        if (!visible) {
            renderStatus = "UI_RENDER_FAIL"
            renderValid = false
            console.log("UI_RENDER_FAIL: Table not visible")
        } else if (width <= 0 || height <= 0) {
            renderStatus = "UI_RENDER_FAIL"
            renderValid = false
            console.log("UI_RENDER_FAIL: Table zero dimensions")
        } else if (width < 100 || height < 50) {
            renderStatus = "UI_RENDER_WARN"
            renderValid = true
            console.log("UI_RENDER_WARN: Table below recommended size")
        } else {
            renderStatus = "UI_RENDER_OK"
            renderValid = true
            console.log("UI_RENDER_OK: Table rendered successfully")
        }
    }

    // ==================== Main Layout ====================
    Flickable {
        id: tableFlickable
        anchors.fill: parent
        // [Fix]: 添加最小内容宽度保护，避免零尺寸
        contentWidth: Math.max(root.contentWidth > 0 ? root.contentWidth : 100, width > 0 ? width : 100)
        contentHeight: Math.max(tableContainer.height, 1)    // [Fix]: 确保contentHeight至少为1
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.horizontal: ScrollBar {
            policy: needsHorizontalScroll && showHorizontalScroll ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
            visible: needsHorizontalScroll && showHorizontalScroll
        }

        ScrollBar.vertical: ScrollBar {
            policy: showVerticalScroll ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
            visible: showVerticalScroll
        }

        Item {
            id: tableContainer
            width: Math.max(root.contentWidth, tableFlickable.width)
            height: tableContent.height

            Rectangle {
                anchors.fill: parent
                radius: theme.borderRadius
                color: theme.base100
                border.color: theme.borderWeak
                border.width: 1
                layer.enabled: true
                layer.smooth: true
            }

            ColumnLayout {
                id: tableContent
                width: parent.width
                spacing: 0

                // ==================== Header ====================
                Rectangle {
                    id: tableHeader
                    Layout.fillWidth: true
                    // [Fix]: 使用Layout.preferredHeight替代height
                    Layout.preferredHeight: showHeader ? theme.rowHeight : 0
                    visible: showHeader
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        color: theme.base100
                        opacity: 0.7
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: theme.dividerSoft
                    }

                    Row {
                        id: headerRow
                        anchors.fill: parent
                        spacing: theme.columnSpacing

                        Repeater {
                            model: root.columns && root.columns.length ? root.columns.length : 0

                            Rectangle {
                                id: headerCell
                                required property int index
                                width: {
                                    if (root.columns && index < root.columns.length) {
                                        var col = root.columns[index]
                                        return col.width || 100
                                    }
                                    return 100
                                }
                                height: parent.height
                                color: "transparent"

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: root.sortEnabled
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    hoverEnabled: true

                                    onClicked: {
                                        root.headerClicked(index)
                                        if (root.sortEnabled) {
                                            var newAscending = root.sortColumn === index ? !root.sortAscending : true
                                            root.sortColumn = index
                                            root.sortAscending = newAscending
                                            root.sortRequested(index, newAscending)
                                            if (root.dataProvider) {
                                                root.dataProvider.sortData(index, newAscending)
                                            }
                                        }
                                    }
                                }

                                Text {
                                    id: headerText
                                    anchors.fill: parent
                                    anchors.leftMargin: theme.cellPaddingHorizontal
                                    anchors.rightMargin: theme.cellPaddingHorizontal
                                    verticalAlignment: Text.AlignVCenter
                                    text: {
                                        if (root.columns && index < root.columns.length) {
                                            var col = root.columns[index]
                                            return col.title || ("Column " + (index + 1))
                                        }
                                        return ""
                                    }
                                    color: theme.contentSecondary
                                    font.pixelSize: theme.fontSizeHeader
                                    font.weight: theme.fontWeightHeader
                                    elide: Text.ElideRight

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.rightMargin: 4
                                        visible: root.sortEnabled && root.sortColumn === index
                                        text: root.sortAscending ? "↑" : "↓"
                                        color: theme.focusColor
                                        font.pixelSize: theme.fontSizeHeader * 0.8
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    width: 1
                                    height: parent.height * 0.6
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: theme.dividerSoft
                                    visible: root.columns && index < root.columns.length - 1
                                }
                            }
                        }
                    }
                }

                // ==================== Body ====================
                ListView {
                    id: bodyListView
                    Layout.fillWidth: true
                    // [Fix]: 使用固定最小高度，避免循环依赖
                    Layout.preferredHeight: Math.max(count * theme.rowHeight, 200)
                    Layout.fillHeight: true
                    // [Fix]: 直接使用root.model，因为传入的是QAbstractListModel
                    model: root.model
                    reuseItems: true
                    cacheBuffer: 200

                    ScrollBar.vertical: ScrollBar {
                        policy: showVerticalScroll ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                        visible: showVerticalScroll
                    }

                    delegate: Rectangle {
                        id: tableRow
                        // [Fix]: Qt6严格模式需要显式声明index
                        required property int index
                        // [Fix]: 使用var类型接收model
                        property var rowData: model.UserRole
                        property int rowIndex: index
                        width: bodyListView.width
                        height: theme.rowHeight
                        color: "transparent"


                        Rectangle {
                            id: rowBackground
                            anchors.fill: parent
                            color: {
                                if (root.currentRow === tableRow.rowIndex) {
                                    return Qt.rgba(theme.focusColor.r, theme.focusColor.g, theme.focusColor.b, 0.1)
                                }
                                if (root.zebraStriped && tableRow.rowIndex % 2 === 1) {
                                    return theme.zebraColor
                                }
                                return "transparent"
                            }

                            states: [
                                State {
                                    name: "hovered"
                                    when: rowMouseArea.containsMouse && root.hoverEnabled
                                    PropertyChanges {
                                        target: rowBackground
                                        color: {
                                            if (root.currentRow === tableRow.rowIndex) {
                                                return Qt.rgba(theme.focusColor.r, theme.focusColor.g, theme.focusColor.b, 0.2)
                                            }
                                            if (root.zebraStriped && tableRow.rowIndex % 2 === 1) {
                                                return Qt.darker(theme.zebraColor, 1.1)
                                            }
                                            return theme.hoverColor
                                        }
                                    }
                                }
                            ]

                            transitions: Transition {
                                from: ""; to: "hovered"; reversible: true
                                ColorAnimation {
                                    duration: theme.hoverTransitionDuration
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            id: rowMouseArea
                            anchors.fill: parent
                            hoverEnabled: root.hoverEnabled
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.currentRow = tableRow.rowIndex
                                root.rowClicked(tableRow.rowIndex)
                            }
                            onDoubleClicked: root.rowDoubleClicked(tableRow.rowIndex)
                            onEntered: root.rowEntered(tableRow.rowIndex)
                            onExited: root.rowExited(tableRow.rowIndex)
                        }

                        Row {
                            id: rowContent
                            anchors.fill: parent
                            spacing: theme.columnSpacing

                            Repeater {
                                model: root.columns && root.columns.length ? root.columns.length : 0

                                Item {
                                    id: cellContainer
                                    required property int index
                                    width: {
                                        if (root.columns && index < root.columns.length) {
                                            var col = root.columns[index]
                                            return col.width || 100
                                        }
                                        return 100
                                    }
                                    height: parent.height

                                    Text {
                                        id: cellText
                                        anchors.fill: parent
                                        anchors.leftMargin: theme.cellPaddingHorizontal
                                        anchors.rightMargin: theme.cellPaddingHorizontal
                                        verticalAlignment: Text.AlignVCenter
                                        // [Fix]: 使用tableRow.rowData获取整行数据，然后访问特定列
                                        text: {
                                            // tableRow.rowData通过model.UserRole获取整行数据（Python dict）
                                            var rowData = tableRow.rowData
                                            if (rowData && typeof rowData === 'object') {
                                                var col = root.columns && index < root.columns.length ? root.columns[index] : null
                                                if (col && col.key) {
                                                    return rowData[col.key] || ""
                                                }
                                            }
                                            return ""
                                        }
                                        color: theme.contentPrimary
                                        font.pixelSize: theme.fontSizeBody
                                        font.weight: theme.fontWeightBody
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                        renderType: Text.NativeRendering
                                    }

                                    Rectangle {
                                        anchors.right: parent.right
                                        width: 1
                                        height: parent.height * 0.6
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: theme.dividerSoft
                                        visible: root.columns && index < root.columns.length - 1
                                    }
                                }
                            }
                        }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: theme.dividerSoft
                        }

                        Rectangle {
                            anchors.left: parent.left
                            width: 3
                            height: parent.height
                            color: theme.focusColor
                            visible: root.currentRow === tableRow.rowIndex
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: bodyListView.count === 0
                        text: "No data available"
                        color: theme.contentTertiary
                        font.pixelSize: theme.fontSizeBody
                    }
                }
            }
        }
    }

    // ==================== Signals ====================
    signal sortRequested(int column, bool ascending)
    signal rowClicked(int rowIndex)
    signal rowDoubleClicked(int rowIndex)
    signal rowEntered(int rowIndex)
    signal rowExited(int rowIndex)
    signal headerClicked(int column)
    signal cellClicked(int rowIndex, int columnIndex)

    // ==================== Accessibility ====================
    Accessible.role: Accessible.Table
    Accessible.name: "Data table"
    Accessible.description: "DaisyUI design style table component with sorting and selection support"
    activeFocusOnTab: true

    // Keyboard navigation
    Keys.onUpPressed: {
        if (root.currentRow > 0) {
            root.currentRow--
            root.rowClicked(root.currentRow)
        }
    }

    Keys.onDownPressed: {
        var maxRow = root.dataProvider ? root.dataProvider.modelData.length : root.model.length
        if (root.currentRow < maxRow - 1) {
            root.currentRow++
            root.rowClicked(root.currentRow)
        }
    }

    Keys.onReturnPressed: {
        if (root.currentRow >= 0) {
            root.rowDoubleClicked(root.currentRow)
        }
    }

    Keys.onSpacePressed: {
        if (root.currentRow >= 0) {
            root.rowClicked(root.currentRow)
        }
    }

    // ==================== Component Initialization ====================
    Component.onCompleted: {
        renderCheckTimer.start()
    }
}
