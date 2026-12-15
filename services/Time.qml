pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    property bool ready: false

    readonly property date clockDate: ready ? clock.date : null
    readonly property string all: Utils.dateToString(clockDate, "ddd dd MMM hh:mm")
    readonly property string date: Utils.dateToString(clockDate, "ddd dd MMM")
    readonly property string fullDate: Utils.dateToString(clockDate, "ddd, dd MMM yy")
    readonly property string time: Utils.dateToString(clockDate, "hh:mm")
    readonly property string fullTime: Utils.dateToString(clockDate, "hh:mm:ss")
    readonly property string hour: Utils.dateToString(clockDate, "hh")
    readonly property string minute: Utils.dateToString(clockDate, "mm")
    readonly property string sec: Utils.dateToString(clockDate, "ss")
    readonly property string month: Utils.dateToString(clockDate, "MM")
    readonly property string year: Utils.dateToString(clockDate, "yy")
    readonly property string day: Utils.dateToString(clockDate, "dd")

    SystemClock {
        id: clock

        Component.onCompleted: root.ready = true
        precision: SystemClock.Seconds
    }
}
