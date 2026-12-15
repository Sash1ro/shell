pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property int barCount: 20
    property var values: new Array(20).fill(0)
    property var activeOwners: []
    property bool _shouldRun: false

    signal frame

    function setActive(owner: string, active: bool): void {
        const wasActive = root.activeOwners.includes(owner);
        if (wasActive === active)
            return;

        const owners = root.activeOwners.filter(value => value !== owner);
        if (active)
            owners.push(owner);
        root.activeOwners = owners;

        root._shouldRun = owners.length > 0;
        if (root._shouldRun) {
            cavaProc.running = true;
        } else {
            _restartTimer.stop();
            cavaProc.running = false;
            root.values.fill(0);
            root.frame();
        }
    }

    function setBars(val: int): void {
        if (val > 0 && val !== root.barCount)
            root.barCount = val;
    }

    function start(): void {
        root._shouldRun = true;
        cavaProc.running = true;
    }

    function stop(): void {
        root._shouldRun = false;
        _restartTimer.stop();
        cavaProc.running = false;
    }

    function _restart(): void {
        _restartTimer.stop();
        root.values = new Array(root.barCount).fill(0);
        root.frame();
        cavaProc.running = false;
        if (root._shouldRun)
            _restartTimer.start();
    }

    onBarCountChanged: _restart()

    Connections {
        function onUpdated(): void {
            root._restart();
        }

        target: Cache
    }

    Timer {
        id: _restartTimer

        interval: 500
        repeat: false
        onTriggered: if (root._shouldRun)
            cavaProc.running = true
    }

    Process {
        id: cavaProc

        onRunningChanged: if (!running && root._shouldRun)
            _restartTimer.start()

        command: ["sh", "-c", "printf '[general]\\nframerate=30\\nbars=%d\\nautosens=1\\nsleep_timer=1\\n" + "[input]\\nmethod=pipewire\\nsource=auto\\n" + "[output]\\nmethod=raw\\nchannels=mono\\nraw_target=/dev/stdout\\n" + "data_format=ascii\\nascii_max_range=100\\nbar_delimiter=32\\nframe_delimiter=10\\n" + "[smoothing]\\nnoise_reduction=50\\nmonstercat=0\\nwaves=0\\n' " + root.barCount + " | exec cava -p /dev/stdin"]

        stdout: SplitParser {
            onRead: data => {
                const trimmed = data.trim();
                if (!trimmed)
                    return;
                const parts = trimmed.split(" ");
                if (parts.length < root.barCount)
                    return;
                const v = root.values;
                for (let i = 0; i < root.barCount; ++i)
                    v[i] = +parts[i] || 0;
                root.frame();
            }
        }
    }
}
