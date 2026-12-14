pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.components
import qs.animations
import qs.config

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Math.ceil(icon.implicitHeight)
    implicitWidth: Math.ceil(icon.implicitWidth)

    IconButton {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        iconSize: Tokens.iconSize.normal
        icon: Audio.getVolumeIcon()

        onWheelUp: d => Audio.volumeUp(d)
        onWheelDown: d => Audio.volumeDown(d)
        onMiddleClicked: Audio.toggleMute()
    }
}
