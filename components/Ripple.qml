pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.services

Item {
    id: root

    property color rippleColor: Colors.on_surface_variant
    property real rippleAlpha: 0.16
    property real radius: parent ? (parent.radius ?? 0) : 0 //qmllint disable missing-property
    property bool centered: false
    property int inDuration: 280
    property int outDuration: 200

    readonly property bool isCircle: Math.abs(width - height) < 1 && radius >= (width / 2) - 0.5

    function trigger(x = width / 2, y = height / 2): void {
        rippleOut.stop();
        circle.centerX = (centered || isCircle) ? width / 2 : x;
        circle.centerY = (centered || isCircle) ? height / 2 : y;
        circle.width = 0;
        circle.opacity = 0;
        rippleIn.start();
    }

    function release(): void {
        rippleIn.stop();
        rippleOut.start();
    }

    anchors.fill: parent

    Item {
        id: rippleLayer

        anchors.fill: parent
        visible: root.isCircle
        layer.enabled: !root.isCircle

        Rectangle {
            id: circle

            property real centerX: root.width / 2
            property real centerY: root.height / 2
            readonly property real maxRadius: root.isCircle ? root.width / 2 : Math.hypot(Math.max(centerX, root.width - centerX), Math.max(centerY, root.height - centerY))

            x: centerX - width / 2
            y: centerY - height / 2
            width: 0
            height: width
            radius: width / 2
            color: root.rippleColor
            layer.enabled: !root.isCircle
            opacity: 0

            ParallelAnimation {
                id: rippleIn

                NumberAnimation {
                    target: circle
                    property: "width"
                    to: circle.maxRadius * 2
                    duration: root.inDuration
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: circle
                    property: "opacity"
                    to: root.rippleAlpha
                    duration: 120
                    easing.type: Easing.OutQuad
                }
            }

            SequentialAnimation {
                id: rippleOut

                NumberAnimation {
                    target: circle
                    property: "width"
                    to: circle.maxRadius * 2
                    duration: 150
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: circle
                    property: "opacity"
                    to: 0
                    duration: root.outDuration
                    easing.type: Easing.OutQuad
                }
            }
        }
    }

    Rectangle {
        id: maskShape

        anchors.fill: parent
        radius: root.radius
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: rippleLayer
        maskEnabled: true
        maskSource: maskShape
        visible: !root.isCircle && circle.opacity > 0
    }
}
