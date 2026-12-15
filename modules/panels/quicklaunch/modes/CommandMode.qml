import QtQuick
import Quickshell
import qs.enums
import qs.services
import ".."

LauncherMode {
    id: root

    readonly property var history: History.cmd.entries

    function accepts(kind, query) {
        return kind === LauncherType.Runner && query.startsWith(">");
    }

    function runCommand(cmd) {
        const clean = cmd.trim();
        if (clean === "")
            return false;

        const finalCmd = clean.replace(/(^|[;&|]\s*)sudo(?=\s|$)/g, "$1pkexec");
        Quickshell.execDetached(["sh", "-c", finalCmd]);
        History.pushCmdHistory(clean);
        return true;
    }

    function submit(rawQuery) {
        const cmd = rawQuery.trim().slice(1).trim();
        return runCommand(cmd);
    }

    function items(q) {
        const cmd = q.slice(1).trim();
        const cached = cmd === "" ? null : (root.history.find(h => h.cmd === cmd) ?? null);

        const out = [];

        if (cached) {
            out.push({
                live: false,
                cmd: cached.cmd
            });
        } else if (cmd !== "") {
            out.push({
                live: true,
                cmd: cmd
            });
        }

        for (const h of root.history) {
            if (cached && h.cmd === cached.cmd)
                continue;

            if (cmd !== "" && !h.cmd.toLowerCase().includes(cmd.toLowerCase()))
                continue;
            out.push({
                live: false,
                cmd: h.cmd
            });
        }

        return out;
    }

    function row(item) {
        return {
            thumb: "",
            glyph: item.live ? "terminal" : "history",
            title: item.cmd,
            comment: item.live ? qsTr("Run command") : qsTr("Command history")
        };
    }

    function activate(item) {
        runCommand(item.cmd);
    }

    placeholder: qsTr("run...")
    icon: "terminal"
    customSubmit: true

    emptyIcon: "send"
    emptyText: qsTr("Run a command")
    notFoundIcon: "send"
    notFoundText: qsTr("Run a command")
}
