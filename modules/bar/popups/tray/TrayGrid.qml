pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import qs.components
import qs.services
import qs.config
import qs.animations

import "./shared"

PopupContent {
    id: root
    implicitWidth: Math.max(layout.implicitWidth, Utils.s(40))
    implicitHeight: Math.max(layout.implicitHeight, Utils.s(40))
    clip: true

    property bool droppingMode: false
    property real dropProgress: droppingMode ? 1 : 0

    Behavior on dropProgress {
        Settle {}
    }

    GridLayout {
        id: layout
        anchors.centerIn: parent
        columns: 4
        rowSpacing: Utils.s(Tokens.spacing.medium)
        columnSpacing: Utils.s(Tokens.spacing.medium)
        opacity: 1 - 0.7 * root.dropProgress

        Repeater {
            id: rep
            model: SysTray.trays.filter(t => !SysTray.isPinned(t.id ?? t.title))

            delegate: TrayItem {
                id: trayItem
            }
        }
    }

    TextIcon {
        anchors.centerIn: parent
        visible: root.dropProgress > 0
        opacity: root.dropProgress
        scale: 0.6 + 0.4 * root.dropProgress
        text: "add_circle"
    }

    DropArea {
        anchors.fill: parent
        keys: ["application/x-tray-item"]

        onEntered: drag => {
            const id = drag.getDataAsString("application/x-tray-item");

            if (!SysTray.isPinned(id)) {
                drag.accepted = false;
                return;
            }
            root.droppingMode = true;
        }

        onExited: root.droppingMode = false

        onDropped: drop => {
            const id = drop.getDataAsString("application/x-tray-item");
            root.droppingMode = false;
            if (!SysTray.isPinned(id))
                return;
            drop.acceptProposedAction();
            SysTray.unpin(id);
        }
    }
}
