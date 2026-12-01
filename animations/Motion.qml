pragma Singleton
import QtQuick

QtObject {
    property real speed: 1

    readonly property int outMs: Math.round(70 / speed)           // quick exhale
    readonly property int inMs: Math.round(190 / speed)           // soft arrival
    readonly property int fadeMs: Math.round(220 / speed)         // opacity / colour changes
    readonly property int glideMs: Math.round(320 / speed)        // things sliding to a new place
    readonly property int popMs: Math.round(260 / speed)          // gentle overshoot
    readonly property int stretchLeadMs: Math.round(190 / speed)  // leading edge of a stretch
    readonly property int stretchTrailMs: Math.round(380 / speed) // trailing edge of a stretch

    readonly property int moveMs: Math.round(280 / speed)         // popups / panels changing position
    readonly property int resizeMs: Math.round(240 / speed)       // popups / panels changing size
    readonly property int revealMs: Math.round(200 / speed)       // popups appearing / disappearing

    readonly property real drift: 4   // px an element rises while arriving (scale it with Utils.s)
}
