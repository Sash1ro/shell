import QtQuick

// A content change in three beats: fade out fast -> swap while invisible -> drift in softly.
//
// It only drives two numbers, so you bind them to anything (never scale text with them):
//   opacity: swap.level                 (or  swap.level * 0.7  for a dimmer resting state)
//   transform: Translate { y: swap.offset }
//   scale: 0.92 + 0.08 * swap.level     (fine for icons and images)
//
// Change what is displayed inside onCommit, then call swap.restart():
//   SwapTransition { id: swap; onCommit: root.sync() }
SequentialAnimation {
    id: root

    property real level: 1      // 1 = fully present, 0 = gone
    property real offset: 0     // px the content is shifted down while arriving
    property real drift: Motion.drift
    property int outMs: Motion.outMs
    property int inMs: Motion.inMs

    // Fires exactly once per run, while the content is invisible
    signal commit

    NumberAnimation {
        target: root
        property: "level"
        to: 0
        duration: root.outMs
        easing.type: Easing.InCubic
    }
    ScriptAction {
        script: {
            root.offset = root.drift;
            root.commit();
        }
    }
    ParallelAnimation {
        NumberAnimation {
            target: root
            property: "level"
            to: 1
            duration: root.inMs
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "offset"
            to: 0
            duration: root.inMs
            easing.type: Easing.OutCubic
        }
    }
}
