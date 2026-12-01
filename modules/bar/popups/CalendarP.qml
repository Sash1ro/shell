pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.config
import qs.services
import qs.components
import qs.animations

Item {
    id: root
    implicitWidth: cal.width
    implicitHeight: cal.height
    clip: true

    SCalendar {
        id: cal
        anchors.centerIn: parent
    }
}
