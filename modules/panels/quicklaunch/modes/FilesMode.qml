import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.enums
import qs.services
import ".."

LauncherMode {
    id: root

    property string query: ""
    property var results: []
    property var _buffer: []
    property bool sub: false

    readonly property string homeDir: Quickshell.env("HOME") ?? ""

    readonly property Timer searchTimer: Timer {
        interval: 80
        onTriggered: {
            const trimmed = root.query.trim();
            if (trimmed === "")
                return;
            root.searchProc.running = false;
            root.searchProc.command = ["sh", "-c", "fd --type f --hidden --max-depth 7 --exclude /proc --exclude /sys --exclude /dev --exclude /run --exclude /tmp --exclude /var/cache --exclude /var/lib --exclude .git --exclude .cache --exclude .local/share --exclude node_modules --color never . / | fzf --filter=\"$1\" | head -n 80", "--", trimmed];
            root.searchProc.running = true;
        }
    }

    readonly property Process searchProc: Process {
        stdout: SplitParser {
            onRead: data => {
                const line = String(data).trim();
                if (line.length > 0)
                    root._buffer.push(line);
            }
        }

        onStarted: root._buffer = []

        onExited: (code, status) => {
            root.results = root._buffer.slice();
            root.loading = false;
        }
    }

    function glyphFor(name) {
        const lower = name.toLowerCase();
        if (lower === "dockerfile" || lower === "makefile" || lower === "cmakelists.txt")
            return "build";
        if (lower === "license" || lower === "licence")
            return "gavel";
        if (lower.startsWith(".env"))
            return "key";
        if (lower.startsWith(".git"))
            return "commit";

        const dot = lower.lastIndexOf(".");
        if (dot <= 0)
            return "description";

        const ext = lower.slice(dot + 1);
        return Icons.extIcons[ext] ?? "description";
    }

    function accepts(kind, query) {
        const sub = (kind === LauncherType.Runner && query.startsWith("!"));
        root.sub = sub;
        return kind === LauncherType.Files || sub;
    }

    function items(q) {
        let next = q ?? "";
        if (root.sub && q.startsWith("!"))
            next = q.slice(1).trim();
        if (query !== next)
            Qt.callLater(() => {
                root.query = next;
            });
        return next.trim() === "" ? [] : results;
    }

    function row(item) {
        const path = typeof item === "string" ? item : "";
        const displayPath = (homeDir !== "" && path.startsWith(homeDir)) ? "~" + path.slice(homeDir.length) : path;
        const slash = displayPath.lastIndexOf("/");
        const name = slash >= 0 ? displayPath.slice(slash + 1) : displayPath;
        const dir = slash > 0 ? displayPath.slice(0, slash) : "/";

        return {
            thumb: Utils.isImage(path) ? path : "",
            glyph: Utils.isImage(path) ? null : glyphFor(name),
            title: name,
            comment: dir
        };
    }

    function activate(item) {
        const path = typeof item === "string" ? item : "";
        if (path !== "")
            Quickshell.execDetached(["xdg-open", path]);
    }

    onQueryChanged: {
        const trimmed = query.trim();
        if (trimmed === "") {
            loading = false;
            searchTimer.stop();
            searchProc.running = false;
            _buffer = [];
            results = [];
        } else {
            loading = true;
            results = [];
            searchTimer.restart();
        }
    }

    placeholder: qsTr("Find files...")
    icon: "folder_open"
    emptyIcon: "folder"
    emptyText: qsTr("Type to search files")
    notFoundIcon: query.trim() === "" ? "folder" : "search_off"
    notFoundText: query.trim() === "" ? qsTr("Type to search files") : qsTr("No files found")
}
