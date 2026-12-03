pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.components
import qs.animations
import qs.config

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Math.ceil(area.implicitHeight)
    implicitWidth: Math.ceil(area.implicitWidth)

    SMArea {
        id: mouseArea
        onWheelUp: d => Audio.volumeUp(d)
        onWheelDown: d => Audio.volumeDown(d)
        onMiddleClicked: Audio.toggleMute()
    }

    Row {
        id: area
        spacing: Utils.s(Tokens.spacing.verySmall) //qmllint disable missing-property

        IconButton {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            iconSize: Tokens.iconSize.semiBig
            icon: Audio.getVolumeIcon()
        }

        SText {
            id: perc
            visible: opacity > 0
            scale: mouseArea.containsMouse ? 1 : 0.5
            opacity: mouseArea.containsMouse ? 1 : 0
            anchors.verticalCenter: parent.verticalCenter
            text: Math.floor(Audio.volume * 100) + "%"
            alt: true

            Behavior on opacity {
                Fade {}
            }

            Behavior on scale {
                Pop {}
            }
        }
    }

    Behavior on implicitWidth {
        Settle {}
    }
}
