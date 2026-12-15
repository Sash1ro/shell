pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components
import qs.enums
import qs.animations
import qs.config

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Math.ceil(row.implicitHeight)
    implicitWidth: Math.ceil(row.implicitWidth)

    Row {
        id: row

        Layout.alignment: Qt.AlignCenter
        spacing: Tokens.spacing.small //qmllint disable missing-property

        SText {
            id: date

            text: Time.date
            anchors.verticalCenter: parent.verticalCenter
            alt: true
        }

        SText {
            id: time

            text: Time.time
            anchors.verticalCenter: parent.verticalCenter
            color: Colors.on_surface
        }
    }

    SMArea {
        onLeftClicked: PopupService.toggle(PopupId.Calendar, root, root.targetScreen)
    }
}
