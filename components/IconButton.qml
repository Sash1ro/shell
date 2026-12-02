pragma ComponentBehavior: Bound
import QtQuick

import qs.config
import qs.animations
import qs.services

Rectangle {
    id: root

    property real iconSize: Tokens.iconSize.big //qmllint disable missing-property
    property bool fill: false
    property string icon: "ads_click"
    property real pressedRatio: 0.94

    property color rippleColor: Colors.on_surface_variant
    property real hoverAlpha: 0

    color: Qt.alpha(rippleColor, marea.containsMouse ? hoverAlpha : 0.0)
    radius: height / 2

    implicitWidth: Utils.s(iconSize) + Utils.s(2)
    implicitHeight: Utils.s(iconSize) + Utils.s(2)

    signal leftClicked
    signal rightClicked
    signal middleClicked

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

        onLeftClicked: root.leftClicked()
        onRightClicked: root.rightClicked()
        onMiddleClicked: root.middleClicked()
    }

    Behavior on color {
        Tint {}
    }
}
