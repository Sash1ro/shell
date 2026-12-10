pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

import qs.services
import qs.components
import qs.config
import qs.animations

BarWidget {
    id: root

    readonly property real slot: Utils.s(20)       // minimum pill width
    readonly property real gap: Utils.s(6)
    readonly property real pad: Utils.s(0)
    readonly property real textPad: Utils.s(8)     // extra room around named labels
    readonly property real lineInset: Utils.s(6)
    readonly property real lineDrop: Utils.s(10)

    property Item activeItem: null
    property bool ready: false

    function retarget() {
        const it = root.activeItem;
        if (!it)
            return;
        const left = row.x + it.x;
        line.moveTo(left + lineInset, left + it.width - lineInset);
    }

    // Follow the active pill if its position or width changes
    // (a neighbour appears/disappears, a name changes, ...)
    Connections {
        target: root.activeItem
        function onXChanged() {
            root.retarget();
        }
        function onWidthChanged() {
            root.retarget();
        }
    }

    onActiveItemChanged: retarget()

    Component.onCompleted: {
        retarget();
        Qt.callLater(() => root.ready = true);
    }

    implicitHeight: Math.ceil(Config.innerBarSpace)
    implicitWidth: Math.ceil(pad * 2 + row.implicitWidth)

    SMArea {
        onWheelUp: HyprlandService.nextWorkspace()
        onWheelDown: HyprlandService.previousWorkspace()
    }

    StretchBar {
        id: line
        visible: root.activeItem !== null
        animated: root.ready
        height: Math.max(1, Math.round(Utils.s(1.5)))
        y: Math.round(root.height / 2 + root.lineDrop)
        color: Colors.primary
    }

    Row {
        id: row
        x: root.pad
        height: root.height
        spacing: root.gap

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
                    root.activeItem = pill
                Component.onCompleted: if (isVisible)
                    root.activeItem = pill

                // Fits the label, never narrower than a numeric slot
                implicitWidth: Math.max(root.slot, Math.ceil(wname.implicitWidth) + root.textPad)
                implicitHeight: root.height
                width: implicitWidth
                height: implicitHeight

                SText {
                    id: wname
                    anchors.centerIn: parent
                    text: pill.modelData.name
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
}
