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
            }

            Label {
                id: deviceNameLabel
                text: "设备名称：未连接"
                Layout.alignment: Qt.AlignVCenter
            }

            Label {
                id: runModeLabel
                text: "运行模式：待机"
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
            }

            Label {
                id: clockLabel
                text: "2026-02-12 00:00:00"
                Layout.alignment: Qt.AlignVCenter
            }

            Loader {
                id: settingsBtnLoader
                source: "qml_components/buttons/default_buttons.qml"
                Layout.alignment: Qt.AlignVCenter
            }

            Loader {
                id: helpBtnLoader
                source: "qml_components/buttons/default_buttons.qml"
                Layout.alignment: Qt.AlignVCenter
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
                                font.weight: Font.Bold
                            }

                            Loader {
                                id: portSelectLoader
                                source: "qml_components/select_dropdowns/default_select_dropdowns.qml"
                                Layout.fillWidth: true
                            }

                            Loader {
                                id: baudRateSelectLoader
                                source: "qml_components/select_dropdowns/default_select_dropdowns.qml"
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: connectBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                }

                                Loader {
                                    id: disconnectBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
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
                                font.weight: Font.Bold
                            }

                            Label {
                                text: "采样频率 (Hz)"
                            }

                            Loader {
                                id: sampleRateSliderLoader
                                source: "qml_components/range_sliders/default_range_sliders.qml"
                                Layout.fillWidth: true
                            }

                            Label {
                                text: "增益倍数"
                            }

                            Loader {
                                id: gainSliderLoader
                                source: "qml_components/range_sliders/default_range_sliders.qml"
                                Layout.fillWidth: true
                            }

                            Loader {
                                id: autoSaveCheckboxLoader
                                source: "qml_components/checkboxes/default_checkboxes.qml"
                                Layout.fillWidth: true
                            }

                            Loader {
                                id: debugModeCheckboxLoader
                                source: "qml_components/checkboxes/default_checkboxes.qml"
                                Layout.fillWidth: true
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
                                font.weight: Font.Bold
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: startBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                }

                                Loader {
                                    id: stopBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Loader {
                                    id: resetBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
                                }

                                Loader {
                                    id: saveBtnLoader
                                    source: "qml_components/buttons/default_buttons.qml"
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
                }

                StackLayout {
                    id: viewStack
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Rectangle {
                        id: realtimeView
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Label {
                                text: "实时数据"
                                font.weight: Font.Bold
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
                                    color: "#9ca3af"
                                }
                            }

                            Loader {
                                id: realtimeTableLoader
                                source: "qml_components/table/basic_table.qml"
                                Layout.fillWidth: true
                                Layout.preferredHeight: 200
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
                                font.weight: Font.Bold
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
                                font.weight: Font.Bold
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
                                font.weight: Font.Bold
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
                                        text: "[2026-02-12 00:00:00] 系统启动\n[2026-02-12 00:00:01] 等待设备连接...\n[2026-02-12 00:00:02] 系统就绪"
                                        readOnly: true
                                        wrapMode: TextArea.Wrap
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
