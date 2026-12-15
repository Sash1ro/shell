pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.enums
import qs.services

Singleton {
    id: root

    property alias bar: json.bar
    property alias theme: json.theme
    property alias display: json.display

    property alias _file: settingsView

    property var _saveResolve: null
    property var _saveReject: null
    property bool loaded: false

    readonly property string filePath: Quickshell.shellPath("data/settings.json")
    readonly property string serviceName: "Cache"

    signal updating
    signal updated
    signal updateFail(error: var)

    function _write(action: var): var {
        if (_saveResolve)
            return Promise.reject("Already saving");

        root.updating();

        return new Promise((resolve, reject) => {
            _saveResolve = resolve;
            _saveReject = reject;

            saveTimeout.restart();

            try {
                action();
            } catch (e) {
                _saveResolve = null;
                _saveReject = null;
                reject(e);
            }
        });
    }

    function save(): var {
        return _write(() => _file.writeAdapter());
    }

    function reset(): void {
        _write(() => _file.setText("{}")).then(() => Quickshell.reload(false)).catch(err => Logger.error(root.serviceName, "Reset failed:", err));
    }

    onUpdated: Logger.info(root.serviceName, "Settings updated")
    onUpdating: Logger.info(root.serviceName, "Settings updating")
    onUpdateFail: error => Logger.error(root.serviceName, "Settings update failed : ", error)

    FileView {
        id: settingsView

        path: Qt.resolvedUrl(root.filePath)
        watchChanges: true
        onFileChanged: reload()

        onLoaded: root.loaded = true
        onLoadFailed: e => {
            Logger.error(root.serviceName, "Settings loading failed : ", e);
            root.loaded = true;
        }

        onSaved: {
            if (root._saveResolve) {
                root._saveResolve();
                root._saveResolve = null;
                root._saveReject = null;
            }
            root.updated();
            saveTimeout.stop();
        }

        onSaveFailed: error => {
            if (root._saveReject) {
                root._saveReject(error);
                root._saveResolve = null;
                root._saveReject = null;
            }
            root.updateFail(error);
            saveTimeout.stop();
        }

        JsonAdapter {
            id: json

            property int version: 1

            property JsonObject user: JsonObject {
                property string avatar: ""
            }

            property JsonObject display: JsonObject {
                property real scale: 1
                property JsonObject font: JsonObject {
                    property string text: "Rubik"
                    property string icons: "Material Symbols Rounded"
                }
            }

            property JsonObject theme: JsonObject {
                property int mode: Matugen.Dark
                property int sourceColorIndex: 0
                property bool useWallColor: true
                property bool tintTrayIcon: false
                property color customColor: "#3C60D7"
                property int schemeType: Matugen.TonalSpot
                property real rounding: 17
                property JsonObject wallpaper: JsonObject {
                    property int transition: WallpaperTransition.Curtain
                    property string path: Quickshell.shellPath("assets/wallpaper/default_1.jpg")
                    property string folder: Quickshell.shellPath("assets/wallpaper/")
                    property bool tinted: false
                }
                property JsonObject surface: JsonObject {
                    property bool transparency: true
                    property bool borders: false
                    property real alpha: 0.75
                    property bool blur: true
                }
            }

            property JsonObject bar: JsonObject {
                property real height: 38
                property real margins: 0
                property bool autohide: false
                property real cornerRadius: 30
                property list<string> pinnedTray: []
            }
        }
    }

    Timer {
        id: saveTimeout

        interval: 3000
        onTriggered: {
            if (root._saveReject)
                root._saveReject("Save timed out");
            root._saveResolve = null;
            root._saveReject = null;
        }
    }
}
