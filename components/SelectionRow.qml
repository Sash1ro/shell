import QtQuick
import QtQuick.Layouts
import qs.animations
import qs.components
import qs.config
import qs.services

Item {
    id: root

    required property int index

    default property alias content: contentRow.data
    property alias spacing: contentRow.spacing

    readonly property var view: ListView.view
    readonly property bool current: ListView.isCurrentItem
    readonly property bool hovered: area.containsMouse
    readonly property int pad: view ? view.rowPadding : 0
    readonly property int inset: view ? view.indicatorInset : 0

    width: view ? view.width : 0
    height: view ? view.rowHeight : 0
    z: 1

    Rectangle {
        anchors.fill: parent
        radius: Utils.s(Tokens.radius.medium)
        color: Qt.alpha(Colors.on_surface_variant, 0.12)
        opacity: root.current || root.hovered ? 1 : 0

        Behavior on opacity {
            Fade {}
        }
    }

    RowLayout {
        id: contentRow

        anchors.fill: parent
        anchors.leftMargin: root.pad + root.inset
        anchors.rightMargin: root.pad
        anchors.topMargin: root.pad
        anchors.bottomMargin: root.pad
        spacing: Utils.s(Tokens.spacing.normal)
    }

    SMArea {
        id: area

        anchors.fill: parent
        onLeftClicked: {
            root.view.currentIndex = root.index;
            root.view.activated(root.index);
        }
        onWheelUp: root.view.scrollBy(-1)
        onWheelDown: root.view.scrollBy(1)
    }
}
