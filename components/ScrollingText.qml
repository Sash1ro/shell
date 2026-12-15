pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.components

Item {
    id: root

    property alias text: label.text
    property alias alt: label.alt
    property bool active: false
    property real speed: 135 // px/s
    property real fade: 0.04 // edge fade, fraction of width
    property real restartDelay: 1500 // pause before each restart (ms)

    readonly property real scrollDistance: Math.max(0, label.implicitWidth - width)
    readonly property bool scrolling: active && scrollDistance > 0

    implicitHeight: label.implicitHeight
    clip: true

    layer.enabled: scrolling
    layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: mask
    }

    Rectangle {
        id: mask

        anchors.fill: parent
        visible: false
        layer.enabled: root.scrolling

        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: root.fade
                color: "white"
            }
            GradientStop {
                position: 1 - root.fade
                color: "white"
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }

    SText {
        id: label

        anchors.verticalCenter: parent.verticalCenter
        maximumLineCount: 1
        elide: root.scrolling ? Text.ElideNone : Text.ElideRight
        width: root.scrolling ? implicitWidth : parent.width

        SequentialAnimation {
            running: root.scrolling
            loops: Animation.Infinite

            onStopped: {
                label.x = 0;
                label.opacity = 1;
            }

            PauseAnimation {
                duration: 250
            }
            XAnimator {
                target: label
                to: -root.scrollDistance
                duration: Math.round(root.scrollDistance / root.speed * 1000)
                easing.type: Easing.InOutQuad
            }
            PauseAnimation {
                duration: 600
            }
            OpacityAnimator {
                target: label
                to: 0
                duration: 150
            }
            ScriptAction {
                script: label.x = 0
            }
            OpacityAnimator {
                target: label
                to: 1
                duration: 200
            }
            PauseAnimation {
                duration: root.restartDelay
            }
        }
    }
}
