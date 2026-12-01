pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components
import qs.animations
import qs.config

BarWidget {
    id: root

    implicitHeight: Math.ceil(layout.implicitHeight)
    implicitWidth: Math.ceil(layout.implicitWidth)

    readonly property list<SystemTrayItem> trays : App.trays

    Row {
        id: layout
        spacing: Utils.s(5)
    }

    Behavior on implicitWidth {
        Glide {}
    }
}
