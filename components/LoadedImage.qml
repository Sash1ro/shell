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
    property bool tinted: false
    property color tint: Colors.primary
    property real radius: 0
    property bool fill: true
    property bool load: true
    property bool cacheImage: false
    property real imgScale: 1
    property bool crossfade: true
    property bool blur: false
    property real blurAmount: 0.8   // 0.0 - 1.0
    property int blurMax: 64
    property bool gif: false
    property bool paused: false
    property bool playing: true
    property int currentFrame: 0

    readonly property int imgStatus: loader.item ? loader.item.status : Image.Null //qmllint disable missing-property
    readonly property real imgProgress: loader.item ? loader.item.progress : 0 //qmllint disable missing-property
    readonly property int frameCount: loader.item ? loader.item.frames : 1 //qmllint disable missing-property
    readonly property bool hasImage: loader.item ? loader.item.ready : false //qmllint disable missing-property
    readonly property bool showPlaceholder: load && (frontSource === "" || imgStatus === Image.Error)
    readonly property bool useMask: rounded && radius > 0
    readonly property bool useLayer: useMask || blur || tinted
    property size qSize: Qt.size(Math.round(width * Screen.devicePixelRatio), Math.round(height * Screen.devicePixelRatio))
    property string frontSource: ""
    property string backSource: ""
    property bool armed: false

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
        opacity: root.showPlaceholder ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            Fade {}
        }

        TextIcon {
            anchors.centerIn: parent
            text: root.fallbackIcon
            font.pixelSize: root.iconSize
        }
    }

    Loader {
        id: loader

        anchors.fill: parent

        active: root.load || opacity > 0
        opacity: root.load ? 1 : 0

        Behavior on opacity {
            enabled: !root.load

            Fade {}
        }

        sourceComponent: Item {
            id: stack

            anchors.fill: parent
            layer.enabled: root.useLayer
            layer.smooth: true
            layer.effect: root.useLayer ? fx : null

            readonly property int status: root.gif ? anim.status : still.status
            readonly property real progress: root.gif ? anim.progress : still.progress
            readonly property int frames: root.gif ? anim.frameCount : 1
            readonly property bool ready: status === Image.Ready || back.status === Image.Ready

            Image {
                id: back

                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: root.cacheImage
                visible: root.backSource !== "" && status === Image.Ready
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
                cache: root.cacheImage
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
                cache: root.cacheImage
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
    }

    Component {
        id: fx

        MultiEffect {
            autoPaddingEnabled: false

            blurEnabled: root.blur
            blur: root.blurAmount
            blurMax: root.blurMax

            colorization: root.tinted ? 1 : 0
            colorizationColor: root.tint

            maskEnabled: root.useMask
            maskSource: maskItem
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0

            Item {
                id: maskItem

                width: root.width
                height: root.height
                layer.enabled: root.useMask
                visible: false

                Rectangle {
                    anchors.fill: parent
                    radius: root.radius
                }
            }
        }
    }
}
