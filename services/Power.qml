pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    readonly property bool hasPowerProfile: PowerProfiles.hasPerformanceProfile
    readonly property PowerProfile profile: PowerProfiles.profile
    readonly property PerformanceDegradationReason degradation: PowerProfiles.degradationReason
    readonly property bool onBattery: UPower.onBattery
    readonly property UPowerDevice displayDevice: UPower.displayDevice
    readonly property list<UPowerDevice> devices: UPower.devices
    readonly property UPowerDevice laptopBattery: devices.find(d => d.isLaptopBattery)
    readonly property bool isLaptop: laptopBattery !== null && laptopBattery !== undefined

    function setProfile(profile: PowerProfile): void {
        switch (profile) {
        case 0:
            PowerProfiles.profile = PowerProfile.Balanced;
            break;
        case 1:
            PowerProfiles.profile = PowerProfile.Performance;
            break;
        case 2:
            PowerProfiles.profile = PowerProfile.PowerSaver;
            break;
        }
    }
}
