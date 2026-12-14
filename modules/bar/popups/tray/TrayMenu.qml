pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.config
import qs.animations
import qs.components

PopupContent {
    id: root
    padding: Utils.s(Tokens.spacing.small)

    readonly property color hoverColor: Qt.rgba(1, 1, 1, 0.08)

    readonly property var trayItem: PopupService.payload?.item ?? null
    property var stack: []
    readonly property var currentMenu: stack.length > 0 ? stack[stack.length - 1] : (trayItem?.menu ?? null)

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight
    focus: true

    onTrayItemChanged: {
        if (isCurrent && !trayItem)
            PopupService.requestClose();
    }

    onIsCurrentChanged: {
        if (isCurrent) {
            stack = [];
            swap.restart();
        }
    }

    Keys.onEscapePressed: event => {
        event.accepted = true;
        if (root.stack.length > 0)
            root.pop();
        else
            PopupService.requestClose();
    }

    Connections {
        target: PopupService
        function onPayloadChanged() {
            root.stack = [];
            swap.restart();
        }
    }

    function push(entry): void {
        stack = [...stack, entry];
        swap.restart();
    }

    function pop(): void {
        stack = stack.slice(0, -1);
        swap.restart();
    }

    NumberAnimation {
        id: swap
        target: col
        property: "opacity"
        from: 0
        to: 1
        duration: 140
        easing.type: Easing.OutCubic
    }

    QsMenuOpener {
        id: opener
        menu: root.currentMenu
    }

    QsMenuOpener {
        id: rootKeep
        menu: root.trayItem?.menu ?? null
    }

    ColumnLayout {
        id: col
        spacing: Utils.s(2)

        Rectangle {
            id: backButton
            visible: root.stack.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: Utils.s(28)
            radius: Utils.s(Tokens.radius.small)
            color: backMa.containsMouse ? root.hoverColor : Colors.transparent

            Behavior on color {
                Tint {}
            }

            Row {
                id: layout
                anchors.left: parent.left
                spacing: Utils.s(Tokens.spacing.small)

                TextIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "keyboard_arrow_left"
                }

                SText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Back")
                }
            }

            SMArea {
                id: backMa
                hoverEnabled: true
                onClicked: root.pop()
            }
        }

        Repeater {
            model: opener.children

            delegate: Item {
                id: row
                required property var modelData
                required property int index

                property bool isButton: radio.visible || check.visible

                visible: !(modelData.isSeparator && (index === opener.children.values.length - 1 || index === 0))
                Layout.fillWidth: true
                Layout.preferredHeight: modelData.isSeparator ? Utils.s(5) : Utils.s(28)
                Layout.preferredWidth: modelData.isSeparator ? 0 : Utils.s(16) + rowLayout.implicitWidth + (modelData.hasChildren ? Utils.s(22) : 0)
                property bool shown: false
                scale: shown ? 1 : 0.9
                opacity: shown ? 1 : 0
                Component.onCompleted: shown = true

                Behavior on scale {
                    Pop {}
                }
                Behavior on opacity {
                    Fade {}
                }

                Rectangle {
                    id: separator
                    visible: row.modelData.isSeparator
                    anchors.centerIn: parent
                    implicitWidth: parent.width - Utils.s(8)
                    implicitHeight: 0.24 * parent.height
                    radius: height / 2
                    color: Qt.darker(Colors.outline)
                    opacity: 1
                }

                Rectangle {
                    visible: !row.modelData.isSeparator
                    anchors.fill: parent
                    radius: Utils.s(Tokens.radius.small)
                    color: ma.containsMouse ? root.hoverColor : Colors.transparent

                    Behavior on color {
                        Tint {}
                    }

                    Rectangle {
                        color: Colors.primary
                        implicitHeight: ma.containsMouse ? 0.6 * parent.height : 0
                        radius: parent.radius
                        implicitWidth: Utils.s(2)

                        Behavior on implicitHeight {
                            Settle {}
                        }

                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                    }

                    RowLayout {
                        id: rowLayout
                        anchors.verticalCenter: parent.verticalCenter
                        x: Utils.s(8)
                        spacing: Utils.s(8)

                        TextIcon {
                            id: check
                            visible: row.modelData.buttonType === QsMenuButtonType.CheckBox
                            Layout.preferredWidth: visible ? Utils.s(14) : 0
                            Layout.rightMargin: Utils.s(Tokens.spacing.verySmall)
                            text: row.modelData.checkState === Qt.Checked ? "check" : "check_indeterminate_small"
                            color: Colors.primary
                        }

                        TextIcon {
                            id: radio
                            visible: row.modelData.buttonType === QsMenuButtonType.RadioButton
                            Layout.preferredWidth: visible ? Utils.s(14) : 0
                            Layout.rightMargin: Utils.s(Tokens.spacing.verySmall)
                            text: row.modelData.checkState === Qt.Checked ? "radio_button_checked" : "radio_button_unchecked"
                            color: Colors.primary
                        }

                        Image {
                            visible: row.modelData.icon !== ""
                            Layout.preferredWidth: visible ? Utils.s(16) : 0
                            Layout.preferredHeight: Utils.s(16)
                            source: row.modelData.icon
                            sourceSize: Qt.size(Utils.s(16), Utils.s(16))
                            Layout.alignment: Qt.AlignVCenter
                        }

                        SText {
                            Layout.maximumWidth: Utils.s(Tokens.maxTextSize)
                            text: row.modelData.text
                            opacity: row.modelData.enabled ? 1 : 0.4
                        }
                    }

                    TextIcon {
                        id: subMenuIcon
                        visible: row.modelData.hasChildren
                        text: "keyboard_arrow_right"
                        anchors.right: parent.right
                        anchors.rightMargin: Utils.s(ma.containsMouse ? 4 : 8)
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on anchors.rightMargin {
                            Reposition {}
                        }
                    }

                    SMArea {
                        id: ma
                        hoverEnabled: true
                        enabled: row.modelData.enabled
                        onLeftClicked: {
                            if (row.modelData.hasChildren) {
                                root.push(row.modelData);
                            } else {
                                row.modelData.triggered();
                                if (!row.isButton)
                                    PopupService.requestClose();
                            }
                        }
                    }
                }
            }
        }
    }
}
