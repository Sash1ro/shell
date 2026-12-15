pragma ComponentBehavior: Bound

import QtQuick
import qs.services

Item {
    id: root

    property real multiplier: 1.0
    property real spacing: 2
    property string position: "bottom"
    property real barWidth: 3

    readonly property int barCount: Math.max(0, Math.floor((width + spacing) / (barWidth + spacing)))
    readonly property real totalWidth: barCount > 0 ? barCount * (barWidth + spacing) - spacing : 0
    readonly property real startX: (width - totalWidth) * 0.5

    implicitWidth: 80
    implicitHeight: 32

    function syncBars(): void {
        if (visible && barCount > 0)
            Cava.setBars(barCount);
    }

    onBarCountChanged: syncBars()
    onVisibleChanged: syncBars()
    Component.onCompleted: syncBars()

    Repeater {
        id: bars

        model: root.barCount

        Rectangle {
            id: bar

            required property int index
            property real rawValue: 0
            property real smoothValue: rawValue

            Behavior on smoothValue {
                NumberAnimation {
                    duration: 50
                    easing.type: Easing.OutQuad
                }
            }

            width: root.barWidth
            radius: width * 0.5
            color: Colors.primary
            x: root.startX + index * (root.barWidth + root.spacing)

            height: Math.max(root.barWidth, (smoothValue * 0.01) * root.height * root.multiplier)
            y: root.position === "bottom" ? root.height - height : (root.position === "center" ? (root.height - height) * 0.5 : 0)
        }
    }

    Connections {
        target: Cava
        enabled: root.visible && root.barCount > 0

        function onFrame(): void {
            const vals = Cava.values;
            const count = bars.count;
            for (let i = 0; i < count; ++i) {
                const item = bars.itemAt(i);
                if (item)
                    item.rawValue = vals[i] ?? 0;
            }
        }
    }
}
