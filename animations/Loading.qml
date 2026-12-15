import QtQuick

SequentialAnimation {
    id: flipAnim

    required property var target

    loops: Animation.Infinite
    running: false

    onRunningChanged: {
        if (!running && target)
            target.rotation = 0;
    }

    RotationAnimator {
        target: flipAnim.target
        from: 0
        to: 180
        duration: 650
        easing.type: Easing.InOutCubic
    }

    PauseAnimation {
        duration: 350
    }

    RotationAnimator {
        target: flipAnim.target
        from: 180
        to: 360
        duration: 650
        easing.type: Easing.InOutCubic
    }

    PauseAnimation {
        duration: 350
    }
}
