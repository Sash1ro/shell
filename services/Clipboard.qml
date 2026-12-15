pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property string service: "cliphist"
    readonly property string serviceCat: "CLIPBOARD"
    readonly property string imageDir: Quickshell.cachePath("cliphist-images")
    property int maxImages: 30

    // [{ id, text, isImage, image }]
    property var history: []
    property var _buffer: []
    property var _ready: ({})
    property bool _dirty: false

    signal init

    function parseClipLine(line: string): var {
        const m = line.match(/^(\d+)(?:\t| {3})([\s\S]*)$/);
        return m ? {
            id: m[1],
            item: m[2]
        } : null;
    }

    function imageUrl(id: string): string {
        return "file://" + imageDir + "/" + id;
    }

    function refresh(): void {
        if (cliphist.running) {
            _dirty = true;
            return;
        }
        _buffer = [];
        cliphist.running = true;
    }

    function copy(id: string): void {
        Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", id]);
    }

    function wipe(): void {
        Quickshell.execDetached(["sh", "-c", 'cliphist wipe']);
    }

    function _prune(): void {
        if (pruner.running)
            return;

        const keep = history.filter(e => e.isImage).slice(0, maxImages).map(e => e.id);

        const ready = {};
        for (const id of keep)
            if (_ready[id])
                ready[id] = true;
        _ready = ready;

        pruner.keep = keep;
        pruner.running = true;
    }

    function _decodeMissingImages(): void {
        if (imageDecoder.running)
            return;
        const ids = history.filter(e => e.isImage).slice(0, maxImages).map(e => e.id).filter(id => !_ready[id]);
        if (ids.length === 0)
            return;
        imageDecoder.ids = ids;
        imageDecoder.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: cliphist

        command: [root.service, "list"]

        stdout: SplitParser {
            onRead: line => {
                if (line === "")
                    return;
                const p = root.parseClipLine(line);
                if (!p) {
                    Logger.warn(root.serviceCat, "Unparsed line:", line);
                    return;
                }
                const isImage = p.item.startsWith("[[ binary data");
                root._buffer.push({
                    id: p.id,
                    text: p.item,
                    isImage: isImage,
                    image: isImage && root._ready[p.id] ? root.imageUrl(p.id) : ""
                });
            }
        }

        stderr: SplitParser {
            onRead: line => {
                if (line !== "")
                    Logger.error(root.serviceCat, line);
            }
        }

        onExited: (code, status) => {
            if (code !== 0) {
                Logger.error(root.serviceCat, `${root.service} exited with code : ${code} :`, status);
            } else {
                root.history = root._buffer;
                root._buffer = [];
                Logger.info(root.serviceCat, `Clipboard history retrieved (${root.history.length} items)`);
                root._prune();
                root._decodeMissingImages();
            }

            if (root._dirty) {
                root._dirty = false;
                root.refresh();
            }
        }
    }

    Process {
        id: imageDecoder

        property var ids: []

        command: ["sh", "-c", 'dir="$1"; shift; mkdir -p "$dir"; ' + 'for id in "$@"; do ' + '  [ -s "$dir/$id" ] || cliphist decode "$id" > "$dir/$id" || rm -f "$dir/$id"; ' + 'done', "sh", root.imageDir].concat(ids)

        onExited: (code, status) => {
            if (code !== 0) {
                Logger.error(root.serviceCat, "Image decode failed, code:", code);
                return;
            }

            const ready = Object.assign({}, root._ready);
            for (const id of ids)
                ready[id] = true;
            root._ready = ready;

            root.history = root.history.map(e => e.isImage && ready[e.id] && e.image === "" ? Object.assign({}, e, {
                    image: root.imageUrl(e.id)
                }) : e);
        }
    }

    Process {
        id: pruner

        property var keep: []

        command: ["sh", "-c", 'dir="$1"; shift; [ -d "$dir" ] || exit 0; ' + 'for f in "$dir"/*; do ' + '  [ -e "$f" ] || continue; ' + '  id=${f##*/}; ' + '  case " $* " in *" $id "*) ;; *) rm -f "$f";; esac; ' + 'done', "sh", root.imageDir].concat(keep)
    }

    Process {
        id: watcher

        running: true
        command: ["wl-paste", "--watch", "echo", "changed"]
        stdout: SplitParser {
            onRead: debounce.restart()
        }
        onExited: restartTimer.start()
    }

    Timer {
        id: debounce

        interval: 200
        onTriggered: root.refresh()
    }

    Timer {
        id: restartTimer

        interval: 2000
        onTriggered: watcher.running = true
    }
}
