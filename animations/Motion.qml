pragma Singleton
import QtQuick

import qs.services

QtObject {
    property real speed: 1
    readonly property bool gameModeActive: HyprlandService.gameModeActive
    readonly property int outMs: gameModeActive ? 0 : Math.round(70 / speed) // quick exhale
    readonly property int inMs: gameModeActive ? 0 : Math.round(190 / speed) // soft arrival
    readonly property int fadeMs: gameModeActive ? 0 : Math.round(220 / speed) // opacity / colour changes
    readonly property int fastFadeMs: gameModeActive ? 0 : Math.round(120 / speed) // opacity / colour changes
    readonly property int glideMs: gameModeActive ? 0 : Math.round(320 / speed) // things sliding to a new place
    readonly property int popMs: gameModeActive ? 0 : Math.round(260 / speed) // gentle overshoot
    readonly property int fastPopMs: gameModeActive ? 0 : Math.round(120 / speed) // gentle overshoot
    readonly property int stretchLeadMs: gameModeActive ? 0 : Math.round(190 / speed) // leading edge of a stretch
    readonly property int stretchTrailMs: gameModeActive ? 0 : Math.round(380 / speed) // trailing edge of a stretch
    readonly property int moveMs: gameModeActive ? 0 : Math.round(280 / speed) // popups / panels changing position
    readonly property int resizeMs: gameModeActive ? 0 : Math.round(240 / speed) // popups / panels changing size
    readonly property int revealMs: gameModeActive ? 0 : Math.round(200 / speed) // popups appearing / disappearing
    readonly property real drift: gameModeActive ? 0 : 4 // px an element rises while arriving (scale it with Utils.s)
}
