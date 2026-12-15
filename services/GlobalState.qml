pragma Singleton

import QtQuick
import Quickshell
import qs.enums

PersistentProperties {
    id: root

    property bool ready: false
    property int barPosition: BarPosition.Top
    property bool settings: false
}
