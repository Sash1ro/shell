pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components
import qs.enums
import qs.animations

import qs.config
import qs.modules.bar.popups.tray.shared

BarWidget {
    id: root

    implicitHeight: Math.ceil(layout.implicitHeight)
    implicitWidth: Math.ceil(layout.implicitWidth)

    readonly property list<SystemTrayItem> trays: SysTray.trays
    property bool open: PopupService.isOpen(PopupId.Tray)

    property bool droppingMode: false
    property real dropProgress: droppingMode ? 1 : 0

    Behavior on dropProgress {
        Settle {}
    }

    RowLayout {
        id: layout
        anchors.verticalCenter: parent.verticalCenter
        spacing: Utils.s(Tokens.spacing.small)

        TextIcon {
            id: addIcon
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: implicitWidth * root.dropProgress
            Layout.rightMargin: -layout.spacing * (1 - root.dropProgress)
            visible: root.dropProgress > 0
            opacity: root.dropProgress
            scale: 0.6 + 0.4 * root.dropProgress
            text: "add_circle"
            size: Tokens.iconSize.normal
        }

        Repeater {
            model: SysTray.trays.filter(t => SysTray.isPinned(t.id ?? t.title))

            delegate: TrayItem {
                id: trayItem
                targetScreen: root.targetScreen
                implicitHeight: Utils.s(18)
                implicitWidth: Utils.s(18)
                onDraggingChanged: PopupService.show(PopupId.Tray, root, root.targetScreen)
            }
        }

        IconButton {
            id: button
            Layout.alignment: Qt.AlignVCenter
            icon: "keyboard_arrow_down"
            rotation: root.open ? 180 : 0
            iconSize: Tokens.iconSize.normal //qmllint disable missing-property
            onLeftClicked: () => {
                PopupService.toggle(PopupId.Tray, root, root.targetScreen);
            }

            Behavior on rotation {
                Reposition {}
            }
        }
    }

    DropArea {
        anchors.fill: parent
        keys: ["application/x-tray-item"]

        onEntered: d => {
            if (SysTray.isPinned(d.getDataAsString("application/x-tray-item")))
                return;
            root.droppingMode = true;
        }
        onExited: root.droppingMode = false

        onDropped: drop => {
            const id = drop.getDataAsString("application/x-tray-item");
            SysTray.pin(id);
            root.droppingMode = false;
            drop.acceptProposedAction();
        }
    }
}
