import QtQuick
import Quickshell
import Quickshell.Io
import qs.enums
import qs.services
import ".."

LauncherMode {
    id: root

    property string query: ""
    property string result: ""
    property string resultFor: ""

    readonly property var history: History.calc.entries

    property Timer debounceTimer: Timer {
        id: debounce

        interval: 150
        onTriggered: {
            qalc.running = false;
            qalc.running = true;
        }
    }

    property Process qalcProcess: Process {
        id: qalc

        command: ["qalc", "-t", " " + root.query]
        stdout: StdioCollector {
            onStreamFinished: {
                root.resultFor = root.query;
                root.result = text.trim().split("\n")[0];
            }
        }
    }

    function accepts(kind, q) {
        return kind === LauncherType.Runner && q.startsWith("=");
    }

    function findInHistory(expr) {
        if (expr === "")
            return null;
        return root.history.find(h => h.expr === expr) ?? null;
    }

    function setQuery(expr) {
        root.query = expr;
    }

    function items(q) {
        const expr = q.slice(1).trim();
        const cached = findInHistory(expr);

        const targetQuery = cached ? "" : expr;
        if (root.query !== targetQuery)
            Qt.callLater(setQuery, targetQuery);

        const out = [];

        if (cached) {
            out.push({
                live: false,
                expr: cached.expr,
                result: cached.result
            });
        } else if (expr !== "" && result !== "" && resultFor === expr && result !== expr) {
            out.push({
                live: true,
                expr: expr,
                result: result
            });
        }

        for (const h of history) {
            if (cached && h.expr === cached.expr)
                continue;
            out.push({
                live: false,
                expr: h.expr,
                result: h.result
            });
        }

        return out;
    }

    function row(item) {
        return {
            thumb: "",
            glyph: item.live ? "functions" : "history",
            title: item.result,
            comment: item.expr
        };
    }

    function activate(item) {
        Quickshell.execDetached(["wl-copy", item.result]);
        History.pushCalcHistory(item.expr, item.result);
    }

    onQueryChanged: {
        result = "";
        debounce.stop();
        qalc.running = false;
        if (query !== "" && !findInHistory(query))
            debounce.restart();
    }

    loading: qalc.running || debounce.running

    placeholder: qsTr("calculate...")
    icon: "functions"

    emptyIcon: "calculate"
    emptyText: qsTr("Do calculations or maths expressions using qalc")
    notFoundIcon: "calculate"
    notFoundText: qsTr("Type an expression, e.g. = 5 km to miles")
}
