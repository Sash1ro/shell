pragma ComponentBehavior: Bound

import QtQuick

import qs.services
import qs.config
import qs.enums

// Registers popup content with the shared ShellPopupHost. This is not a window.
Item {
    id: root

    required property string popupId
    property Component contentComponent: null
    property Item initialFocusItem: null
    property int alignment: PanelPosition.Center
    property point position: Qt.point(-1, -1)
    property real padding: Utils.s(Tokens.spacing.normal)
    property real edgeMargin: Utils.s(Tokens.spacing.normal)
    property real popupRadius: Utils.s(Tokens.radius.normal)
    property bool showBorder: true
    property bool showShadow: true

    signal loaded

    width: 0
    height: 0
    visible: false

    Component.onCompleted: ShellPopupService.registerPopup(root.popupId, root)
    Component.onDestruction: ShellPopupService.unregisterPopup(root.popupId, root)
}
