pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import qs.services

Singleton {
    id: root

    readonly property list<SystemTrayItem> trays: SystemTray.items.values
    readonly property string fallbackIcon: "application-x-executable"

    signal pinChange

    function init() {
        Logger.info("Services", "Tray initialized");
    }

    function getTrays(pinned = false): list<SystemTrayItem> {
        return trays.filter(t => isPinned(t.id + t.tooltipTitle) === pinned);
    }

    function isPinned(id: var): bool {
        return Cache.bar.pinnedTray.includes(id); //qmllint disable missing-property
    }

    function pin(id: var): void {
        let currentPinned = [...Cache.bar.pinnedTray]; //qmllint disable missing-property
        let index = currentPinned.indexOf(id);
        if (index < 0) {
            currentPinned.push(id);
            Cache.bar.pinnedTray = currentPinned; //qmllint disable missing-property
            Cache.save().then(() => root.pinChange());
        }
    }

    function unpin(id: var): void {
        let currentPinned = [...Cache.bar.pinnedTray]; //qmllint disable missing-property
        let index = currentPinned.indexOf(id);
        if (index >= 0) {
            currentPinned.splice(index, 1);
            Cache.bar.pinnedTray = currentPinned; //qmllint disable missing-property
            Cache.save().then(() => root.pinChange());
        }
    }

    function clearPin(): void {
        Cache.bar.pinnedTray = []; //qmllint disable missing-property
        Cache.save().then(() => root.pinChange());
    }

    function pinUnpin(id: var): void {
        isPinned(id) ? unpin(id) : pin(id);
    }
}
