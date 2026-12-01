pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

import qs.services

Singleton {
    id: root

    property int barCount: 20
    property var values: new Array(20).fill(0)
    signal frame
    signal init

    Component.onCompleted: start()
    onBarCountChanged: _restart()

    function setBars(val: int): void {
        if (val !== root.barCount) root.barCount = val
    }

    function start(): void {
        root._shouldRun = true
        cavaProc.running = true
    }

    function stop(): void {
        root._shouldRun = false
        _restartTimer.stop()
        cavaProc.running = false
    }

    property bool _shouldRun: false

    function _restart(): void {
        _restartTimer.stop()
        root.values = new Array(root.barCount).fill(0)
        cavaProc.running = false
        if (root._shouldRun) _restartTimer.start()
    }

    Connections {
        target : Cache
        function onUpdated() {
            root._restart()
        }
    }

    Timer {
        id: _restartTimer
        interval: 500
        repeat: false
        onTriggered: if (root._shouldRun) cavaProc.running = true
    }

    Process {
        id: cavaProc
        onRunningChanged: if (!running && root._shouldRun) _restartTimer.start()
        command: [
            "sh",
            "-c",
            "cat > /tmp/quickshell-cava.conf <<'EOF'\n" +
            "[general]\n" +
            "framerate=30\n" +
            "bars=" + root.barCount + "\n" +
            "autosens=1\n" +
            "sleep_timer=1\n" +
            "\n" +
            "[input]\n" +
            "method=pipewire\n" +
            "source=auto\n" +
            "\n" +
            "[output]\n" +
            "method=raw\n" +
            "channels=mono\n" +
            "raw_target=/dev/stdout\n" +
            "data_format=ascii\n" +
            "ascii_max_range=100\n" +
            "bar_delimiter=32\n" +
            "frame_delimiter=10\n" +
            "\n" +
            "[smoothing]\n" +
            "noise_reduction=50\n" +
            "monstercat=0\n" +
            "waves=0\n" +
            "EOF\n" +
            "cava -p /tmp/quickshell-cava.conf"
        ]
        stdout: SplitParser {
            onRead: data => {
                const trimmed = data.trim()
                if (!trimmed) return
                const parts = trimmed.split(" ")
                if (parts.length < root.barCount) return
                const v = root.values
                for (let i = 0; i < root.barCount; i++)
                    v[i] = +parts[i] || 0
                root.valuesChanged()
                root.frame()
            }
        }
    }
}