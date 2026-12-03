import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.animations
import qs.services

Slider {
    id: root

    property color highlightColor: Colors.primary
    property color trackColor: Qt.alpha(Colors.on_surface_variant, 0.5)
    property color handleColor: Colors.primary
    property color handleBorderColor: Colors.surface
    property real trackHeight: Utils.s(5)
    property real trackRadius: Utils.s(3)
    property real handleSize: Utils.s(13)
    property real handleGap: 0
    readonly property real maxScale: 1.2
    readonly property real handleRadius: (handleSize * maxScale) / 2
    readonly property real usableWidth: Math.max(0, width - (handleRadius * 2))

    implicitHeight: Math.max(trackHeight, handleSize * maxScale)
    Layout.fillWidth: true
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0
    from: 0
    to: 1

    HoverHandler {
        cursorShape: root.pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor
    }

    Behavior on value {
        enabled: !root.pressed && !Media.seeking

        Glide {
        }

    }

    Behavior on trackHeight {
        Resize {
        }

    }

    background: Item {
        x: 0
        y: (parent.height - height) / 2
        width: parent.width
        height: root.trackHeight

        Rectangle {
            anchors.left: parent.left
            height: parent.height
            width: Math.max(0, root.handleRadius + (root.visualPosition * root.usableWidth) - (root.handleSize / 2) - root.handleGap)
            color: root.highlightColor
            visible: root.value > 0
            topLeftRadius: root.trackRadius
            bottomLeftRadius: root.trackRadius
        }

        Rectangle {
            anchors.right: parent.right
            height: parent.height
            width: Math.max(0, root.handleRadius + ((1 - root.visualPosition) * root.usableWidth) - (root.handleSize / 2) - root.handleGap)
            color: root.trackColor
            visible: root.value < 1
            topRightRadius: root.trackRadius
            bottomRightRadius: root.trackRadius
        }

    }

    handle: Rectangle {
        id: handleItem

        implicitWidth: root.handleSize
        implicitHeight: root.handleSize
        x: root.handleRadius + (root.visualPosition * root.usableWidth) - (width / 2)
        y: (parent.height - height) / 2
        radius: width / 2
        color: root.handleColor
        border.width: Utils.s(2)
        border.color: root.handleBorderColor
        scale: root.pressed ? root.maxScale : 1

        Behavior on scale {
            Pop {
            }

        }

    }

}
