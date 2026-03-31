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
                source: "qml_components/status_indicators/ping_animation_status_indicators.qml"
                Layout.alignment: Qt.AlignVCenter
                onLoaded: {
                    item.sizeVariant = "md"
                    item.colorVariant = "warning"
                }
            }

            Label {
                id: deviceNameLabel
                text: "设备名称：未连接"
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
                text: "2026-02-12 00:00:00"
                Layout.alignment: Qt.AlignVCenter
                font.pixelSize: 14
                color: "#6b7280"
            }

            Loader {
                id: settingsBtnLoader
                source: "qml_components/buttons/default_buttons.qml"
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
                source: "qml_components/buttons/default_buttons.qml"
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

                            Loader {
                                id: portSelectLoader
                                source: "qml_components/select_dropdowns/default_select_dropdowns.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.fieldsetLegend = "串口选择"
                                    item.placeholderText = "选择端口..."
                                    item.sizeVariant = "md"
                                    item.styleVariant = "default"
                                    var portModel = Qt.createQmlObject('import QtQuick 6.0; ListModel {}', item)
                                    portModel.append({"text": "COM1"})
                                    portModel.append({"text": "COM2"})
                                    portModel.append({"text": "COM3"})
                                    portModel.append({"text": "COM4"})
                                    item.model = portModel
                                }
                            }

                            Loader {
                                id: baudRateSelectLoader
                                source: "qml_components/select_dropdowns/default_select_dropdowns.qml"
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
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: connectBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                    onLoaded: {
                                        item.text = "连接"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "primary"
                                    }
                                }

                                Loader {
                                    id: disconnectBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                    onLoaded: {
                                        item.text = "断开"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "error"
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
                        id: paramSection
                        Layout.fillWidth: true
                        color: "transparent"
                        implicitHeight: paramSectionContent.implicitHeight + 32

                        ColumnLayout {
                            id: paramSectionContent
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "参数配置"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            Label {
                                text: "采样频率 (Hz)"
                                font.pixelSize: 13
                                color: "#4b5563"
                            }

                            Loader {
                                id: sampleRateSliderLoader
                                source: "qml_components/range_sliders/default_range_sliders.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.from = 1
                                    item.to = 1000
                                    item.value = 100
                                    item.sizeVariant = "md"
                                    item.showSteps = true
                                    item.stepCount = 4
                                }
                            }

                            Label {
                                text: "增益倍数"
                                font.pixelSize: 13
                                color: "#4b5563"
                            }

                            Loader {
                                id: gainSliderLoader
                                source: "qml_components/range_sliders/default_range_sliders.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.from = 1
                                    item.to = 100
                                    item.value = 10
                                    item.sizeVariant = "md"
                                    item.showSteps = true
                                    item.stepCount = 5
                                }
                            }

                            Loader {
                                id: autoSaveCheckboxLoader
                                source: "qml_components/checkboxes/default_checkboxes.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "自动保存数据"
                                    item.checked = true
                                    item.sizeVariant = "md"
                                }
                            }

                            Loader {
                                id: debugModeCheckboxLoader
                                source: "qml_components/checkboxes/default_checkboxes.qml"
                                Layout.fillWidth: true
                                onLoaded: {
                                    item.text = "调试模式"
                                    item.checked = false
                                    item.sizeVariant = "md"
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
                                text: "操作控制"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#1f2937"
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: startBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                    onLoaded: {
                                        item.text = "开始"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "success"
                                    }
                                }

                                Loader {
                                    id: stopBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                    onLoaded: {
                                        item.text = "停止"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "default"
                                        item.colorVariant = "warning"
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: resetBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                    onLoaded: {
                                        item.text = "重置"
                                        item.sizeVariant = "md"
                                        item.styleVariant = "outline"
                                        item.colorVariant = "neutral"
                                    }
                                }

                                Loader {
                                    id: saveBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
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
                    source: "qml_components/tabs/radio_tabs_box_style.qml"
                    Layout.fillWidth: true
                    onLoaded: {
                        item.model = ["实时数据", "历史数据", "图像结果", "系统日志"]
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

                            Label {
                                text: "实时数据"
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
                                    text: "图表区域 - 实时数据曲线"
                                    font.pixelSize: 14
                                    color: "#9ca3af"
                                }
                            }

                            Loader {
                                id: realtimeTableLoader
                                source: "qml_components/table/basic_table.qml"
                                Layout.fillWidth: true
                                Layout.preferredHeight: 200
                                onLoaded: {
                                    var headers = ["时间", "通道1", "通道2", "通道3"]
                                    var rows = [
                                        ["00:00:01", "1.234", "2.345", "3.456"],
                                        ["00:00:02", "1.235", "2.346", "3.457"],
                                        ["00:00:03", "1.236", "2.347", "3.458"]
                                    ]
                                    item.headers = headers
                                    item.rows = rows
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

                                ScrollView {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    clip: true

                                    TextArea {
                                        text: "[2026-02-12 00:00:00] 系统启动\n[2026-02-12 00:00:01] 等待设备连接...\n[2026-02-12 00:00:02] 系统就绪\n[2026-02-12 00:00:05] 用户选择端口: COM3\n[2026-02-12 00:00:06] 用户设置波特率: 115200\n[2026-02-12 00:00:10] 尝试连接设备..."
                                        readOnly: true
                                        wrapMode: TextArea.Wrap
                                        font.pixelSize: 12
                                        color: "#374151"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: tabLoader.item
        function onCurrentIndexChanged() {
            viewStack.currentIndex = tabLoader.item.currentIndex
        }
    }
}
