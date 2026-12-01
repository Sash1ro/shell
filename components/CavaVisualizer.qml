pragma ComponentBehavior: Bound

import QtQuick
import qs.services

Item {
    id: root

    property real multiplier: 1.0
    property real spacing: 2
    property string position: "bottom"
    property real barWidth: 3

    readonly property int barCount: Math.floor((width + spacing) / (barWidth + spacing))
    readonly property real totalWidth: barCount * (barWidth + spacing) - spacing
    readonly property real startX: (width - totalWidth) / 2

    implicitWidth: 80
    implicitHeight: 32

    onBarCountChanged: {
        if (barCount > 0)
            Cava.setBars(barCount);
    }

    Component.onCompleted: {
        if (barCount > 0)
            Cava.setBars(barCount);
    }

    Repeater {
        id: bars

        model: root.barCount

        Rectangle {
            id: bar

            required property int index

            width: root.barWidth
            radius: width / 2

            color: Colors.primary

            x: root.startX + index * (root.barWidth + root.spacing)

            property real targetHeight: {
                const value = Cava.values[index] ?? 0;
                return Math.max(root.barWidth, (value / 100) * root.height * root.multiplier);
            }

            height: targetHeight

            y: {
                if (root.position === "bottom")
                    return root.height - height;

                if (root.position === "center")
                    return (root.height - height) / 2;

                return 0;
            }

            Behavior on height {
                NumberAnimation {
                    duration: 50
                    easing.type: Easing.OutQuad
                }
            }

            Behavior on y {
                NumberAnimation {
                    duration: 50
                    easing.type: Easing.OutQuad
                }
            }
        }
    }

    Connections {
        target: Cava

        function onFrame() {
            bars.model = 0;
            bars.model = root.barCount;
        }
    }
}
