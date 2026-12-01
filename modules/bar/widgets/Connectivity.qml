pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.components

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Math.ceil(icon.implicitHeight)
    implicitWidth: Math.ceil(icon.implicitWidth)

    SMArea {
        id: mouseArea
    }

    STextIcon {
        id: icon
        text: Network.getInternetIcon()
    }
}
