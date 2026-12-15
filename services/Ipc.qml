pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.enums
import qs.services

Singleton {
    signal init

    IpcHandler {
        function lock(): void {
            Lock.lock();
        }

        function reload(): void {
            Quickshell.reload(false);
        }

        function hardReload(): void {
            Quickshell.reload(true);
        }

        target: "session"
    }

    IpcHandler {
        function open(): void {
            GlobalState.settings = !GlobalState.settings;
        }

        function reset(): void {
            Cache.reset();
        }

        target: "settings"
    }

    IpcHandler {
        function set(path: string): void {
            Ui.setWall(path);
        }

        function switcher(): void {
            const activeName = HyprlandService.getActiveScreenName();
            const screen = Quickshell.screens.find(s => s.name === activeName) ?? Quickshell.screens[0];
            if (screen)
                PanelService.toggle(PopupId.WallSwitcher, screen);
        }

        target: "wallpaper"
    }

    IpcHandler {
        function open(): void {
            const activeName = HyprlandService.getActiveScreenName();
            const screen = Quickshell.screens.find(s => s.name === activeName) ?? Quickshell.screens[0];
            if (screen)
                PanelService.toggle(PopupId.QuickLaunch, screen);
        }

        function clip(): void {
            const activeName = HyprlandService.getActiveScreenName();
            const screen = Quickshell.screens.find(s => s.name === activeName) ?? Quickshell.screens[0];
            if (screen) {
                PanelService.toggle(PopupId.QuickLaunch, screen, LauncherType.Clip);
            }
        }

        target: "launcher"
    }
}
