pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.services

PopupContent {
    id: root

    padding: Utils.s(Tokens.spacing.medium) //qmllint disable missing-property
    implicitWidth: cal.width
    implicitHeight: cal.height
    clip: true

    SCalendar {
        id: cal

        anchors.centerIn: parent
    }
}
