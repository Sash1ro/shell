//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_SCALE_FACTOR=1
//@ pragma UseQApplication

import QtQuick
import Quickshell

import qs.services
import qs.modules.background
import qs.modules.bar

ShellRoot {
    id: shell

    Component.onCompleted: {
        Services.init();
    }

    Bar {}
    Wallpaper {}
}
