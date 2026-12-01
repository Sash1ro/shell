pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root
    readonly property list<NetworkDevice> devices: Networking.devices?.values
    readonly property list<WifiDevice> wifiDevices: devices.filter(d => d.type === DeviceType.Wifi)
    readonly property list<WiredDevice> wiredDevices: devices.filter(d => d.type === DeviceType.Wired)

    readonly property WiredDevice currentWiredDevice: wiredDevices.find(d => isConnected(d)) ?? null
    readonly property Network currentWiredNetwork: currentWiredDevice?.network ?? null //qmllint disable unresolved-type
    readonly property bool wiredConnected: wiredDevices.some(d => isConnected(d))

    readonly property bool wifiEnabled: Networking?.wifiEnabled
    readonly property bool wifiConnected: wifiDevices.some(d => isConnected(d))

    function init() {
        Logger.info("Services", "Network initialized");
    }

    function isConnected(device: NetworkDevice): bool {
        return device && device.state && device.state === ConnectionState.Connected;
    }
    function isDisconnected(device: NetworkDevice): bool {
        return device && device.state && device.state === ConnectionState.Disconnected;
    }
    function isConnecting(device: NetworkDevice): bool {
        return device && device.state && device.state === ConnectionState.Connecting;
    }
    function isDisconnecting(device: NetworkDevice): bool {
        return device && device.state && device.state === ConnectionState.Disconnecting;
    }

    function getInternetIcon() {
        const offIcon = "signal_wifi_off";
        if (wiredConnected)
            return "settings_ethernet";
        if (!wifiEnabled || !wiredDevices.length > 0 || !wifiDevices.length > 0)
            return offIcon;
        if (wifiConnected) {}
        return offIcon;
    }
}
