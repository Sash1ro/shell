pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.components
import qs.config
import qs.services

PopupContent {
    id: root

    property real pageWidth: Utils.s(250)
    property real pageSpacing: Utils.s(Tokens.spacing.normal) //qmllint disable missing-property
    property Component pageDelegate
    readonly property alias currentIndex: layout.currentIndex
 
    padding: Utils.s(Tokens.spacing.normal) //qmllint disable missing-property
    implicitWidth: Math.ceil(layout.implicitWidth)
    implicitHeight: Math.ceil(layout.implicitHeight + indic.height)

    SwipeView {
        id: layout

        function getCurrentIndex(): int {
            return rep.model.indexOf(Media.currentPlayer ?? 0);
        }

        clip: true
        spacing: root.pageSpacing
        anchors.fill: parent
        implicitWidth: root.pageWidth
        implicitHeight: currentItem ? currentItem.implicitHeight : 0
        currentIndex: getCurrentIndex()

        Repeater {
            id: rep

            model: Media.getPlayers() ?? []
            delegate: root.pageDelegate
        }
    }

    SPageIndicator {
        id: indic

        current: layout.currentIndex
        length: layout.count
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        onClicked: i => layout.currentIndex = i
    }
}
