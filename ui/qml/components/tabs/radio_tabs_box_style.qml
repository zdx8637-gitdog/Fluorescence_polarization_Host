import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

pragma ComponentBehavior: Bound

Control {
    id: tabsContainer

    property var model: ["Tab 1", "Tab 2", "Tab 3"]
    property int currentIndex: 0
    property string styleVariant: "box"
    property string sizeVariant: "md"
    property string colorVariant: ""
    property bool showContent: false
    property string radioGroupName: "tabs_group"

    property string text: ""
    property bool checked: false
    signal clicked()

    QtObject {
        id: internal
        readonly property color colorBase100: "#f3f4f6"
        readonly property color colorBase300: "#d1d5db"
        readonly property color colorTabActive: "#ffffff"
        readonly property color colorTabInactive: "transparent"
        readonly property color colorBoxBackground: "#e5e7eb"

        readonly property real tabHeight: {
            switch (tabsContainer.sizeVariant) {
                case "xs": return 24
                case "sm": return 32
                case "md": return 40
                case "lg": return 48
                case "xl": return 56
                default: return 40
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
    }

    ButtonGroup {
        id: radioButtonGroup
    }

    // 计算内容宽度
    readonly property real contentWidth: {
        if (text !== "") {
            // 单标签模式
            return text.length * internal.fontSize + internal.horizontalPadding * 2
        } else {
            // 多标签模式 - 计算所有标签宽度总和
            var totalWidth = 0
            for (var i = 0; i < model.length; i++) {
                totalWidth += model[i].length * internal.fontSize * 0.6 + internal.horizontalPadding * 2
            }
            return totalWidth
        }
    }

    implicitWidth: contentWidth
    implicitHeight: internal.tabHeight

    contentItem: Loader {
        anchors.fill: parent
        sourceComponent: tabsContainer.text !== "" ? singleTabComponent : containerComponent
    }

    Component {
        id: singleTabComponent
        RadioButton {
            id: singleTab
            text: tabsContainer.text
            checked: tabsContainer.checked
            ButtonGroup.group: radioButtonGroup

            onClicked: tabsContainer.clicked()
            onCheckedChanged: {
                if (checked !== tabsContainer.checked) {
                    tabsContainer.checked = checked
                }
            }

            hoverEnabled: true
            indicator: null

            background: Rectangle {
                implicitWidth: singleTab.contentItem ? singleTab.contentItem.implicitWidth + 24 : 40
                implicitHeight: internal.tabHeight
                radius: 4
                color: singleTab.checked ? internal.colorTabActive : "transparent"
                border.width: singleTab.checked ? 1 : 0
                border.color: internal.colorBase300
            }

            contentItem: Text {
                text: singleTab.text
                color: singleTab.checked ? "#1f2937" : "#6b7280"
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
        // [Fix]: 使用Row而非RowLayout，避免自动分布
        Row {
            spacing: 0  // [Fix]: 无缝衔接
            anchors.left: parent.left  // [Fix]: 左对齐
            anchors.verticalCenter: parent.verticalCenter

            Repeater {
                model: tabsContainer.model

                RadioButton {
                    id: tabButton
                    required property int index
                    required property var modelData
                    property int tabIndex: index

                    text: modelData
                    checked: tabIndex === tabsContainer.currentIndex
                    ButtonGroup.group: radioButtonGroup

                    onCheckedChanged: {
                        if (checked) tabsContainer.currentIndex = tabIndex
                    }

                    hoverEnabled: true
                    indicator: null

                    background: Rectangle {
                        implicitWidth: tabButton.contentItem ? tabButton.contentItem.implicitWidth + internal.horizontalPadding * 2 : 40
                        implicitHeight: internal.tabHeight
                        radius: 4
                        color: tabButton.checked ? internal.colorTabActive : "transparent"
                        border.width: tabButton.checked ? 1 : 0
                        border.color: internal.colorBase300
                    }

                    contentItem: Text {
                        text: tabButton.text
                        color: tabButton.checked ? "#1f2937" : "#6b7280"
                        font.pixelSize: internal.fontSize
                        font.weight: tabButton.checked ? Font.Medium : Font.Normal
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    leftPadding: internal.horizontalPadding
                    rightPadding: internal.horizontalPadding
                }
            }
        }
    }
}
