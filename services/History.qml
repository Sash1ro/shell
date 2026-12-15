pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int maxEntries: 20

    readonly property HistoryList calc: HistoryList {
        fileName: "calc-history.json"
        key: "expr"
    }

    readonly property HistoryList cmd: HistoryList {
        fileName: "cmd-history.json"
        key: "cmd"
    }

    function pushCalcHistory(expr, result) {
        calc.push({
            expr: expr,
            result: result
        });
    }

    function pushCmdHistory(command) {
        cmd.push({
            cmd: command
        });
    }

    function clearCalcHistory() {
        calc.clear();
    }

    function clearCmdHistory() {
        cmd.clear();
    }

    function clearAllHistory() {
        calc.clear();
        cmd.clear();
    }

    component HistoryList: QtObject {
        id: list

        required property string fileName
        required property string key

        property var entries: []
        property bool initialized: false

        property FileView store: FileView {
            path: Quickshell.stateDir + "/" + list.fileName
            atomicWrites: true
            blockLoading: true

            onLoaded: {
                try {
                    const data = JSON.parse(text());
                    list.entries = Array.isArray(data) ? data : [];
                } catch (e) {
                    list.entries = [];
                }
                list.initialized = true;
            }

            onLoadFailed: error => {
                list.entries = [];
                list.initialized = true;
                if (error === FileViewError.FileNotFound) {
                    Qt.callLater(() => this.setText("[]"));
                }
            }
        }

        function push(entry) {
            entries = [entry].concat(entries.filter(e => e[key] !== entry[key])).slice(0, root.maxEntries);
            store.setText(JSON.stringify(entries, null, 2));
        }

        function clear() {
            entries = [];
            store.setText("[]");
        }
    }
}
