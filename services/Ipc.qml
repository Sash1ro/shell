pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

import qs.services

//import qs.enums

Singleton {

    signal init

    IpcHandler {
        target: "shell"

        function lock(): void {
            Lock.lock();
        }

        function settings(): void {
            GlobalState.settings = !GlobalState.settings;
        }

        function reload(): void {
            Quickshell.reload(false);
        }

        function hardReload(): void {
            Quickshell.reload(true);
        }
    }

    IpcHandler {
        target: "settings"

        function reset(): void {
            Cache.reset();
        }
    }

    IpcHandler {
        target: "wallpaper"

        function set(path: string): void {
            Ui.setWall(path);
        }
    }
}
