pragma ComponentBehavior: Bound
import QtQuick

import qs.services

Item {
    id: root

    required property int length
    required property int current

    visible: length > 1

    property color lineColor: Colors.on_surface_variant
    property color currentlineColor: Colors.primary

    property real itemWidth: Utils.s(14)
    property real barWidth: Utils.s(14)
    property real itemHeight: Utils.s(3)
    property real barHeight: itemHeight
    property real spacing: Utils.s(6)

    signal clicked(int index)

    implicitWidth: row.implicitWidth
    implicitHeight: visible ? itemHeight : 0

    function retarget(animate: bool) {
        const it = rep.itemAt(current);
        if (!it)
            return;

        line.animated = animate;
        line.moveTo(it.x, it.x + it.width);
        line.animated = true;
    }

    onCurrentChanged: retarget(true)
    onLengthChanged: Qt.callLater(() => root.retarget(false))
    Component.onCompleted: Qt.callLater(() => root.retarget(false))

    Row {
        id: row
        spacing: root.spacing

        onImplicitWidthChanged: Qt.callLater(() => root.retarget(false))

        Repeater {
            id: rep
            model: root.length

            Item {
                id: dot
                height: root.barHeight
                width: root.barWidth
                required property int index
                Rectangle {
                    anchors.centerIn: parent
                    width: root.itemWidth
                    height: root.itemHeight
                    radius: height / 2
                    color: root.lineColor
                    opacity: 0.45

                    SMArea {
                        anchors.fill: parent
                        anchors.margins: -Utils.s(6)
                        onClicked: root.clicked(dot.index)
                    }
                }
            }
        }
    }

    StretchBar {
        id: line
        y: 0
        height: root.barHeight
        width: root.barWidth
        color: root.currentlineColor
        visible: root.length > 0 && root.current >= 0
    }
}
