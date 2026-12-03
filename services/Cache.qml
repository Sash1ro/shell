pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

import qs.global
import qs.services

Singleton {
    id: root

    property alias bar: json.bar
    property alias theme: json.theme
    property alias display: json.display
    property alias _file: settingsView

    property var _saveResolve: null
    property var _saveReject: null

    readonly property string filePath: Quickshell.shellPath("data/settings.json")
    readonly property string cat: "Cache"

    signal updating
    signal updated
    signal updateFail(error: var)

    function init() {
        Logger.info("Services", "Cache initialized");
    }

    onUpdated: Logger.info(root.cat, "Settings updated")
    onUpdating: Logger.info(root.cat, "Settings updating")
    onUpdateFail: error => Logger.error(root.cat, "Settings update failed : ", error)

    FileView {
        id: settingsView
        path: Qt.resolvedUrl(root.filePath)
        blockLoading: !GlobalState.ready //qmllint disable missing-property
        watchChanges: true
        onFileChanged: reload()

        onLoadFailed: e => Logger.error(root.cat, "Settings loading failed : ", e)

        onSaved: {
            if (root._saveResolve) {
                root._saveResolve();
                root._saveResolve = null;
                root._saveReject = null;
            }
            root.updated();
        }

        onSaveFailed: error => {
            if (root._saveReject) {
                root._saveReject(error);
                root._saveResolve = null;
                root._saveReject = null;
            }
            root.updateFail(error);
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
                property string engine: "matugen"
                property string mode: "dark"
                property real rounding: 17
                property string wallpaper: ""
                property JsonObject surface: JsonObject {
                    property bool transparency: true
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

    function save() {
        if (_saveResolve)
            return Promise.reject("Already saving");

        root.updating();

        return new Promise((resolve, reject) => {
            _saveResolve = resolve;
            _saveReject = reject;

            try {
                _file.writeAdapter();
            } catch (e) {
                _saveResolve = null;
                _saveReject = null;
                reject(e);
            }
        });
    }

    function reset() {
        _file.setText("");
        return root.save();
    }
}
