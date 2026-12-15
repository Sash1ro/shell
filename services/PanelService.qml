pragma Singleton

import QtQuick
import Quickshell
import qs.enums

Singleton {
    id: root

    property bool open: false
    property int current: PopupId.None
    property ShellScreen screen: null
    property string screenName: ""
    property var payload: null
    property var popups: ({})

    signal shown

    function registerPopup(id: int, popup: Item): void {
        const next = Object.assign({}, root.popups);
        next[id] = popup;
        root.popups = next;
    }

    function unregisterPopup(id: int, popup: Item): void {
        if (root.popups[id] !== popup)
            return;
        const next = Object.assign({}, root.popups);
        delete next[id];
        root.popups = next;
        if (root.current === id)
            root.close();
    }

    function show(id: int, screen: ShellScreen, data): void {
        current = id;
        root.screen = screen ?? null;
        screenName = screen?.name ?? "";
        payload = data ?? null;
        open = true;
        shown();
    }

    function toggle(id: int, screen: ShellScreen, data): void {
        if (open && current === id && screenName === (screen?.name ?? "") && data === payload)
            close();
        else
            show(id, screen, data);
    }

    function close(): void {
        open = false;
        current = PopupId.None;
    }

    function requestClose(): void {
        close();
    }
}
