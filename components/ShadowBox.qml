import QtQuick
import QtQuick.Effects

import qs.services
import qs.config

Item {
    id: shadowBox

    readonly property real ext: 72
    property real radius: Utils.s(Tokens.radius.small)

    opacity: 1
    scale: 1
    transformOrigin: Item.Top

    Item {
        id: shadowSrc
        anchors.fill: parent
        anchors.margins: -shadowBox.ext
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            anchors.margins: shadowBox.ext
            radius: shadowBox.radius
            color: Colors.shadow
        }
    }

    Item {
        id: shadowLayers
        anchors.fill: parent
        anchors.margins: -shadowBox.ext
        visible: false
        layer.enabled: true

        MultiEffect {
            anchors.fill: parent
            source: shadowSrc
            autoPaddingEnabled: false
            shadowEnabled: true
            shadowColor: Colors.shadow
            shadowOpacity: 0.12
            shadowBlur: 1.0
            blurMax: 48
            shadowVerticalOffset: 0
            shadowHorizontalOffset: 0
        }

        MultiEffect {
            anchors.fill: parent
            source: shadowSrc
            autoPaddingEnabled: false
            shadowEnabled: true
            shadowColor: Colors.shadow
            shadowOpacity: 0.20
            shadowBlur: 1.0
            blurMax: 24
            shadowVerticalOffset: 6
            shadowHorizontalOffset: 0
        }
    }

    Item {
        id: holeSrc
        anchors.fill: parent
        anchors.margins: -shadowBox.ext
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            anchors.margins: shadowBox.ext
            radius: shadowBox.radius
        }
    }

    MultiEffect {
        anchors.fill: parent
        anchors.margins: -shadowBox.ext
        source: shadowLayers
        autoPaddingEnabled: false
        maskEnabled: true
        maskInverted: true
        maskSource: holeSrc
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
}
