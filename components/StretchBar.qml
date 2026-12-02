pragma ComponentBehavior: Bound

import QtQuick

import qs.animations

Rectangle {
    id: root

    property bool animated: true
    property bool movingRight: true
    property int leadMs: Motion.stretchLeadMs
    property int trailMs: Motion.stretchTrailMs

    property real leftEdge: 0
    property real rightEdge: 0

    function moveTo(l: real, r: real): void {
        movingRight = (l + r) > (leftEdge + rightEdge);
        leftEdge = l;
        rightEdge = r;
    }

    x: leftEdge
    width: Math.max(rightEdge - leftEdge, height)
    radius: height / 2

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
}
