import QtQuick

MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.AllButtons
    cursorShape: Qt.PointingHandCursor
    propagateComposedEvents: true

    signal leftClicked(mouse: MouseEvent)
    signal rightClicked(mouse: MouseEvent)
    signal middleClicked(mouse: MouseEvent)
    signal wheelUp(wheel: WheelEvent)
    signal wheelDown(wheel: WheelEvent)

    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton) {
            area.leftClicked(mouse);
        } else if (mouse.button === Qt.RightButton) {
            area.rightClicked(mouse);
        } else if (mouse.button === Qt.MiddleButton) {
            area.middleClicked(mouse);
        }
    }

    onWheel: wheel => {
        if (wheel.angleDelta.y > 0) {
            area.wheelUp(wheel);
        } else if (wheel.angleDelta.y < 0) {
            area.wheelDown(wheel);
        }
    }
}
