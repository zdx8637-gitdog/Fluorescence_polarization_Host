import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

/**
 * Basic Table component - Refactored to official TableView structure
 * Header: Item | Body: ListView (with built-in scrolling)
 */
Item {
    id: root

    implicitWidth: 400
    implicitHeight: 300

    // ==================== Public Interface Properties ====================
    property var model: []
    property var columns: []
    property var dataProvider: null

    property var headers: []
    property var rows: []

    property string themeMode: "light"
    property string sizeVariant: "md"

    property bool zebraStriped: false
    property bool hoverEnabled: true
    property bool sortEnabled: true
    property bool showHeader: true
    property bool showVerticalScroll: true
    property int rowHeight: 0

    property int currentRow: -1
    property int sortColumn: -1
    property bool sortAscending: true

    property string renderStatus: "pending"
    property bool renderValid: false

    onHeadersChanged: _updateColumnsFromHeaders()
    onRowsChanged: _updateModelFromRows()

    function _updateColumnsFromHeaders() {
        if (headers && headers.length > 0) {
            var cols = []
            var colWidth = Math.max(80, (width - 20) / headers.length)
            for (var i = 0; i < headers.length; i++) {
                cols.push({title: headers[i], key: "col" + i, width: colWidth})
            }
            columns = cols
        }
    }

    function _updateModelFromRows() {
        if (rows && rows.length > 0) {
            var data = []
            for (var i = 0; i < rows.length; i++) {
                var row = rows[i]
                var obj = {}
                if (columns && columns.length > 0) {
                    for (var j = 0; j < columns.length; j++) {
                        obj[columns[j].key] = row[j] !== undefined ? row[j] : ""
                    }
                } else {
                    for (var k = 0; k < row.length; k++) {
                        obj["col" + k] = row[k] !== undefined ? row[k] : ""
                    }
                }
                data.push({UserRole: obj})
            }
            model = data
        } else {
            model = []
        }
    }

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

        property color dividerSoft: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.06) : Qt.rgba(249/255, 250/255, 251/255, 0.06)
        property color borderWeak: themeMode === "light" ? Qt.rgba(31/255, 41/255, 55/255, 0.05) : Qt.rgba(249/255, 250/255, 251/255, 0.05)

        property color hoverColor: themeMode === "light" ? "#f3f4f6" : "#2a2a2a"
        property color focusColor: "#3b82f6"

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

    // ==================== Main Layout (Official TableView Structure) ====================
    // [重构]: Header作为普通Item，Body使用ListView（自带滚动）

    // 背景
    Rectangle {
        anchors.fill: parent
        radius: theme.borderRadius
        color: theme.base100
        border.color: theme.borderWeak
        border.width: 1
        layer.enabled: true
        layer.smooth: true
    }

    // ==================== Header ====================
    Rectangle {
        id: tableHeader
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: showHeader ? theme.rowHeight : 0
        visible: showHeader
        color: "transparent"
        z: 1  // 确保header在ListView之上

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

    // ==================== Body (ListView with built-in scrolling) ====================
    ListView {
        id: bodyListView
        anchors.top: showHeader ? tableHeader.bottom : parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        model: root.model
        reuseItems: true
        cacheBuffer: 200
        clip: true

        ScrollBar.vertical: ScrollBar {
            policy: showVerticalScroll ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
            visible: showVerticalScroll
        }

        delegate: Rectangle {
            id: tableRow
            required property int index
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
                            text: {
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
}
