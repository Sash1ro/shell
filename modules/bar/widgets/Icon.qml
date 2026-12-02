pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Qt5Compat.GraphicalEffects

import qs.services
import qs.components

BarWidget {
    id: root

    implicitHeight: Utils.s(24)
    implicitWidth: Utils.s(24)

    Image {
        id: icon
        anchors.fill: parent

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
