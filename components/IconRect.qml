pragma ComponentBehavior: Bound
import QtQuick

import qs.config
import qs.animations
import qs.services

Rectangle {
    id: root

    property real iconSize: Tokens.iconSize.semiBig //qmllint disable missing-property
    property bool fill: false
    property string icon: "ads_click"

    color: Colors.primary
    radius: height / 2
    implicitWidth: Utils.s(iconSize) + Utils.s(2)
    implicitHeight: Utils.s(iconSize) + Utils.s(2)

    TextIcon {
        id: iconItem
        anchors.centerIn: parent
        fill: root.fill ? 1 : 0
        text: root.icon
        color: Colors.on_primary
        size: root.iconSize

        Behavior on size {
            Settle {
                duration: Motion.outMs
            }
        }
    }

    Behavior on color {
        Tint {}
    }
}
