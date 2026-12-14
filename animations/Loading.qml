import QtQuick

SequentialAnimation {
    id: flipAnim
    loops: Animation.Infinite
    required property var target
    running: false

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

    ScriptAction {
        script: flipAnim.target.rotation = 0
    }

    onRunningChanged: if (!running)
        flipAnim.target.rotation = 0
}
