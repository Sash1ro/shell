pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    readonly property list<DesktopEntry> apps: DesktopEntries.applications.values
    readonly property list<DesktopEntry> displayedApps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property string fallbackIcon: "application-x-executable"
    readonly property var idOverrides: ({
            "vscodium": "vscodium"
        })

    function getEntry(str: string): DesktopEntry {
        if (!str)
            return null;

        const lower = str.toLowerCase();
        for (const [key, target] of Object.entries(idOverrides)) {
            if (lower.includes(key)) {
                str = target;
                break;
            }
        }

        return DesktopEntries.byId(str) ?? DesktopEntries.byId(str.toLowerCase()) ?? DesktopEntries.heuristicLookup(str) ?? DesktopEntries.heuristicLookup(str.toLowerCase()) ?? apps.find(a => a.startupWmClass?.toLowerCase() === str.toLowerCase()) ?? null;
    }

    function getTopLevelEntry(toplevel): DesktopEntry {
        if (!toplevel)
            return null;

        const candidates = new Set([toplevel.appId, toplevel.wayland?.appId, toplevel.id, toplevel.title, toplevel.wayland?.title].filter(Boolean));

        for (const val of candidates) {
            const entry = getEntry(val);
            if (entry)
                return entry;
        }

        return null;
    }

    function getIcon(source): string {
        const entry = typeof source === "string" ? getEntry(source) : source;
        return Quickshell.iconPath(entry?.icon, fallbackIcon);
    }

    function getIconStr(str: string): string {
        return Quickshell.iconPath(str, fallbackIcon);
    }
}
