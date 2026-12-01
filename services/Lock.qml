pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick

import qs.modules.lock
import qs.services

Singleton {
    id: root

    function init() {
        Logger.info("Services", "Lock initialized");
    }

    property bool locked: false
    property ShellScreen screen: null

    function lock() {
        lock.locked = true;
    }

    WlSessionLock {
        id: lock
        locked: false

        WlSessionLockSurface {
            id: lockSurface
            color: Colors.transparent

            Component.onCompleted: root.screen = screen

            Surface {
                anchors.fill: parent
                context: lockContext //qmllint disable incompatible-type
                targetScreen: lockSurface.screen
                lockStatus: lock.locked
            }
        }
    }

    Context {
        id: lockContext
        onUnlocked: {
            lock.locked = false;
        }
    }
}
