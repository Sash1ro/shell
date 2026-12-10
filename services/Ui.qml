pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.services
import qs.enums

Singleton {
    id: root

    readonly property string cat: "UI"

    property var _pending: null
    property bool _initialized: false
    readonly property bool depsReady: Cache.loaded && Colors.loaded //qmllint disable missing-property

    onDepsReadyChanged: {
        if (depsReady)
            init();
    }

    function init(): void {
        if (_initialized || !depsReady)
            return;
        _initialized = true;
        updateTheme().catch(err => Logger.error(root.cat, "Theme update failed:", err));
    }

    function updateHyprBorder(): void {
        hyprborder.exec(hyprborder.command);
    }

    function updateTheme(): var {
        return new Promise((resolve, reject) => {
            if (Cache.theme.engine !== Engine.Matugen) { //qmllint disable missing-property
                resolve(false);
                return;
            }
            if (matugen.running) {
                reject(new Error("Matugen is already running"));
                return;
            }
            root._pending = {
                resolve: resolve,
                reject: reject
            };
            matugen.exec(matugen.command);
        });
    }

    function setWall(path: string): void {
        if (Cache.theme.wallpaper === path) //qmllint disable missing-property
            return;

        Cache.theme.wallpaper = path; //qmllint disable missing-property
        Cache.save().then(() => root.updateTheme()).catch(err => Logger.error(root.cat, "Theme update failed:", err));
    }

    Process {
        id: matugen
        running: false
        command: ["matugen", "image", Cache.theme.wallpaper, "-m", Mode.toString(Cache.theme.mode), "--source-color-index", "0"] //qmllint disable missing-property
        onStarted: Logger.info(root.cat, "Updating Matugen Colors")
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
        onExited: (exitCode, exitStatus) => {
            const p = root._pending;
            root._pending = null;

            if (exitCode === 0) {
                Logger.success(root.cat, "Matugen colors updated");
                hyprborder.exec(hyprborder.command);
                themeswitcher.exec(themeswitcher.command);
                if (p)
                    p.resolve(true);
            } else {
                Logger.warn(root.cat, "Matugen exited with code", exitCode, "status", exitStatus);
                if (p)
                    p.reject(new Error("matugen exited with code " + exitCode));
            }
        }
    }

    Process {
        id: themeswitcher
        running: false
        command: ["sh", "-c", Quickshell.shellDir + "/scripts/sh/theme.sh " + Engine.toString(Cache.theme.engine)] //qmllint disable missing-property
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
    }

    Process {
        id: hyprborder
        running: false
        command: ["sh", "-c", `hyprctl eval ' hl.config({ general = {col = {active_border = "${Colors.primary}", inactive_border = "${Colors.outline}" },},})'`]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t === "ok")
                    Logger.success(root.cat, "Borders color applied");
                else
                    Logger.warn(root.cat, t);
            }
        }
    }
}
