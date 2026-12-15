pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Qt5Compat.GraphicalEffects

import qs.services
import qs.components

BarWidget {
    id: root

    property double iconSize: Utils.s(24)
    
    implicitHeight: iconSize
    implicitWidth: iconSize

    Image {
        id: icon

        anchors.fill: parent
        sourceSize: Qt.size(root.iconSize, root.iconSize)

        asynchronous: true
        source: Session.osIconPath
        fillMode: Image.PreserveAspectFit
        smooth: true

        layer.enabled: true
        layer.effect: ColorOverlay {
            color: Colors.primary
        }
    }
}
