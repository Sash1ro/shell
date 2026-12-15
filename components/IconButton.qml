pragma ComponentBehavior: Bound

import QtQuick
import qs.animations
import qs.config
import qs.services

Rectangle {
    id: root

    property real iconSize: Tokens.iconSize.big //qmllint disable missing-property
    property bool fill: false
    property string icon: "ads_click"
    property real pressedRatio: 0.94

    property color rippleColor: Colors.on_surface_variant
    property real hoverAlpha: 0.1

    signal leftClicked(MouseEvent mouse)
    signal rightClicked(MouseEvent mouse)
    signal middleClicked(MouseEvent mouse)
    signal wheelUp(WheelEvent wheel)
    signal wheelDown(WheelEvent wheel)

    color: Colors.transparent
    radius: height / 2

    implicitWidth: Utils.s(iconSize) + Utils.s(2)
    implicitHeight: Utils.s(iconSize) + Utils.s(2)

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(root.rippleColor, marea.containsMouse ? root.hoverAlpha : 0.0)
        radius: height / 2

        Behavior on color {
            Tint {}
        }
    }

    Ripple {
        id: ripple

        rippleColor: root.rippleColor
    }

    TextIcon {
        id: iconItem

        anchors.centerIn: parent
        fill: root.fill ? 1 : 0
        text: root.icon

        size: marea.pressed ? root.iconSize * root.pressedRatio : root.iconSize

        Behavior on size {
            Settle {
                duration: Motion.outMs
            }
        }
    }

    SMArea {
        id: marea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onPressed: mouse => ripple.trigger(mouse.x, mouse.y)
        onReleased: ripple.release()
        onCanceled: ripple.release()

        onLeftClicked: m => root.leftClicked(m)
        onRightClicked: m => root.rightClicked(m)
        onMiddleClicked: m => root.middleClicked(m)
        onWheelUp: m => root.wheelUp(m)
        onWheelDown: m => root.wheelDown(m)
    }

    Behavior on color {
        Tint {}
    }
}
