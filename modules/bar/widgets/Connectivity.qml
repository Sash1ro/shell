pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.components
import qs.config

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Math.ceil(icon.implicitHeight)
    implicitWidth: Math.ceil(icon.implicitWidth)

    IconButton {
        id: icon
        icon: Network.getInternetIcon()
        iconSize: Tokens.iconSize.semiBig
    }
}
