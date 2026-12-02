pragma ComponentBehavior: Bound

import QtQuick
import qs.components

PopupContent {
    id: root
    implicitWidth: cal.width
    implicitHeight: cal.height
    clip: true

    SCalendar {
        id: cal
        anchors.centerIn: parent
    }
}
