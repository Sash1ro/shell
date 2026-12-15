pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.enums

Item {
    id: root

    property alias source: img.source
    property alias status: img.status
    property size targetSize
    property int transition: WallpaperTransition.Curtain
    property real progress: 0

    signal loaded
    signal shown

    readonly property bool isFade: transition === WallpaperTransition.Fade
    readonly property bool isZoom: transition === WallpaperTransition.Zoom
    readonly property bool isSlide: transition === WallpaperTransition.Slide
    readonly property bool isWipe: transition === WallpaperTransition.Wipe
    readonly property bool isBlur: transition === WallpaperTransition.Blur
    readonly property bool isCurtain: transition === WallpaperTransition.Curtain

    width: (isWipe || isCurtain) ? targetSize.width * progress : targetSize.width
    height: targetSize.height
    x: isSlide ? (1 - progress) * targetSize.width : isCurtain ? (targetSize.width - width) * 0.5 : 0
    clip: isWipe || isCurtain
    visible: progress > 0
    opacity: (isFade || isZoom || isBlur) ? progress : 1
    scale: isZoom ? 1.08 - 0.08 * progress : isBlur ? 1.05 - 0.05 * progress : 1
    transformOrigin: Item.Center

    layer.enabled: isBlur && progress > 0 && progress < 1
    layer.effect: MultiEffect {
        blurEnabled: true
        blurMax: 48
        blur: 1 - root.progress
    }

    function show(): void {
        switch (transition) {
        case WallpaperTransition.Fade:
            anim.duration = 700;
            anim.easing.type = Easing.InOutQuad;
            break;
        case WallpaperTransition.Zoom:
            anim.duration = 900;
            anim.easing.type = Easing.OutCubic;
            break;
        case WallpaperTransition.Slide:
            anim.duration = 700;
            anim.easing.type = Easing.OutCubic;
            break;
        case WallpaperTransition.Wipe:
            anim.duration = 800;
            anim.easing.type = Easing.InOutCubic;
            break;
        case WallpaperTransition.Blur:
            anim.duration = 900;
            anim.easing.type = Easing.OutQuad;
            break;
        case WallpaperTransition.Curtain:
            anim.duration = 850;
            anim.easing.type = Easing.InOutCubic;
            break;
        }
        anim.restart();
    }

    function finish(): void {
        anim.stop();
        progress = 1;
    }

    function hide(): void {
        anim.stop();
        progress = 0;
    }

    Image {
        id: img

        x: root.isCurtain ? -root.x : 0
        width: root.targetSize.width
        height: root.targetSize.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize: root.targetSize

        onStatusChanged: {
            if (status === Image.Ready)
                root.loaded();
        }
    }

    NumberAnimation {
        id: anim

        target: root
        property: "progress"
        from: 0
        to: 1
        onFinished: root.shown()
    }
}
