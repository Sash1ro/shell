pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Singleton {
    readonly property real targetOpacity: Cache.theme.surface.transparency ? Cache.theme.surface.alpha : 1
    readonly property real realBarSpace: Math.ceil(Utils.s(Cache.bar.height) + Cache.bar.margins)
    readonly property real altOpacity: 0.7
    readonly property real maxTextSize: 200
    readonly property real maxAltTextSize: 160

    readonly property QtObject fontSize: QtObject {
        readonly property real verySmall: 9
        readonly property real small: 11
        readonly property real medium: 13
        readonly property real normal: 14
        readonly property real semiBig: 16
        readonly property real big: 20
        readonly property real huge: 28
        readonly property real xl: 36
        readonly property real xxl: 48
    }

    readonly property QtObject spacing: QtObject {
        readonly property real verySmall: 4
        readonly property real small: 6
        readonly property real medium: 10
        readonly property real normal: 14
        readonly property real semiBig: 16
        readonly property real big: 20
        readonly property real huge: 24
        readonly property real xl: 28
        readonly property real xxl: 36
    }

    readonly property QtObject iconSize: QtObject {
        readonly property real verySmall: 12
        readonly property real small: 14
        readonly property real medium: 16
        readonly property real normal: 18
        readonly property real semiBig: 22
        readonly property real big: 24
        readonly property real huge: 28
        readonly property real xl: 32
        readonly property real xxl: 40
    }

    readonly property QtObject radius: QtObject {
        readonly property real verySmall: 4
        readonly property real small: 8
        readonly property real medium: 12
        readonly property real normal: 16
        readonly property real semiBig: 18
        readonly property real big: 20
        readonly property real huge: 28
        readonly property real xl: 36
        readonly property real xxl: 48
    }
}
