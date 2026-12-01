import QtQuick
import QtQuick.Effects

// The blur effect
MultiEffect {
    id: root

    anchors.fill: parent
    blurEnabled: true
    blur: 1
    blurMax: 64
    autoPaddingEnabled: false

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.5
    }
}
