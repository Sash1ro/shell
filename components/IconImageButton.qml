pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets

import qs.config
import qs.services
import qs.components
import qs.animations

Rectangle {
    id: root

    property real iconSize: Utils.s(Tokens.iconSize.huge) //qmllint disable missing-property
    property string icon: ""
    property color rippleColor: Colors.on_surface_variant
    property real pressedRatio: 0.94

    property real hoverAlpha: 0
    color: Qt.alpha(rippleColor, marea.containsMouse ? hoverAlpha : 0.0)
    radius: height / 2
    implicitWidth: iconItem.implicitWidth + Utils.s(4)
    implicitHeight: iconItem.implicitHeight + Utils.s(4)

    signal leftClicked(MouseEvent mouse)
    signal rightClicked(MouseEvent mouse)
    signal middleClicked(MouseEvent mouse)
    signal wheelUp(WheelEvent wheel)
    signal wheelDown(WheelEvent wheel)

    IconImage {
        id: iconItem
        anchors.centerIn: parent
        source: root.icon
        implicitSize: root.iconSize
        scale: marea.pressed ? 1 * root.pressedRatio : 1

        Behavior on scale {
            Settle {
                duration: Motion.outMs
            }
        }
    }

    Ripple {
        id: ripple
        rippleColor: root.rippleColor
    }

    SMArea {
        id: marea
        anchors.fill: parent

        onLeftClicked: m => root.leftClicked(m)
        onRightClicked: m => root.rightClicked(m)
        onMiddleClicked: m => root.middleClicked(m)
        onWheelUp: m => root.wheelUp(m)
        onWheelDown: m => root.wheelDown(m)

        onPressed: mouse => ripple.trigger(mouse.x, mouse.y)
        onReleased: ripple.release()
        onCanceled: ripple.release()
    }

    Behavior on color {
        Tint {}
    }
}
