pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.animations
import qs.config
import qs.services

Item {
    id: root

    required property string imgSource

    property string fallbackIcon: "broken_image"
    property real iconSize: Tokens.iconSize.xxl //qmllint disable missing-property
    property bool showBg: true
    property bool rounded: false
    property real radius: 0
    property bool fill: true
    property real imgScale: 1

    property bool crossfade: true

    property bool blur: false
    property real blurAmount: 0.8   // 0.0 - 1.0
    property int blurMax: 64

    property bool gif: false
    property bool paused: false
    property bool playing: true
    property int currentFrame: 0

    readonly property int imgStatus: gif ? anim.status : still.status
    readonly property real imgProgress: gif ? anim.progress : still.progress
    readonly property int frameCount: gif ? anim.frameCount : 1
    readonly property bool hasImage: imgStatus === Image.Ready || back.status === Image.Ready

    readonly property bool useMask: rounded && radius > 0
    readonly property bool useLayer: useMask || blur

    property string frontSource: ""
    property string backSource: ""
    property bool armed: false

    readonly property real dpr: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1
    readonly property var qSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)

    anchors.fill: fill ? parent : undefined
    implicitWidth: height

    Component.onCompleted: {
        frontSource = imgSource;
        armed = true;
    }

    onImgSourceChanged: {
        if (!armed) {
            frontSource = imgSource;
            return;
        }

        backSource = (crossfade && imgSource !== "") ? frontSource : "";
        frontSource = imgSource;
    }

    function frontChanged(status, opacity) {
        if (status === Image.Error || (status === Image.Null && frontSource === "") || (status === Image.Ready && opacity >= 1))
            backSource = "";
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.showBg ? Qt.alpha(Colors.surface_container_high, 0.7) : "transparent"
        opacity: root.hasImage ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            Fade {}
        }

        STextIcon {
            anchors.centerIn: parent
            text: root.fallbackIcon
            font.pixelSize: root.iconSize
        }
    }

    Item {
        id: stack
        anchors.fill: parent

        layer.enabled: root.useLayer
        layer.smooth: true
        layer.effect: fx

        Image {
            id: back
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            mipmap: true
            visible: status === Image.Ready
            source: root.backSource
            sourceSize: root.qSize
            scale: root.imgScale
            transformOrigin: Item.Center
        }

        Image {
            id: still
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            mipmap: true
            source: root.gif ? "" : root.frontSource
            sourceSize: root.qSize
            transformOrigin: Item.Center
            scale: root.imgScale
            opacity: status === Image.Ready ? 1 : 0

            onStatusChanged: root.frontChanged(status, opacity)
            onOpacityChanged: root.frontChanged(status, opacity)

            Behavior on opacity {
                Fade {}
            }
            Behavior on scale {
                Pop {}
            }
        }

        AnimatedImage {
            id: anim
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            source: root.gif ? root.frontSource : ""
            sourceSize: root.qSize
            transformOrigin: Item.Center
            scale: root.imgScale
            opacity: status === Image.Ready ? 1 : 0

            paused: root.paused
            playing: root.playing
            currentFrame: root.currentFrame

            onStatusChanged: root.frontChanged(status, opacity)
            onOpacityChanged: root.frontChanged(status, opacity)

            Behavior on opacity {
                Fade {}
            }
            Behavior on scale {
                Pop {}
            }
        }
    }

    Component {
        id: fx

        MultiEffect {
            autoPaddingEnabled: false

            blurEnabled: root.blur
            blur: root.blurAmount
            blurMax: root.blurMax

            maskEnabled: root.useMask
            maskSource: maskItem
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0

            Item {
                id: maskItem
                width: root.width
                height: root.height
                layer.enabled: true
                visible: false
                Rectangle {
                    anchors.fill: parent
                    radius: root.radius
                }
            }
        }
    }
}
