pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

import qs.services

Singleton {
    id: root

    function logout(): void {
        console.log("Logging out...");
        HyprlandService.exit();
    }

    function reboot(): void {
        console.log("Rebooting...");
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function shutdown(): void {
        console.log("Shutting down...");
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function lock(): void {
        console.log("Locking...");
        Lock.lock();
    }

    function suspend(): void {
        console.log("Suspending...");
        Quickshell.execDetached(["loginctl", "suspend"]);
    }

    function hibernate(): void {
        console.log("Hibernating...");
        Quickshell.execDetached(["loginctl", "hibernate"]);
    }

    property var _resolveFileCallback: null
    property var _rejectFileCallback: null

    function openFilePicker(title = null): var {
        const cmd = title ? [...filePicker.command, "--title", title] : filePicker.command;
        return new Promise((resolve, reject) => {
            root._resolveFileCallback = resolve;
            root._rejectFileCallback = reject;
            filePicker.exec(cmd);
        });
    }

    Process {
        id: filePicker
        command: ["zenity", "--file-selection"]

        stdout: StdioCollector {
            onStreamFinished: {
                const file = this.text.trim();
                if (root._resolveFileCallback && file && file !== "") {
                    root._resolveFileCallback(file);
                    root._resolveFileCallback = null;
                } else {
                    const e = "File not selected";
                    root._rejectFileCallback(e);
                    console.warn(e);
                    root._rejectFileCallback = null;
                }
            }
        }
    }
}
