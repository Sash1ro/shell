pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    property bool hasPowerProfile: PowerProfiles.hasPerformanceProfile
    property PowerProfile profile: PowerProfiles.profile

    function setProfile(profile : PowerProfile) : void {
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
