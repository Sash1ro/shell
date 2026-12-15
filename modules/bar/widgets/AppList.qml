pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.animations
import qs.components
import qs.config
import qs.services

BarWidget {
    id: root

    readonly property HyprlandToplevel activeToplevel: HyprlandService.activeWindowForMonitor(targetScreen)

    property var firstSeen: ({})
    property int tick: 0
    property var shownKeys: []

    readonly property var live: {
        root.tick; //qmllint disable confusing-expression-statement

        const now = Date.now();
        const map = Object.create(null);
        const keys = [];
        let pending = false;

        for (const t of HyprlandService.toplevels) {
            if (root.isJunk(t))
                continue;

            let k = root.resolvedKey(t);

            if (k === "") {
                const seen = root.firstSeen[t.address] ?? (root.firstSeen[t.address] = now);
                if (now - seen < 2000) {
                    pending = true;
                    continue;
                }

                const cls = String(t.lastIpcObject.class ?? "").toLowerCase();
                const title = String(t.lastIpcObject.title ?? "");

                if (cls === "" && title === "")
                    continue;

                k = root.keyAliases[cls] ?? (cls || ("unknown:" + t.address));
            }

            if (!map[k]) {
                map[k] = [];
                keys.push(k);
            }
            map[k].push(t);
        }
        return {
            keys: keys,
            map: map,
            pending: pending
        };
    }

    readonly property var keyAliases: ({
            "steamwebhelper": "steam"
        })

    function resolvedKey(t): string {
        const appId = t.wayland ? String(t.wayland.appId ?? "") : "";
        if (appId === "")
            return "";
        const entry = Apps.getTopLevelEntry(t);
        const id = entry?.id ? String(entry.id) : appId;
        const key = id.toLowerCase();
        return root.keyAliases[key] ?? key;
    }

    function isJunk(t): bool {
        const ipc = t.lastIpcObject;
        if (!ipc)
            return false;
        if (ipc.mapped === false || ipc.hidden === true)
            return true;
        if (ipc.size && (ipc.size[0] < 50 || ipc.size[1] < 50))
            return true;
        return false;
    }

    function focusWindow(t) {
        if (!t)
            return;
        if (t.wayland)
            t.wayland.activate();
        else
            HyprlandService.focusWindowByAddress(t.address);
    }

    function cycle(windows, dir: int) {
        const n = windows.length;
        if (n === 0)
            return;
        const i = windows.indexOf(activeToplevel);
        focusWindow(windows[i < 0 ? 0 : (i + dir + n) % n]);
    }

    implicitHeight: Math.ceil(wRow.implicitHeight)
    implicitWidth: Math.ceil(wRow.implicitWidth)
    onLiveChanged: settle.restart()
    Component.onCompleted: shownKeys = live.keys

    Timer {
        interval: 250
        repeat: true
        running: root.live.pending
        onTriggered: root.tick++
    }

    Timer {
        id: settle

        interval: 150
        onTriggered: {
            const next = root.live.keys;
            const cur = root.shownKeys;
            if (next.length !== cur.length || next.some((k, i) => k !== cur[i]))
                root.shownKeys = next;
        }
    }

    ScriptModel {
        id: appModel

        values: root.shownKeys
    }

    RowLayout {
        id: wRow

        spacing: 10

        Repeater {
            model: appModel

            delegate: Item {
                id: pill

                required property string modelData

                readonly property var windows: root.live.map[modelData] ?? []
                readonly property int count: windows.length
                readonly property int activeIndex: windows.indexOf(root.activeToplevel)
                readonly property bool isActive: activeIndex >= 0
                readonly property var entry: count > 0 ? Apps.getTopLevelEntry(windows[0]) : null

                readonly property string iconName: {
                    if (entry?.icon)
                        return entry.icon;
                    const m = /^steam_app_(\d+)$/.exec(modelData);
                    return m ? "steam_icon_" + m[1] : modelData;
                }
                readonly property string icon: Quickshell.iconPath(iconName, "application-x-executable")

                implicitWidth: appIcon.implicitSize
                implicitHeight: appIcon.implicitSize
                visible: count > 0

                IconImage {
                    id: appIcon

                    x: Math.round((pill.width - width) / 2)
                    y: Math.round((pill.height - height) / 2)
                    source: pill.icon
                    implicitSize: Utils.s(Config.iconSize.big) //qmllint disable missing-property
                    backer.sourceSize: Qt.size(implicitSize, implicitSize)
                    smooth: true
                    mipmap: true
                    opacity: status === Image.Ready ? 1 : 0

                    Behavior on scale {
                        Pop {}
                    }
                }

                Row {
                    spacing: 3
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: -5

                    Repeater {
                        model: Math.min(pill.count, 3)

                        delegate: Rectangle {
                            id: dot

                            required property int index
                            readonly property bool focused: pill.activeIndex === index

                            implicitHeight: 5
                            implicitWidth: focused ? 16 : 5
                            radius: implicitHeight / 2
                            color: Colors.primary
                            opacity: focused ? 1 : 0.5

                            Behavior on implicitWidth {
                                Settle {}
                            }
                            Behavior on opacity {
                                Settle {}
                            }
                        }
                    }
                }

                Rectangle {
                    visible: pill.count > 3
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: -4
                    anchors.rightMargin: -4
                    implicitWidth: 13
                    implicitHeight: 13
                    radius: 7
                    color: Colors.primary

                    TextIcon {
                        anchors.centerIn: parent
                        text: "add"
                        size: 10
                        fill: 1
                        color: Colors.on_primary
                    }
                }

                SMArea {
                    onMiddleClicked: pill.entry?.execute()
                    onLeftClicked: () => {
                        if (pill.count === 1 || !pill.isActive)
                            root.focusWindow(pill.windows[Math.max(pill.activeIndex, 0)]);
                        else
                            root.cycle(pill.windows, 1);
                    }
                    onWheelUp: root.cycle(pill.windows, -1)
                    onWheelDown: root.cycle(pill.windows, 1)
                }
            }
        }
    }
}
