pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

import qs.services

//import qs.enums

Singleton {

    function init() {
        Logger.info("Services", "IPC initialized");
    }

    IpcHandler {
        target: "shell"

        function lock(): void {
            Lock.lock();
        }

        function reload(): void {
            Quickshell.reload(false);
        }

        function hardReload(): void {
            Quickshell.reload(true);
        }
    }

    IpcHandler {
        target: "wallpaper"

        function set(path: string): void {
            Ui.wallChanged(path);
        }
    }
}
