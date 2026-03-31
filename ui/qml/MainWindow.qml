import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

ApplicationWindow {
    id: mainWindow
    visible: true
    width: 1280
    height: 800
    title: "科研用上位机"
    color: "#f3f4f6"

    property string selectedPort: ""
    property int selectedBaudRate: 115200
    property string logText: ""
    property var realtimeHeaders: ["序号", "数据1", "数据2", "数据3"]
    property var realtimeRows: []

    header: Rectangle {
        id: statusPanel
        height: 56
        color: "#ffffff"
        border.color: "#e5e7eb"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 16

            Loader {
                id: connectionStatusLoader
                source: "components/status_indicators/ping_animation_status_indicators.qml"
                Layout.alignment: Qt.AlignVCenter
                onLoaded: {
                    item.sizeVariant = "md"
                    item.colorVariant = serialBridge ? serialBridge.statusColor : "warning"
                }
            }

            Label {
                id: deviceNameLabel
                text: serialBridge ? serialBridge.deviceName : "设备名称：未连接"
                Layout.alignment: Qt.AlignVCenter
                font.pixelSize: 14
                color: "#374151"
            }

            Label {
                id: runModeLabel
                text: "运行模式：待机"
                Layout.alignment: Qt.AlignVCenter
                font.pixelSize: 14
                color: "#374151"
            }

            Item {
                Layout.fillWidth: true
            }

            Label {
                id: clockLabel
                objectName: "clockLabel"
                text: "2026-02-12 00:00:00"
                Layout.alignment: Qt.AlignVCenter
                font.pixelSize: 14
                color: "#6b7280"
            }

            Loader {
                id: settingsBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.alignment: Qt.AlignVCenter
                onLoaded: {
                    item.text = "设置"
                    item.sizeVariant = "sm"
                    item.styleVariant = "ghost"
                    item.colorVariant = "neutral"
                }
            }

            Loader {
                id: helpBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.alignment: Qt.AlignVCenter
                onLoaded: {
                    item.text = "帮助"
                    item.sizeVariant = "sm"
                    item.styleVariant = "ghost"
                    item.colorVariant = "neutral"
                }
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        Rectangle {
            id: controlPanel
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#e5e7eb"
            border.width: 1

            ScrollView {
                anchors.fill: parent
                anchors.margins: 1
                clip: true

                ColumnLayout {
                    width: controlPanel.width - 2
                    spacing: 0

                    Rectangle {
                        id: connectionSection
                        Layout.fillWidth: true
                        color: "transparent"
                        implicitHeight: connectionSectionContent.implicitHeight + 32

                        ColumnLayout {
                            id: connectionSectionContent
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "连接设置"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Label {
                                    text: "串口选择"
                                    font.pixelSize: 13
                                    color: "#4b5563"
                                }

                                Item {
                                    Layout.fillWidth: true
                                }

                                Loader {
                                    id: refreshBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.preferredWidth: 80
                                    onLoaded: {
                                        item.text = "刷新"
                                        item.sizeVariant = "sm"
                                        item.styleVariant = "outline"
                                        item.colorVariant = "neutral"
                                    }
                                    Connections {
                                        target: refreshBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge) {
                                                serialBridge.scan_ports()
                                            }
                                        }
                                    }
                                }
                            }

                            Loader {
                                id: portSelectLoader
                                source: "components/select_dropdowns/default_select_dropdowns.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.fieldsetLegend = ""
                                    item.placeholderText = "选择端口..."
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    updatePortModel()
                                }
                            }

                            Loader {
                                id: baudRateSelectLoader
                                source: "components/select_dropdowns/default_select_dropdowns.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.fieldsetLegend = "波特率"
                                    item.placeholderText = "选择波特率..."
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    var baudModel = Qt.createQmlObject('import QtQuick 6.0; ListModel {}', item)
                                    baudModel.append({"text": "9600"})
                                    baudModel.append({"text": "19200"})
                                    baudModel.append({"text": "38400"})
                                    baudModel.append({"text": "57600"})
                                    baudModel.append({"text": "115200"})
                                    item.model = baudModel
                                    item.selectedIndex = 4
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: connectBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.fillWidth: true
                                    onLoaded: {
                                        item.text = "连接"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "primary"
                                    }
                                    Connections {
                                        target: connectBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge && selectedPort !== "" && baudRateSelectLoader.item.selectedIndex >= 0) {
                                                var baudText = baudRateSelectLoader.item.model.get(baudRateSelectLoader.item.selectedIndex).text
                                                selectedBaudRate = parseInt(baudText)
                                                serialBridge.connect(selectedPort, selectedBaudRate)
                                            }
                                        }
                                    }
                                }

                                Loader {
                                    id: disconnectBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.fillWidth: true
                                    onLoaded: {
                                        item.text = "断开"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "error"
                                    }
                                    Connections {
                                        target: disconnectBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge) {
                                                serialBridge.disconnect()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#e5e7eb"
                    }

                    Rectangle {
                        id: commandSection
                        Layout.fillWidth: true
                        color: "transparent"
                        implicitHeight: commandSectionContent.implicitHeight + 32

                        ColumnLayout {
                            id: commandSectionContent
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "指令控制"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Label {
                                text: "Start1: 发送后采集10次数据"
                                font.pixelSize: 12
                                color: "#6b7280"
                            }

                            Loader {
                                id: start1BtnLoader
                                source: "components/buttons/default_buttons.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "Start1"
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    item.colorVariant = "success"
                                }
                                Connections {
                                    target: start1BtnLoader.item
                                    function onClicked() {
                                        if (serialBridge) {
                                            serialBridge.send_start1()
                                        }
                                    }
                                }
                            }

                            Label {
                                text: "Start2: 持续采集直到Stop"
                                font.pixelSize: 12
                                color: "#6b7280"
                            }

                            Loader {
                                id: start2BtnLoader
                                source: "components/buttons/default_buttons.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "Start2"
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    item.colorVariant = "primary"
                                }
                                Connections {
                                    target: start2BtnLoader.item
                                    function onClicked() {
                                        if (serialBridge) {
                                            serialBridge.send_start2()
                                        }
                                    }
                                }
                            }

                            Loader {
                                id: stopBtnLoader
                                source: "components/buttons/default_buttons.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "Stop"
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    item.colorVariant = "error"
                                }
                                Connections {
                                    target: stopBtnLoader.item
                                    function onClicked() {
                                        if (serialBridge) {
                                            serialBridge.send_stop()
                                        }
                                    }
                                }
                            }

                            Loader {
                                id: clearDataBtnLoader
                                source: "components/buttons/default_buttons.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "清空数据"
                                    item.sizeVariant = "md"
                                    item.styleVariant = "outline"
                                    item.colorVariant = "neutral"
                                }
                                Connections {
                                    target: clearDataBtnLoader.item
                                    function onClicked() {
                                        if (serialBridge) {
                                            serialBridge.clear_realtime_data()
                                            realtimeRows = []
                                            updateRealtimeTable()
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#e5e7eb"
                    }

                    Rectangle {
                        id: actionSection
                        Layout.fillWidth: true
                        color: "transparent"
                        implicitHeight: actionSectionContent.implicitHeight + 32

                        ColumnLayout {
                            id: actionSectionContent
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "数据操作"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: resetBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.fillWidth: true
                                    onLoaded: {
                                        item.text = "重置"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "outline"
                                        item.colorVariant = "neutral"
                                    }
                                }

                                Loader {
                                    id: saveBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.fillWidth: true
                                    onLoaded: {
                                        item.text = "保存"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "primary"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: observationPanel
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#e5e7eb"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 1
                spacing: 0

                Loader {
                    id: tabLoader
                    source: "components/tabs/radio_tabs_box_style.qml"
                    Layout.fillWidth: true
                    onLoaded: {
                        item.model = ["实时数据", "历史数据", "图像结果", "系统日志", "偏振测量", "稳定性监测"]
                        item.currentIndex = 0
                        item.sizeVariant = "md"
                        item.styleVariant = "box"
                    }
                }

                StackLayout {
                    id: viewStack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    currentIndex: tabLoader.item ? tabLoader.item.currentIndex : 0

                    Rectangle {
                        id: realtimeView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Label {
                                    text: "实时数据"
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                    color: "#1f2937"
                                }

                                Label {
                                    id: dataCountLabel
                                    text: "(共 " + realtimeRows.length + " 条)"
                                    font.pixelSize: 12
                                    color: "#6b7280"
                                }

                                Item {
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: "#f9fafb"
                                border.color: "#e5e7eb"
                                border.width: 1

                                Label {
                                    anchors.centerIn: parent
                                    text: realtimeRows.length === 0 ? "等待数据..." : "图表区域 - 实时数据曲线"
                                    font.pixelSize: 14
                                    color: "#9ca3af"
                                    visible: realtimeRows.length === 0 || true
                                }
                            }

                            Loader {
                                id: realtimeTableLoader
                                source: "components/table/basic_table.qml"
                                Layout.fillWidth: true
                                Layout.preferredHeight: 250
                                onLoaded: {
                                    updateRealtimeTable()
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: historyView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "历史数据"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: "#f9fafb"
                                border.color: "#e5e7eb"
                                border.width: 1

                                Label {
                                    anchors.centerIn: parent
                                    text: "图表区域 - 历史数据分析"
                                    font.pixelSize: 14
                                    color: "#9ca3af"
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: imageView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "图像结果"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: "#f9fafb"
                                border.color: "#e5e7eb"
                                border.width: 1

                                Label {
                                    anchors.centerIn: parent
                                    text: "图像显示区域"
                                    font.pixelSize: 14
                                    color: "#9ca3af"
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: logView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "系统日志"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: "#f9fafb"
                                border.color: "#e5e7eb"
                                border.width: 1

                                Flickable {
                                    id: logFlickable
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    clip: true
                                    contentWidth: width
                                    contentHeight: logTextContent.implicitHeight
                                    boundsBehavior: Flickable.StopAtBounds

                                    function scrollToBottom() {
                                        contentY = Math.max(0, contentHeight - height)
                                    }

                                    TextEdit {
                                        id: logTextContent
                                        width: parent.width
                                        text: logText
                                        readOnly: true
                                        wrapMode: TextEdit.Wrap
                                        font.pixelSize: 12
                                        color: "#374151"
                                        selectByMouse: true
                                        onImplicitHeightChanged: {
                                            logFlickable.scrollToBottom()
                                        }
                                    }

                                    ScrollBar.vertical: ScrollBar {
                                        policy: ScrollBar.AsNeeded
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: polarizationView
                        color: "transparent"

                        ScrollView {
                            anchors.fill: parent
                            clip: true
                            ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                            ScrollBar.vertical.policy: ScrollBar.AsNeeded

                            ColumnLayout {
                                width: polarizationView.width - 40
                                spacing: 16

                                Label {
                                    text: "偏振测量"
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                    color: "#1f2937"
                                }

                                Label {
                                    text: "每个通道独立测量背景，结果显示原始值和扣除背景后的值"
                                    font.pixelSize: 12
                                    color: "#6b7280"
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 16

                                // IHH 组
                                Rectangle {
                                    Layout.fillWidth: true
                                    color: "#ffffff"
                                    border.color: "#3b82f6"
                                    border.width: 2
                                    radius: 8
                                    implicitHeight: ihhContent.implicitHeight + 24

                                    ColumnLayout {
                                        id: ihhContent
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 12

                                        Label {
                                            text: "IHH 通道"
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            color: "#3b82f6"
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Loader {
                                                id: bgIhhBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测背景"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "outline"
                                                    item.colorVariant = "warning"
                                                }
                                                Connections {
                                                    target: bgIhhBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.measure_background_for("IHH")
                                                            bgIhhStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }

                                            TextField {
                                                id: bgIhhResult
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "背景值"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: bgIhhStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 100
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            Loader {
                                                id: ihhBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测量IHH"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "default"
                                                    item.colorVariant = "primary"
                                                }
                                                Connections {
                                                    target: ihhBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.start_polarization_measurement("IHH")
                                                            ihhStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Label {
                                                text: "原始值:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ihhResultOriginal
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                text: "扣除背景:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ihhResultAdjusted
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: ihhStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 80
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }

                                // IHV 组
                                Rectangle {
                                    Layout.fillWidth: true
                                    color: "#ffffff"
                                    border.color: "#10b981"
                                    border.width: 2
                                    radius: 8
                                    implicitHeight: ihvContent.implicitHeight + 24

                                    ColumnLayout {
                                        id: ihvContent
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 12

                                        Label {
                                            text: "IHV 通道"
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            color: "#10b981"
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Loader {
                                                id: bgIhvBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测背景"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "outline"
                                                    item.colorVariant = "warning"
                                                }
                                                Connections {
                                                    target: bgIhvBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.measure_background_for("IHV")
                                                            bgIhvStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }

                                            TextField {
                                                id: bgIhvResult
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "背景值"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: bgIhvStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 100
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            Loader {
                                                id: ihvBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测量IHV"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "default"
                                                    item.colorVariant = "primary"
                                                }
                                                Connections {
                                                    target: ihvBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.start_polarization_measurement("IHV")
                                                            ihvStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Label {
                                                text: "原始值:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ihvResultOriginal
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                text: "扣除背景:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ihvResultAdjusted
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: ihvStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 80
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }

                                // IVH 组
                                Rectangle {
                                    Layout.fillWidth: true
                                    color: "#ffffff"
                                    border.color: "#f59e0b"
                                    border.width: 2
                                    radius: 8
                                    implicitHeight: ivhContent.implicitHeight + 24

                                    ColumnLayout {
                                        id: ivhContent
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 12

                                        Label {
                                            text: "IVH 通道"
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            color: "#f59e0b"
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Loader {
                                                id: bgIvhBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测背景"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "outline"
                                                    item.colorVariant = "warning"
                                                }
                                                Connections {
                                                    target: bgIvhBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.measure_background_for("IVH")
                                                            bgIvhStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }

                                            TextField {
                                                id: bgIvhResult
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "背景值"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: bgIvhStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 100
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            Loader {
                                                id: ivhBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测量IVH"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "default"
                                                    item.colorVariant = "primary"
                                                }
                                                Connections {
                                                    target: ivhBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.start_polarization_measurement("IVH")
                                                            ivhStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Label {
                                                text: "原始值:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ivhResultOriginal
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                text: "扣除背景:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ivhResultAdjusted
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: ivhStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 80
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }

                                // IVV 组
                                Rectangle {
                                    Layout.fillWidth: true
                                    color: "#ffffff"
                                    border.color: "#8b5cf6"
                                    border.width: 2
                                    radius: 8
                                    implicitHeight: ivvContent.implicitHeight + 24

                                    ColumnLayout {
                                        id: ivvContent
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 12

                                        Label {
                                            text: "IVV 通道"
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            color: "#8b5cf6"
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Loader {
                                                id: bgIvvBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测背景"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "outline"
                                                    item.colorVariant = "warning"
                                                }
                                                Connections {
                                                    target: bgIvvBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.measure_background_for("IVV")
                                                            bgIvvStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }

                                            TextField {
                                                id: bgIvvResult
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "背景值"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: bgIvvStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 100
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            Loader {
                                                id: ivvBtnLoader
                                                source: "components/buttons/default_buttons.qml"
                                                Layout.preferredWidth: 90
                                                onLoaded: {
                                                    item.text = "测量IVV"
                                                    item.sizeVariant = "sm"
                                                    item.styleVariant = "default"
                                                    item.colorVariant = "primary"
                                                }
                                                Connections {
                                                    target: ivvBtnLoader.item
                                                    function onClicked() {
                                                        if (serialBridge) {
                                                            serialBridge.start_polarization_measurement("IVV")
                                                            ivvStatus.text = "采集中..."
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 12

                                            Label {
                                                text: "原始值:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ivvResultOriginal
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                text: "扣除背景:"
                                                font.pixelSize: 12
                                                color: "#4b5563"
                                            }

                                            TextField {
                                                id: ivvResultAdjusted
                                                Layout.preferredWidth: 150
                                                readOnly: true
                                                selectByMouse: true
                                                placeholderText: "--"
                                                font.pixelSize: 13
                                            }

                                            Label {
                                                id: ivvStatus
                                                text: ""
                                                font.pixelSize: 12
                                                color: "#6b7280"
                                                Layout.preferredWidth: 80
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                color: "#f9fafb"
                                border.color: "#d1d5db"
                                border.width: 1
                                radius: 8
                                implicitHeight: calcContent.implicitHeight + 24

                                ColumnLayout {
                                    id: calcContent
                                    anchors.fill: parent
                                    anchors.margins: 16
                                    spacing: 16

                                    Label {
                                        text: "偏振计算 (基于 IVV 和 IVH)"
                                        font.pixelSize: 14
                                        font.weight: Font.Bold
                                        color: "#1f2937"
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 16

                                        Loader {
                                            id: calcPolBtnLoader
                                            source: "components/buttons/default_buttons.qml"
                                            Layout.preferredWidth: 120
                                            onLoaded: {
                                                item.text = "计算偏振度 P"
                                                item.sizeVariant = "md"
                                                item.styleVariant = "default"
                                                item.colorVariant = "primary"
                                            }
                                            Connections {
                                                target: calcPolBtnLoader.item
                                                function onClicked() {
                                                    if (serialBridge) {
                                                        serialBridge.calculate_polarization()
                                                    }
                                                }
                                            }
                                        }

                                        Label {
                                            text: "P = (IVV - IVH) / (IVV + IVH)"
                                            font.pixelSize: 11
                                            color: "#6b7280"
                                        }

                                        Label {
                                            text: "偏振度 P:"
                                            font.pixelSize: 12
                                            color: "#4b5563"
                                        }

                                        TextField {
                                            id: polarizationResult
                                            Layout.preferredWidth: 120
                                            readOnly: true
                                            selectByMouse: true
                                            placeholderText: "--"
                                            font.pixelSize: 13
                                        }

                                        Item {
                                            Layout.fillWidth: true
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 16

                                        Loader {
                                            id: calcAnisBtnLoader
                                            source: "components/buttons/default_buttons.qml"
                                            Layout.preferredWidth: 120
                                            onLoaded: {
                                                item.text = "计算各向异性 r"
                                                item.sizeVariant = "md"
                                                item.styleVariant = "default"
                                                item.colorVariant = "success"
                                            }
                                            Connections {
                                                target: calcAnisBtnLoader.item
                                                function onClicked() {
                                                    if (serialBridge) {
                                                        serialBridge.calculate_anisotropy()
                                                    }
                                                }
                                            }
                                        }

                                        Label {
                                            text: "r = (IVV - IVH) / (IVV + 2×IVH)"
                                            font.pixelSize: 11
                                            color: "#6b7280"
                                        }

                                        Label {
                                            text: "各向异性 r:"
                                            font.pixelSize: 12
                                            color: "#4b5563"
                                        }

                                        TextField {
                                            id: anisotropyResult
                                            Layout.preferredWidth: 120
                                            readOnly: true
                                            selectByMouse: true
                                            placeholderText: "--"
                                            font.pixelSize: 13
                                        }

                                        Item {
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Label {
                                        id: calcStatusLabel
                                        text: "请先测量 IVV 和 IVH 通道"
                                        font.pixelSize: 11
                                        color: "#9ca3af"
                                    }
                                }
                            }
                            }
                        }
                    }

                    Rectangle {
                        id: stabilityView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "光源稳定性监测"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Label {
                                text: "实时监测光源读数随时间的变化（每秒采集一次）"
                                font.pixelSize: 12
                                color: "#6b7280"
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: "#ffffff"
                                border.color: "#e5e7eb"
                                border.width: 1

                                property var dataPoints: []
                                property double axisXMin: 0
                                property double axisXMax: 60
                                property double axisYMin: 0
                                property double axisYMax: 100

                                function appendData(timestamp, value) {
                                    dataPoints.push({x: timestamp, y: value})
                                    canvas.requestPaint()
                                }

                                function clearData() {
                                    dataPoints = []
                                    axisXMin = 0
                                    axisXMax = 60
                                    axisYMin = 0
                                    axisYMax = 100
                                    canvas.requestPaint()
                                }

                                function updateAxisRange(timestamp, value) {
                                    if (value > axisYMax) axisYMax = value * 1.1
                                    if (value < axisYMin || axisYMin === 0) axisYMin = value * 0.9
                                    if (timestamp > 40) {
                                        axisXMax = timestamp + 20
                                    }
                                }

                                Canvas {
                                    id: canvas
                                    anchors.fill: parent
                                    anchors.margins: 40

                                    property int maxDisplayPoints: 2000

                                    onPaint: {
                                        var ctx = getContext("2d")
                                        ctx.clearRect(0, 0, width, height)

                                        if (parent.dataPoints.length < 2) return

                                        var padding = 10
                                        var chartWidth = width - 2 * padding
                                        var chartHeight = height - 2 * padding

                                        var xRange = parent.axisXMax - parent.axisXMin
                                        var yRange = parent.axisYMax - parent.axisYMin

                                        ctx.strokeStyle = "#e5e7eb"
                                        ctx.lineWidth = 1
                                        ctx.beginPath()
                                        for (var i = 0; i <= 5; i++) {
                                            var x = padding + (i / 5) * chartWidth
                                            ctx.moveTo(x, padding)
                                            ctx.lineTo(x, padding + chartHeight)
                                        }
                                        for (var j = 0; j <= 5; j++) {
                                            var y = padding + (j / 5) * chartHeight
                                            ctx.moveTo(padding, y)
                                            ctx.lineTo(padding + chartWidth, y)
                                        }
                                        ctx.stroke()

                                        ctx.strokeStyle = "#3b82f6"
                                        ctx.lineWidth = 2
                                        ctx.beginPath()

                                        var points = parent.dataPoints
                                        var totalPoints = points.length
                                        var step = 1

                                        if (totalPoints > maxDisplayPoints) {
                                            step = Math.floor(totalPoints / maxDisplayPoints)
                                            if (step < 1) step = 1
                                        }

                                        var drawnCount = 0
                                        for (var k = 0; k < totalPoints; k += step) {
                                            var point = points[k]
                                            var px = padding + ((point.x - parent.axisXMin) / xRange) * chartWidth
                                            var py = padding + chartHeight - ((point.y - parent.axisYMin) / yRange) * chartHeight
                                            if (drawnCount === 0) {
                                                ctx.moveTo(px, py)
                                            } else {
                                                ctx.lineTo(px, py)
                                            }
                                            drawnCount++
                                        }

                                        if (totalPoints > 0 && (totalPoints - 1) % step !== 0) {
                                            var lastPoint = points[totalPoints - 1]
                                            var lastPx = padding + ((lastPoint.x - parent.axisXMin) / xRange) * chartWidth
                                            var lastPy = padding + chartHeight - ((lastPoint.y - parent.axisYMin) / yRange) * chartHeight
                                            ctx.lineTo(lastPx, lastPy)
                                        }

                                        ctx.stroke()
                                    }
                                }

                                Label {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.margins: 8
                                    text: "时间 (秒)"
                                    font.pixelSize: 10
                                    color: "#6b7280"
                                }

                                Label {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 8
                                    text: parent.axisXMax.toFixed(0)
                                    font.pixelSize: 10
                                    color: "#6b7280"
                                }

                                Label {
                                    anchors.bottom: parent.bottom
                                    anchors.left: parent.left
                                    anchors.margins: 8
                                    text: parent.axisYMin.toFixed(0)
                                    font.pixelSize: 10
                                    color: "#6b7280"
                                }

                                Label {
                                    anchors.bottom: parent.bottom
                                    anchors.right: parent.right
                                    anchors.margins: 8
                                    text: parent.axisYMax.toFixed(0)
                                    font.pixelSize: 10
                                    color: "#6b7280"
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 16

                                Label {
                                    id: stabilityStatusLabel
                                    text: "状态: 待机"
                                    font.pixelSize: 12
                                    color: "#6b7280"
                                }

                                Label {
                                    id: stabilityCountLabel
                                    text: "数据点数: 0"
                                    font.pixelSize: 12
                                    color: "#6b7280"
                                }

                                Label {
                                    id: stabilityCurrentValueLabel
                                    text: "当前值: --"
                                    font.pixelSize: 12
                                    color: "#6b7280"
                                }

                                Item {
                                    Layout.fillWidth: true
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Loader {
                                    id: stabilityStartBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.preferredWidth: 100
                                    onLoaded: {
                                        item.text = "开始"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "success"
                                    }
                                    Connections {
                                        target: stabilityStartBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge) {
                                                serialBridge.start_stability_monitor()
                                            }
                                        }
                                    }
                                }

                                Loader {
                                    id: stabilityStopBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.preferredWidth: 100
                                    onLoaded: {
                                        item.text = "停止"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "error"
                                    }
                                    Connections {
                                        target: stabilityStopBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge) {
                                                serialBridge.stop_stability_monitor()
                                            }
                                        }
                                    }
                                }

                                Loader {
                                    id: stabilityClearBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.preferredWidth: 100
                                    onLoaded: {
                                        item.text = "清空"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "outline"
                                        item.colorVariant = "neutral"
                                    }
                                    Connections {
                                        target: stabilityClearBtnLoader.item
                                        function onClicked() {
                                            var chartRect = stabilityStartBtnLoader.parent.parent.children[2]
                                            chartRect.clearData()
                                            stabilityStatusLabel.text = "状态: 待机"
                                            stabilityCountLabel.text = "数据点数: 0"
                                            stabilityCurrentValueLabel.text = "当前值: --"
                                        }
                                    }
                                }

                                Item {
                                    Layout.fillWidth: true
                                }

                                Loader {
                                    id: stabilityExportBtnLoader
                                    source: "components/buttons/default_buttons.qml"
                                    Layout.preferredWidth: 120
                                    onLoaded: {
                                        item.text = "导出CSV"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "primary"
                                    }
                                    Connections {
                                        target: stabilityExportBtnLoader.item
                                        function onClicked() {
                                            if (serialBridge) {
                                                var timestamp = Qt.formatDateTime(new Date(), "yyyyMMdd_hhmmss")
                                                var fileName = "stability_data_" + timestamp + ".csv"
                                                var filePath = "D:/" + fileName
                                                serialBridge.export_stability_data(filePath)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    function updatePortModel() {
        if (!portSelectLoader.item || !serialBridge) return
        var portModel = Qt.createQmlObject('import QtQuick 6.0; ListModel {}', portSelectLoader.item)
        var ports = serialBridge.portList
        var portInfos = serialBridge.portInfoList
        for (var i = 0; i < ports.length; i++) {
            var displayText = ports[i]
            if (portInfos && i < portInfos.length) {
                var desc = portInfos[i].description
                if (desc && desc !== "") {
                    displayText = ports[i] + " - " + desc
                }
            }
            portModel.append({"text": displayText, "port": ports[i]})
        }
        portSelectLoader.item.model = portModel
    }

    function updateRealtimeTable() {
        if (!realtimeTableLoader.item) return
        realtimeTableLoader.item.headers = realtimeHeaders
        realtimeTableLoader.item.rows = realtimeRows
    }

    function appendLog(message) {
        logText = logText + message + "\n"
    }

    Connections {
        target: tabLoader.item
        function onCurrentIndexChanged() {
            viewStack.currentIndex = tabLoader.item.currentIndex
        }
    }

    Connections {
        target: portSelectLoader.item
        function onSelected(index) {
            if (portSelectLoader.item && portSelectLoader.item.model && index >= 0) {
                var item = portSelectLoader.item.model.get(index)
                selectedPort = item.port ? item.port : item.text
            }
        }
    }

    Connections {
        target: baudRateSelectLoader.item
        function onSelected(index) {
            if (baudRateSelectLoader.item && baudRateSelectLoader.item.model && index >= 0) {
                var baudText = baudRateSelectLoader.item.model.get(index).text
                selectedBaudRate = parseInt(baudText)
            }
        }
    }

    Connections {
        target: serialBridge
        function onPort_list_changed() {
            updatePortModel()
        }
        function onConnection_state_changed() {
            if (connectionStatusLoader.item) {
                connectionStatusLoader.item.colorVariant = serialBridge.statusColor
            }
        }
        function onLog_message(message) {
            appendLog(message)
        }
        function onRealtime_data_updated(line, data) {
            realtimeRows = data
            updateRealtimeTable()
        }
        function onData_received(text) {
            appendLog("[数据] " + text)
        }
        function onPolarization_data_ready(button_name, original_value, adjusted_value) {
            var originalStr = original_value.toFixed(2)
            var adjustedStr = adjusted_value.toFixed(2)
            switch(button_name) {
                case "IHH":
                    ihhResultOriginal.text = originalStr
                    ihhResultAdjusted.text = adjustedStr
                    ihhStatus.text = "完成"
                    break
                case "IHV":
                    ihvResultOriginal.text = originalStr
                    ihvResultAdjusted.text = adjustedStr
                    ihvStatus.text = "完成"
                    break
                case "IVH":
                    ivhResultOriginal.text = originalStr
                    ivhResultAdjusted.text = adjustedStr
                    ivhStatus.text = "完成"
                    break
                case "IVV":
                    ivvResultOriginal.text = originalStr
                    ivvResultAdjusted.text = adjustedStr
                    ivvStatus.text = "完成"
                    break
            }
        }
        function onBackground_measured(channel, average_value) {
            var valueStr = average_value.toFixed(2)
            switch(channel) {
                case "IHH":
                    bgIhhResult.text = valueStr
                    bgIhhStatus.text = "完成"
                    break
                case "IHV":
                    bgIhvResult.text = valueStr
                    bgIhvStatus.text = "完成"
                    break
                case "IVH":
                    bgIvhResult.text = valueStr
                    bgIvhStatus.text = "完成"
                    break
                case "IVV":
                    bgIvvResult.text = valueStr
                    bgIvvStatus.text = "完成"
                    break
            }
        }
        function onPolarization_progress(button_name, count) {
            var statusText = "采集中... " + count + "/20"
            switch(button_name) {
                case "Background_IHH":
                    bgIhhStatus.text = statusText
                    break
                case "Background_IHV":
                    bgIhvStatus.text = statusText
                    break
                case "Background_IVH":
                    bgIvhStatus.text = statusText
                    break
                case "Background_IVV":
                    bgIvvStatus.text = statusText
                    break
                case "IHH":
                    ihhStatus.text = statusText
                    break
                case "IHV":
                    ihvStatus.text = statusText
                    break
                case "IVH":
                    ivhStatus.text = statusText
                    break
                case "IVV":
                    ivvStatus.text = statusText
                    break
            }
        }
        function onStability_data_point(timestamp, value) {
            var chartRect = stabilityStartBtnLoader.parent.parent.children[2]
            chartRect.updateAxisRange(timestamp, value)
            chartRect.appendData(timestamp, value)
            stabilityCountLabel.text = "数据点数: " + chartRect.dataPoints.length
            stabilityCurrentValueLabel.text = "当前值: " + value.toFixed(0)
        }
        function onStability_monitor_started() {
            stabilityStatusLabel.text = "状态: 监测中..."
            var chartRect = stabilityStartBtnLoader.parent.parent.children[2]
            chartRect.clearData()
        }
        function onStability_monitor_stopped() {
            stabilityStatusLabel.text = "状态: 已停止"
        }
        function onPolarization_calculated(p_value, r_value) {
            polarizationResult.text = p_value.toFixed(4)
            anisotropyResult.text = r_value.toFixed(4)
            calcStatusLabel.text = "计算完成 (基于扣除背景后的 IVV 和 IVH)"
            calcStatusLabel.color = "#10b981"
        }
        function onCalculation_error(message) {
            calcStatusLabel.text = message
            calcStatusLabel.color = "#ef4444"
        }
    }

    Component.onCompleted: {
        logText = "[系统] 应用启动\n"
    }
}
