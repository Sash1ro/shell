import QtQuick

MouseArea {
    id: area

    signal leftClicked(MouseEvent mouse)
    signal rightClicked(MouseEvent mouse)
    signal middleClicked(MouseEvent mouse)
    signal wheelUp(WheelEvent wheel)
    signal wheelDown(WheelEvent wheel)

    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.AllButtons
    cursorShape: Qt.PointingHandCursor
    propagateComposedEvents: true
    onClicked: (mouse) => {
        if (mouse.button === Qt.LeftButton)
            area.leftClicked(mouse);
        else if (mouse.button === Qt.RightButton)
            area.rightClicked(mouse);
        else if (mouse.button === Qt.MiddleButton)
            area.middleClicked(mouse);
    }
    onWheel: (wheel) => {
        if (wheel.angleDelta.y > 0)
            area.wheelUp(wheel);
        else if (wheel.angleDelta.y < 0)
            area.wheelDown(wheel);
    }
}
