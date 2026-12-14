pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

import qs.services

FocusScope {
    id: root
    required property bool isCurrent
    required property ShellScreen targetScreen
    property real padding: 0

    focus: isCurrent
    onIsCurrentChanged: if (isCurrent)
        Qt.callLater(() => root.forceActiveFocus())

    Keys.onEscapePressed: event => {
        event.accepted = true;
        PopupService.requestClose();
    }

    focusPolicy: Qt.StrongFocus
}
