pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    //qmllint disable missing-property
    readonly property string version: "0.1"
    readonly property real opacity: Cache.theme.surface.transparency ? Cache.theme.surface.alpha : 1
    readonly property real fullBarSpace: Math.round(Utils.s(Cache.bar.height) + Cache.bar.margins)
    readonly property real innerBarSpace: Math.round(Utils.s(Cache.bar.height) - 2 * Config.bar.padding)

    readonly property QtObject bar: QtObject {
        readonly property real padding: 6
    }

    readonly property QtObject font: QtObject {
        readonly property string fontUi: Cache.display.font.text
        readonly property string fontIcon: Cache.display.font.icons
    }
}
