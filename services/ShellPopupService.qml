pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool open: false
    property string current: ""
    property string screenName: ""
    property var payload: null
    property var popups: ({})

    signal shown

    function registerPopup(id: string, popup: Item): void {
        const next = Object.assign({}, root.popups);
        next[id] = popup;
        root.popups = next;
    }

    function unregisterPopup(id: string, popup: Item): void {
        if (root.popups[id] !== popup)
            return;
        const next = Object.assign({}, root.popups);
        delete next[id];
        root.popups = next;
        if (root.current === id)
            root.close();
    }

    function show(id: string, screen: ShellScreen, data): void {
        current = id;
        screenName = screen?.name ?? "";
        payload = data ?? null;
        open = true;
        shown();
    }

    function toggle(id: string, screen: ShellScreen, data): void {
        if (open && current === id && screenName === (screen?.name ?? ""))
            close();
        else
            show(id, screen, data);
    }

    function close(): void {
        open = false;
        current = "";
        payload = null;
    }

    function requestClose(): void {
        close();
    }
}
