pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property string cat: "UI"

    signal themeChanged
    signal wallChanged(string path)

    function init(): void {
        updateHyprBorder();
        Logger.info("Services", "UI initialized");
    }

    function updateHyprBorder(): void {
        hyprborder.exec(hyprborder.command);
    }

    Process {
        id: matugen
        running: false
        command: ["matugen", "image", Cache.theme.wallpaper.path, "--prefer", "lightness", "-m", Cache.theme.mode, "--source-color-index", "0"] //qmllint disable missing-property
        onStarted: Logger.info(root.cat, "Updating Matugen Colors")
        stderr: StdioCollector {
            onStreamFinished: () => text.trim() !== "" ? Logger.error(root.cat, "Matugen error:", text.trim()) : null
        }
        onExited: code => { //qmllint disable
            if (code === 0)
                Logger.success(root.cat, "Matugen colors updated");
            else
                Logger.warn(root.cat, "Matugen exited with code", code);
        }
    }

    Process {
        id: themeswitcher
        running: false
        command: ["sh", "-c", Quickshell.shellDir + "/scripts/theme.sh " + Cache.theme.engine] //qmllint disable missing-property
        stdout: StdioCollector {
            onRead: line => line.trim() !== "" ? Logger.info(root.cat, line.trim()) : null
        }
        stderr: StdioCollector {
            onStreamFinished: () => text.trim() !== "" ? Logger.error(root.cat, text.trim()) : null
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

    onWallChanged: path => {
        Cache.theme.wallpaper.path = path; //qmllint disable missing-property
        Cache.save().then(() => {
            if (Cache.theme.engine === "matugen") { //qmllint disable missing-property
                matugen.exec(matugen.command);
            }
        });
    }

    onThemeChanged: {
        hyprborder.exec(hyprborder.command);
        themeswitcher.exec(themeswitcher.command);
    }
}
