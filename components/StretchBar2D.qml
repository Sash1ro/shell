pragma ComponentBehavior: Bound

import QtQuick

import qs.animations

Rectangle {
    id: root

    property bool animated: true
    property bool movingRight: true
    property bool movingDown: true
    property int leadMs: Motion.stretchLeadMs
    property int trailMs: Motion.stretchTrailMs

    property real leftEdge: 0
    property real rightEdge: 0
    property real topEdge: 0
    property real bottomEdge: 0

    function moveTo(l: real, t: real, r: real, b: real): void {
        movingRight = (l + r) > (leftEdge + rightEdge);
        movingDown = (t + b) > (topEdge + bottomEdge);
        leftEdge = l;
        rightEdge = r;
        topEdge = t;
        bottomEdge = b;
    }

    function snapTo(l: real, t: real, r: real, b: real): void {
        const was = animated;
        animated = false;
        leftEdge = l;
        rightEdge = r;
        topEdge = t;
        bottomEdge = b;
        animated = was;
    }

    x: leftEdge
    y: topEdge
    width: Math.max(rightEdge - leftEdge, 0)
    height: Math.max(bottomEdge - topEdge, 0)
    radius: Math.min(width, height) / 2

    Behavior on leftEdge {
        enabled: root.animated
        NumberAnimation {
            duration: root.movingRight ? root.trailMs : root.leadMs
            easing.type: Easing.OutCubic
        }
    }
    Behavior on rightEdge {
        enabled: root.animated
        NumberAnimation {
            duration: root.movingRight ? root.leadMs : root.trailMs
            easing.type: Easing.OutCubic
        }
    }
    Behavior on topEdge {
        enabled: root.animated
        NumberAnimation {
            duration: root.movingDown ? root.trailMs : root.leadMs
            easing.type: Easing.OutCubic
        }
    }
    Behavior on bottomEdge {
        enabled: root.animated
        NumberAnimation {
            duration: root.movingDown ? root.leadMs : root.trailMs
            easing.type: Easing.OutCubic
        }
    }
}
