//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_SCALE_FACTOR=1
//@# pragma Env LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
//@# pragma Env LC_ALL=en_US.UTF-8
//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.modules.background
import qs.modules.bar
import qs.services

ShellRoot {
    id: shell

    Component.onCompleted: {
        Services.init();
    }

    Bar {}

    Wallpaper {}
}
