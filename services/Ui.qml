pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.enums
import qs.services

Singleton {
    id: root

    readonly property string cat: "UI"

    property var _pending: null
    property var sourceColors: []
    property var _sourceColorsTmp: []
    property string _sourceColorsWallpaper: ""
    property bool _initialized: false
    readonly property bool depsReady: Cache.loaded && Colors.loaded //qmllint disable missing-property

    function init(): void {
        if (_initialized || !depsReady)
            return;
        _initialized = true;
        if (Cache.theme.useWallColor)
            loadSourceColors();
    }

    function loadSourceColors(): void {
        _sourceColorsWallpaper = String(Cache.theme.wallpaper.path);
        sourceColors = [];
        _sourceColorsTmp = [];
        if (!sourceColorsProcess.running)
            sourceColorsProcess.exec(sourceColorsProcess.command);
    }

    function setSourceColorIndex(index: int): void {
        Cache.theme.sourceColorIndex = index;
        Cache.save().then(() => root.updateTheme()).catch(err => Logger.error(root.cat, "Theme update failed:", err));
    }

    function updateHyprBorder(): void {
        if (!Colors.primary || !Colors.outline)
            return;
        hyprborder.exec(["hyprctl", "eval", `hl.config({ general = {col = {active_border = "${Colors.primary}", inactive_border = "${Colors.outline}" },},})`]);
    }

    function updateGtkColorScheme(): void {
        const bg = Colors.background;
        const linear = value => value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
        const luminance = 0.2126 * linear(bg.r) + 0.7152 * linear(bg.g) + 0.0722 * linear(bg.b);
        const scheme = Cache.theme.mode === Matugen.Light ? "prefer-light" : Cache.theme.mode === Matugen.Dark ? "prefer-dark" : luminance > 0.5 ? "prefer-light" : "prefer-dark";
        gtkColorScheme.exec(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", scheme]);
    }

    function updateTheme(): var {
        return new Promise((resolve, reject) => {
            if (matugen.running) {
                reject(new Error("Matugen update already running"));
                return;
            }
            root._pending = {
                resolve: resolve,
                reject: reject
            };
            if (Cache.theme.useWallColor)
                matugen.exec(["matugen", "image", Cache.theme.wallpaper.path, "-m", Matugen.toString(Cache.theme.mode), "--source-color-index", `${Cache.theme.sourceColorIndex}`, "--type", Matugen.typeToString(Cache.theme.schemeType), "--config", Quickshell.env("HOME") + "/.config/matugen/config.toml"]);
            else
                //qmllint disable missing-property
                matugen.exec(["matugen", "color", "hex", Cache.theme.customColor, "-m", Matugen.toString(Cache.theme.mode), "--type", Matugen.typeToString(Cache.theme.schemeType), "--config", Quickshell.env("HOME") + "/.config/matugen/config.toml"]);
        });
    }

    function setWall(path: string): void {
        if (Cache.theme.wallpaper.path === path) //qmllint disable missing-property
            return;

        Cache.theme.wallpaper.path = path; //qmllint disable missing-property
        Cache.save().catch(err => Logger.error(root.cat, "Wallpaper save failed:", err));
    }

    onDepsReadyChanged: {
        if (depsReady)
            init();
    }

    Connections {
        function onUpdated() {
            if (root._initialized) {
                root.updateHyprBorder();
                root.updateGtkColorScheme();
            }
        }

        target: Colors
    }

    Connections {
        function onPathChanged(): void {
            root.loadSourceColors();
        }

        target: Cache.theme.wallpaper
    }

    Connections {
        function onCustomColorChanged(): void {
            if (!Cache.theme.useWallColor)
                root.updateTheme();
        }

        target: Cache.theme
    }

    Process {
        id: matugen

        running: false
        onStarted: Logger.info(root.cat, "Updating Matugen Colors")
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                Logger.success(root.cat, "Matugen colors updated");
                Colors.reload();
                root.updateHyprBorder();
                generatedRefresh.exec([Quickshell.shellPath("scripts/sh/folderColors.sh")]);
                shellReload.exec([Quickshell.shellPath("scripts/sh/reload.sh")]);
                const p = root._pending;
                root._pending = null;
                if (p)
                    p.resolve(true);
            } else {
                const p = root._pending;
                root._pending = null;
                Logger.warn(root.cat, "Matugen exited with code", exitCode, "status", exitStatus);
                if (p)
                    p.reject(new Error("matugen exited with code " + exitCode));
            }
        }
    }

    Process {
        id: sourceColorsProcess

        command: ["matugen", "image", root._sourceColorsWallpaper, "--show-source-colors", "--config", Quickshell.env("HOME") + "/.config/matugen/config.toml"]
        stdout: SplitParser {
            onRead: line => {
                const color = line.trim();
                if (/^#[0-9a-f]{6}$/i.test(color))
                    root._sourceColorsTmp.push(color);
            }
        }
        onExited: {
            if (root._sourceColorsWallpaper !== String(Cache.theme.wallpaper.path)) {
                root.loadSourceColors();
                return;
            }
            root.sourceColors = root._sourceColorsTmp;
            root._sourceColorsTmp = [];
            if (root.sourceColors.length === 0)
                return;

            if (Cache.theme.sourceColorIndex >= root.sourceColors.length) {
                Cache.theme.sourceColorIndex = 0;
                Cache.save().then(() => root.updateTheme()).catch(err => Logger.error(root.cat, "Theme update failed:", err));
                return;
            }

            root.updateTheme().catch(err => Logger.error(root.cat, "Theme update failed:", err));
        }
    }

    Process {
        id: hyprborder

        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t === "ok")
                    Logger.success(root.cat, "Borders color applied");
                else if (t !== "")
                    Logger.warn(root.cat, t);
            }
        }
    }

    Process {
        id: generatedRefresh

        running: false
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
    }

    Process {
        id: gtkColorScheme

        running: false
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
    }

    Process {
        id: shellReload

        running: false
        stderr: SplitParser {
            onRead: line => line.trim() !== "" ? Logger.error(root.cat, line.trim()) : null
        }
    }
}
