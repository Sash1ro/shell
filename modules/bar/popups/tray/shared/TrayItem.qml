pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import qs.animations
import qs.components
import qs.services
import qs.enums
import Quickshell.Services.SystemTray

Item {
    id: trayItem

    required property SystemTrayItem modelData
    required property ShellScreen targetScreen
    readonly property string trayId: modelData.id ?? modelData.title
    readonly property bool dragging: dragHandler.active

    property real tintAmount: 0.8

    property url dragImage
    property bool shown: false
    property bool insidePopup: false

    function openMenu(): void {
        if (!modelData.hasMenu)
            return;

        const anchorItem = insidePopup ? PopupService.anchor : trayItem;
        PopupService.toggle(PopupId.TrayMenu, anchorItem, targetScreen, {
            item: modelData
        });
    }

    implicitHeight: Utils.s(20)
    implicitWidth: Utils.s(20)
    scale: shown ? 1 : 0
    opacity: dragHandler.active ? 0.4 : (shown ? 1 : 0)

    Component.onCompleted: shown = true

    Drag.dragType: Drag.Automatic
    Drag.active: dragHandler.active
    Drag.supportedActions: Qt.MoveAction
    Drag.imageSource: trayItem.dragImage
    Drag.hotSpot: Qt.point(width / 2, height / 2)
    Drag.mimeData: ({
            "application/x-tray-item": trayItem.trayId
        })

    Behavior on scale {
        Pop {}
    }

    Behavior on opacity {
        Fade {}
    }

    Image {
        id: icon

        anchors.fill: parent
        source: trayItem.modelData.icon
        onSourceChanged: trayItem.dragImage = ""
        visible: true
        layer.enabled: Cache.theme.tintTrayIcon //qmllint disable missing-property
        layer.effect: ShaderEffect {
            id: tintEffect

            property var source
            property color tint: Colors.primary

            anchors.fill: parent
            fragmentShader: Quickshell.shellPath("assets/shaders/tint.frag.qsb")
        }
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
}
