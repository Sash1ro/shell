pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

Singleton {
    id: root

    readonly property list<HyprlandToplevel> toplevels: Hyprland.toplevels?.values ?? []
    readonly property bool gameModeActive: toplevels.some(t => (t.lastIpcObject.tags || []).some(tag => tag.startsWith("game")))

    property var _focusHistory: ({})

    function getTopLevelByStr(str: string): HyprlandToplevel {
        const cleaned = str.toLowerCase().trim();

        for (let i = 0; i < toplevels.length; i++) {
            const w = toplevels[i];
            const wEntry = Apps.getTopLevelEntry(w);

            const id = wEntry.id.toLowerCase().trim();
            const name = wEntry.name.toLowerCase().trim();
            const sClass = wEntry.startupClass.toLowerCase().trim();

            if ((cleaned.includes(name) && name !== "") || (cleaned.includes(id) && id !== "") || (cleaned.includes(sClass) && sClass !== "")) {
                return w;
            }
        }

        return null;
    }

    function getActiveScreenName(): string {
        return Hyprland.focusedMonitor?.name ?? "";
    }

    function focusByStr(str: string): void {
        Hyprland.refreshToplevels();
        Qt.callLater(() => {
            let window = getTopLevelByStr(str);
            if (window)
                window.wayland.activate();
        });
    }

    function focusWindowByAddress(address: string): void {
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${address}" })`);
    }

    function nextWorkspace(): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "e+1" })`);
    }

    function previousWorkspace(): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "e-1" })`);
    }

    function exit(): void {
        Hyprland.dispatch("hl.dsp.exit()");
    }

    function workspacesForMonitor(screen: ShellScreen): list<HyprlandWorkspace> {
        if (!screen)
            return [];
        return Hyprland.workspaces.values.filter(ws => ws.monitor?.name === screen.name);
    }

    function activeWindowForScreen(screen: ShellScreen): HyprlandToplevel {
        let ws = workspacesForMonitor(screen);
        return activeWindowForWorkspace(ws.find(w => w.active));
    }

    function monitorForScreen(screen: ShellScreen): HyprlandMonitor {
        return screen ? (Hyprland.monitorFor(screen) ?? null) : null;
    }

    function activeWindowForWorkspace(workspace: HyprlandWorkspace): HyprlandToplevel {
        if (!workspace)
            return null;

        const history = _focusHistory[workspace.name] || [];
        const alive = toplevels;

        for (let i = 0; i < history.length; i++) {
            let w = history[i];
            if (alive.includes(w) && w.workspace === workspace) {
                return w;
            }
        }

        return alive.find(w => w.workspace === workspace) ?? null;
    }

    function fullscreenOnScreen(screen: ShellScreen): bool {
        let win = root.activeWindowForScreen(screen)?.wayland;

        if (!win || !win.fullscreen)
            return false;

        let screens = win.screens; //qmllint disable unresolved-type
        if (!screens || screens.length === 0) //qmllint disable missing-property
            return true;

        for (let s of screens) {
            if (s === screen)
                return true;
        }

        return false;
    }

    function activeWindowForMonitor(screen: ShellScreen): HyprlandToplevel {
        const monitor = monitorForScreen(screen);
        return monitor ? activeWindowForWorkspace(monitor.activeWorkspace) : null;
    }

    Connections {
        function onActiveToplevelChanged() {
            const t = Hyprland.activeToplevel;
            if (!t || !t.workspace)
                return;

            const key = t.workspace.name;
            const prev = root._focusHistory[key] || [];

            const updatedHistory = [t, ...prev.filter(w => w !== t)];
            const newHistory = Object.assign({}, root._focusHistory);

            newHistory[key] = updatedHistory;
            root._focusHistory = newHistory;
        }

        target: Hyprland
    }
}
