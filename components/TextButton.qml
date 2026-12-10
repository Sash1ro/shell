pragma ComponentBehavior: Bound
import QtQuick

import qs.config
import qs.animations
import qs.services

Rectangle {
    id: root

    property real fontSize: Tokens.fontSize.normal //qmllint disable missing-property
    property real fontWeight: 450
    property color textColor: Colors.surface
    property string text: ""
    property real pressedRatio: 0.94

    property color rippleColor: Colors.on_surface_variant
    property real hoverAlpha: 0

    color: Qt.alpha(rippleColor, marea.containsMouse ? hoverAlpha : 0.0)
    radius: height / 2

    implicitWidth: iconItem.implicitWidth + Utils.s(fontSize) // horizontal padding
    implicitHeight: iconItem.implicitHeight + Utils.s(8)

    signal leftClicked
    signal rightClicked
    signal middleClicked

    Ripple {
        id: ripple
        rippleColor: root.rippleColor
    }

    SText {
        id: iconItem
        anchors.centerIn: parent
        text: root.text
        font.weight: root.fontWeight
        color: root.textColor
        size: marea.pressed ? root.fontSize * root.pressedRatio : root.fontSize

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
