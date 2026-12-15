pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.enums
import qs.services

Singleton {
    id: root

    property var _resolveFileCallback: null
    property var _rejectFileCallback: null

    property var _resolveIconCallback: null
    property var _rejectIconCallback: null
    property string osIconPath: ""
    property var wallpapers: []
    property var _wallpapersTmp: []
    property string _wallpapersPath: ""
    property bool wallpapersScanned: false
    property bool wallpapersScanning: false
    property int compositor: -1

    function detectCompositor(): void {
        const env = Quickshell.env("XDG_CURRENT_DESKTOP");
        const desktop = env?.trim().toLowerCase() ?? "";
        if (desktop !== "" && desktop.includes("hyprland"))
            root.compositor = Compositor.Hyprland;
        else if (desktop !== "" && desktop.includes("niri"))
            root.compositor = Compositor.Niri;

        if (root.compositor >= 0)
            Logger.info("Session", `${desktop} detected`);
        else {
            Logger.error("FATAL", `Incompatible compositor`);
            Quickshell.execDetached(["sh", "-c", "pkill -9 qs"]);
        }
    }

    function scanWallpapers(force = false): void {
        if (!Cache.loaded || wallpapersScanning || (wallpapersScanned && !force))
            return;

        _wallpapersPath = String(Cache.theme.wallpaper.folder); //qmllint disable missing-property
        if (!_wallpapersPath.endsWith("/"))
            _wallpapersPath += "/";
        _wallpapersTmp = [];
        wallpapersScanning = true;
        wallpaperScanner.exec(["ls", "-1", _wallpapersPath]);
    }

    function openFilePicker(title = null): var {
        const cmd = title ? [...filePicker.command, "--title", title] : filePicker.command;
        return new Promise((resolve, reject) => {
            root._resolveFileCallback = resolve;
            root._rejectFileCallback = reject;
            filePicker.exec(cmd);
        });
    }

    function getDistroIcon(): var {
        return new Promise((resolve, reject) => {
            root._resolveIconCallback = resolve;
            root._rejectIconCallback = reject;

            iconProc.exec(iconProc.command);
        });
    }

    function initIcon(): void {
        getDistroIcon().then(path => {
            osIconPath = path;
        }).catch(e => {
            Logger.error("Session", `Failed to get os icon`, e);
        });
    }

    function initShell(): void {
        try {
            Logger.info("Session", "Initialisation of the shell");
            root.detectCompositor();
            root.initIcon();
            root.scanWallpapers();
            Media.init();
            Ipc.init();
            Clipboard.init();
            GlobalState.ready = true; //qmllint disable missing-property
            Ui.init();
            Logger.success("Session", "Shell ready !");
        } catch (error) {
            Logger.error("Session", error);
        }
    }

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

    Process {
        id: iconProc

        command: ["python3", Quickshell.shellPath("scripts/distro-icon.py")]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const path = this.text.trim();

                if (path !== "") {
                    root._resolveIconCallback?.(path);
                    root._resolveIconCallback = null;
                    root._rejectIconCallback = null;
                }
            }
        }

        stderr: SplitParser {
            onRead: line => {
                Logger.info("Session", line.trim());
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root._rejectIconCallback?.("Distro icon process failed: " + exitCode);
                root._resolveIconCallback = null;
                root._rejectIconCallback = null;
            }
        }
    }

    Process {
        id: wallpaperScanner

        stdout: SplitParser {
            onRead: line => {
                if (/\.(png|jpe?g|webp|bmp|gif)$/i.test(line))
                    root._wallpapersTmp.push(root._wallpapersPath + line);
            }
        }
        stderr: SplitParser {
            onRead: line => {
                if (line.trim() !== "")
                    Logger.warn("Session", `Wallpaper scan: ${line.trim()}`);
            }
        }
        onExited: {
            root.wallpapers = root._wallpapersTmp;
            root._wallpapersTmp = [];
            root.wallpapersScanning = false;
            root.wallpapersScanned = true;
        }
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

    Connections {
        function onLoadedChanged(): void {
            if (Cache.loaded)
                root.scanWallpapers();
        }

        target: Cache
    }
}
