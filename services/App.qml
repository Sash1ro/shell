pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.services

Singleton {
    id: root
    property list<DesktopEntry> apps: DesktopEntries.applications.values
    property list<SystemTrayItem> trays: SystemTray.items

    signal trayPinnedChanged

    function init() {
        Logger.info("Services", "Apps initialized");
    }

    function getTrays(pinned = false): list<SystemTrayItem> {
        return trays.values.filter(t => isPinned(t.id + t.tooltipTitle) === pinned);
    }

    function isPinned(id: var): bool {
        return Cache.bar.pinnedTray.includes(id); //qmllint disable missing-property
    }

    function toggleTrayPin(id: var): void {
        let currentPinned = [...Cache.bar.pinnedTray]; //qmllint disable missing-property
        const index = currentPinned.indexOf(id);

        if (index !== -1) {
            currentPinned.splice(index, 1);
        } else {
            currentPinned.push(id);
        }

        Cache.bar.pinnedTray = currentPinned; //qmllint disable missing-property
        Cache.save().then(() => root.trayPinnedChanged());
    }

    function iconExists(icon) {
        if (!icon || icon.length == 0)
            return false;
        return (Quickshell.iconPath(icon, true).length > 0) && !icon.includes("image-missing");
    }

    function getIconWithStr(str) {
        var entry = getEntry(str);
        if (entry)
            return entry.icon;
        if (iconExists(str))
            return str;
        return "application-x-executable";
    }

    function getEntry(str) {
        if (!str)
            return null;

        if (str.toLowerCase().includes("vscodium"))
            str = "vscodium";
        var entry = DesktopEntries.byId(str);
        if (entry)
            return entry;

        var lower = str.toLowerCase();
        if (lower !== str) {
            entry = DesktopEntries.byId(lower);
            if (entry)
                return entry;
        }

        entry = DesktopEntries.heuristicLookup(str);
        if (entry)
            return entry;

        if (lower !== str) {
            return DesktopEntries.heuristicLookup(lower);
        }

        return null;
    }

    function getTopLevelEntry(toplevel) {
        let candidates = new Set();

        if (toplevel?.title)
            candidates.add(toplevel.title);
        if (toplevel?.id)
            candidates.add(toplevel.id);
        if (toplevel?.wayland?.appId)
            candidates.add(toplevel.wayland.appId);
        if (toplevel?.wayland?.title)
            candidates.add(toplevel.wayland.title);

        for (let val of candidates) {
            let entry = getEntry(val);
            if (entry)
                return entry;
        }

        return null;
    }
}
