pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

import qs.services
import qs.enums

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
    readonly property string cat: "Cache"

    signal updating
    signal updated
    signal updateFail(error: var)

    onUpdated: Logger.info(root.cat, "Settings updated")
    onUpdating: Logger.info(root.cat, "Settings updating")
    onUpdateFail: error => Logger.error(root.cat, "Settings update failed : ", error)

    FileView {
        id: settingsView
        path: Qt.resolvedUrl(root.filePath)
        watchChanges: true
        onFileChanged: reload()

        onLoaded: root.loaded = true
        onLoadFailed: e => {
            Logger.error(root.cat, "Settings loading failed : ", e);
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
                property int engine: Engine.Matugen
                property int mode: Mode.Dark
                property real rounding: 17
                property string wallpaper: Quickshell.shellPath("assets/wallpaper/default_1.jpg")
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
        _write(() => _file.setText("{}")).then(() => Quickshell.reload(false)).catch(err => Logger.error(root.cat, "Reset failed:", err));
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
