pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import qs.components
import qs.services
import qs.animations

Item {
    id: trayItem
    required property SystemTrayItem modelData
    required property ShellScreen targetScreen
    readonly property string trayId: modelData.id ?? modelData.title
    readonly property bool dragging: dragHandler.active

    property url dragImage
    property bool shown: false

    implicitHeight: Utils.s(20)
    implicitWidth: Utils.s(20)
    scale: shown ? 1 : 0
    opacity: dragHandler.active ? 0.4 : (shown ? 1 : 0)

    Component.onCompleted: shown = true

    Behavior on scale {
        Pop {}
    }

    Behavior on opacity {
        Fade {}
    }

    Drag.dragType: Drag.Automatic
    Drag.active: dragHandler.active
    Drag.supportedActions: Qt.MoveAction
    Drag.imageSource: trayItem.dragImage
    Drag.hotSpot: Qt.point(width / 2, height / 2)
    Drag.mimeData: ({
            "application/x-tray-item": trayItem.trayId
        })

    Image {
        id: icon
        anchors.fill: parent
        source: trayItem.modelData.icon

        onSourceChanged: trayItem.dragImage = ""
    }

    DragHandler {
        id: dragHandler
        target: null
    }

    SMArea {
        onContainsMouseChanged: {
            if (containsMouse && trayItem.shown && trayItem.dragImage.toString() === "" && icon.status === Image.Ready && icon.width > 0 && icon.height > 0) {
                icon.grabToImage(result => {
                    if (trayItem)
                        trayItem.dragImage = result.url;
                }, Qt.size(icon.width, icon.height));
            }
        }
        onLeftClicked: trayItem.modelData.onlyMenu ? trayItem.openMenu() : trayItem.modelData.activate()
        onMiddleClicked: trayItem.modelData.secondaryActivate()
        onRightClicked: trayItem.openMenu()
    }

    property bool insidePopup: false

    function openMenu(): void {
        if (!modelData.hasMenu)
            return;

        const anchorItem = insidePopup ? PopupService.anchor : trayItem;
        PopupService.toggle("trayMenu", anchorItem, targetScreen, {
            item: modelData
        });
    }
}
