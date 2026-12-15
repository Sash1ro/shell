pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.animations
import qs.components
import qs.config
import qs.services

Rectangle {
    id: root

    property real padding: 3
    property bool fixedAspectRatio: !(icon !== "" && text !== "")

    property string icon: ""
    property string text: ""
    property color textColor: Colors.on_primary
    property color hoverColor: Qt.alpha(Colors.on_surface_variant, area.pressed ? 0.4 : 0.2)
    property bool noBg: false

    property real iconSize: Tokens.iconSize.normal //qmllint disable missing-property
    property real textSize: Tokens.fontSize.normal //qmllint disable missing-property
    property bool fillIcon: false

    signal click(mouse: MouseEvent)

    radius: height / 2

    color: !noBg ? Colors.primary : Colors.transparent

    implicitWidth: Utils.s(padding) * 2 + content.implicitWidth
    implicitHeight: fixedAspectRatio ? implicitWidth : Utils.s(padding) * 2 + content.implicitHeight

    Rectangle {
        anchors.fill: parent
        color: area.containsMouse ? root.hoverColor : Colors.transparent
        opacity: area.containsMouse ? 1 : 0
        radius: root.radius

        Behavior on opacity {
            Fade {}
        }

        Behavior on color {
            Tint {}
        }
    }

    Behavior on opacity {
        Fade {}
    }

    Behavior on color {
        Tint {}
    }

    Behavior on radius {
        Settle {}
    }

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: Utils.s(4)

        Loader {
            active: root.icon !== ""
            visible: active
            sourceComponent: TextIcon {
                size: root.iconSize
                text: root.icon
                color: root.textColor
                fill: root.fillIcon
            }
        }

        Loader {
            active: root.text !== ""
            visible: active
            sourceComponent: SText {
                size: root.textSize
                text: root.text
                color: root.textColor
            }
        }
    }

    SMArea {
        id: area

        anchors.fill: parent
        onClicked: mouse => root.click(mouse)
    }
}
