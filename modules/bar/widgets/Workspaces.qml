pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

import qs.services
import qs.components
import qs.config
import qs.animations

BarWidget {
    id: root

    readonly property real slot: Utils.s(20)
    readonly property real gap: Utils.s(6)
    readonly property real pad: Utils.s(0)
    readonly property real lineInset: Utils.s(6)
    readonly property real lineDrop: Utils.s(10)

    property int activeIdx: -1
    property bool ready: false

    function slotX(i) {
        return pad + i * (slot + gap);
    }

    function retarget() {
        if (activeIdx < 0)
            return;
        line.moveTo(slotX(activeIdx) + lineInset, slotX(activeIdx) + slot - lineInset);
    }

    onActiveIdxChanged: retarget()

    Component.onCompleted: {
        retarget();
        Qt.callLater(() => root.ready = true);
    }

    implicitHeight: Math.ceil(Config.innerBarSpace)
    implicitWidth: Math.ceil(pad * 2 + wRep.count * slot + Math.max(0, wRep.count - 1) * gap)

    SMArea {
        onWheelUp: HyprlandService.nextWorkspace()
        onWheelDown: HyprlandService.previousWorkspace()
    }

    StretchBar {
        id: line
        visible: root.activeIdx >= 0
        animated: root.ready
        height: Math.max(1, Math.round(Utils.s(1.5)))
        y: Math.round(root.height / 2 + root.lineDrop)
        color: Colors.primary
    }

    Repeater {
        id: wRep
        model: HyprlandService.workspacesForMonitor(root.targetScreen)

        delegate: Item {
            id: pill

            required property HyprlandWorkspace modelData
            required property int index

            readonly property bool isVisible: modelData.active
            readonly property bool isEmpty: modelData.toplevels.values.length === 0
            readonly property bool hovered: hh.hovered

            onIsVisibleChanged: if (isVisible)
                root.activeIdx = index
            Component.onCompleted: if (isVisible)
                root.activeIdx = index

            implicitWidth: root.slot
            implicitHeight: root.height
            x: root.slotX(index)

            Behavior on x {
                enabled: root.ready
                Glide {}
            }

            SText {
                id: wname
                anchors.centerIn: parent
                text: pill.modelData.id
                color: !pill.isEmpty && !pill.isVisible ? Colors.on_surface_variant : Colors.primary
                opacity: pill.isVisible ? 1 : pill.hovered ? 0.7 : (pill.isEmpty ? 0.25 : 1)

                Behavior on opacity {
                    Fade {}
                }
            }

            HoverHandler {
                id: hh
                cursorShape: Qt.PointingHandCursor
            }

            SMArea {
                onLeftClicked: pill.modelData.activate()
                onWheelUp: HyprlandService.nextWorkspace()
                onWheelDown: HyprlandService.previousWorkspace()
            }
        }
    }
}
