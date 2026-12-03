pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property bool open: false
    property string current: ""
    property Item anchor: null
    property string screenName: ""

    property var bars: []

    signal shown

    function show(id: string, item: Item, screen: ShellScreen): void {
        current = id;
        anchor = item;
        screenName = screen?.name ?? "";
        open = true;
        shown();
    }

    function showOrigin(id: string, screen: ShellScreen): void {
        current = id;
        anchor = null;
        screenName = screen?.name ?? "";
        open = true;
        shown();
    }

    function close(): void {
        open = false;
        current = "";
    }

    function toggle(id: string, item: Item, screen: ShellScreen): void {
        if (open && current === id && screenName === (screen?.name ?? ""))
            close();
        else
            show(id, item, screen);
    }

    function isOpen(id: string): bool {
        return (open && current === id);
    }

    function toggleOrigin(id: string, screen: ShellScreen): void {
        if (open && current === id && screenName === (screen?.name ?? ""))
            close();
        else
            showOrigin(id, screen);
    }

    function requestClose(): void {
        root.close();
    }

    Timer {
        id: closeTimer
        interval: 1
        onTriggered: root.close()
    }
}
