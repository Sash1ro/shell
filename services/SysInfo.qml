import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    // CPU
    property int cpuUsage: 0
    property int cpuTemp: 0
    property int cpuCores: 0
    property string cpuGovernor: ""
    // Memory
    property int memTotalMb: 0
    property int memUsedMb: 0
    property int memUsedPercent: 0
    property int swapTotalMb: 0
    property int swapUsedMb: 0
    property int swapPercent: 0
    // System
    property string hostname: ""
    property string username: ""
    property string kernel: ""
    property string osName: ""
    property string uptime: ""
    property int uptimeSecs: 0
    // Disk — array of {mount, total_gb, used_gb, free_gb, used_percent}
    property var disks: []
    // Root partition shorthand
    readonly property var rootDisk: disks.find((d) => {
        return d.mount === "/";
    }) ?? null
    // Network
    property string netIface: ""
    property string netIp: ""
    property real netDownKbps: 0
    property real netUpKbps: 0
    // Battery
    property bool batPresent: false
    property int batPercent: 0
    property string batStatus: ""
    property bool batCharging: false
    property string batTimeLeft: ""
    // GPU
    property string gpuVendor: ""
    property int gpuUsage: 0
    property int gpuTemp: 0
    property int gpuVramUsedMb: 0
    property int gpuVramTotalMb: 0
    property int gpuVramPercent: 0
    readonly property string netDownStr: _fmtKbps(netDownKbps)
    readonly property string netUpStr: _fmtKbps(netUpKbps)

    function init() {
        Logger.info("Services", "Sysinfo initialized");
    }

    function _fmtKbps(kbps) {
        if (kbps < 1)
            return "0 B/s";

        if (kbps < 1024)
            return Math.round(kbps) + " KB/s";

        if (kbps < 1.04858e+06)
            return (kbps / 1024).toFixed(1) + " MB/s";

        return (kbps / 1.04858e+06).toFixed(2) + " GB/s";
    }

    Process {
        id: monProc

        command: ["python3", Quickshell.shellPath("scripts/sysmon.py")]
        running: true
        onRunningChanged: {
            if (!running) {
                running = true;
            }
        }

        stdout: SplitParser {
            onRead: (line) => {
                if (!line.trim())
                    return ;

                try {
                    const d = JSON.parse(line);
                    // CPU
                    if (d.cpu) {
                        root.cpuUsage = d.cpu.usage ?? root.cpuUsage;
                        root.cpuTemp = d.cpu.temperature ?? root.cpuTemp;
                        root.cpuCores = d.cpu.cores ?? root.cpuCores;
                        root.cpuGovernor = d.cpu.governor ?? root.cpuGovernor;
                    }
                    // Memory
                    if (d.mem) {
                        root.memTotalMb = d.mem.total_mb ?? root.memTotalMb;
                        root.memUsedMb = d.mem.used_mb ?? root.memUsedMb;
                        root.memUsedPercent = d.mem.used_percent ?? root.memUsedPercent;
                        root.swapTotalMb = d.mem.swap_total_mb ?? root.swapTotalMb;
                        root.swapUsedMb = d.mem.swap_used_mb ?? root.swapUsedMb;
                        root.swapPercent = d.mem.swap_percent ?? root.swapPercent;
                    }
                    // System
                    if (d.sys) {
                        root.hostname = d.sys.hostname ?? root.hostname;
                        root.username = d.sys.username ?? root.username;
                        root.kernel = d.sys.kernel ?? root.kernel;
                        root.osName = d.sys.os ?? root.osName;
                        root.uptime = d.sys.uptime ?? root.uptime;
                        root.uptimeSecs = d.sys.uptime_seconds ?? root.uptimeSecs;
                    }
                    // Disk
                    if (d.disk)
                        root.disks = d.disk;

                    // Network
                    if (d.net) {
                        root.netIface = d.net.iface ?? root.netIface;
                        root.netIp = d.net.ip ?? root.netIp;
                        root.netDownKbps = d.net.download_kbps ?? root.netDownKbps;
                        root.netUpKbps = d.net.upload_kbps ?? root.netUpKbps;
                    }
                    // Battery
                    if (d.battery) {
                        root.batPresent = d.battery.present ?? root.batPresent;
                        root.batPercent = d.battery.percentage ?? root.batPercent;
                        root.batStatus = d.battery.status ?? root.batStatus;
                        root.batCharging = d.battery.is_charging ?? root.batCharging;
                        root.batTimeLeft = d.battery.time_left ?? root.batTimeLeft;
                    }
                    // GPU
                    if (d.gpu) {
                        root.gpuVendor = d.gpu.vendor ?? root.gpuVendor;
                        root.gpuUsage = d.gpu.usage ?? root.gpuUsage;
                        root.gpuTemp = d.gpu.temperature ?? root.gpuTemp;
                        root.gpuVramUsedMb = d.gpu.vram_used_mb ?? root.gpuVramUsedMb;
                        root.gpuVramTotalMb = d.gpu.vram_total_mb ?? root.gpuVramTotalMb;
                        root.gpuVramPercent = d.gpu.vram_percent ?? root.gpuVramPercent;
                    }
                } catch (e) {
                    console.error("[SystemStats] JSON parse error:", e, "| line:", line);
                }
            }
        }

    }

}
