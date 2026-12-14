//@ pragma Env QS_NO_RELOAD_POPUP=1
//@# pragma Env LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
//@# pragma Env LC_ALL=en_US.UTF-8
//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.modules.background
import qs.modules.bar
import qs.modules.panels
import qs.modules.windows

ShellRoot {
    id: shell

    Component.onCompleted: {
        Session.initShell();
    }

    Bar {}
    Wallpaper {}
    WallpaperSwitcher {}
    QuickLaunch {}
    ShellPopupHost {}

    LazyLoader {
        active: GlobalState.settings
        component: Settings {}
    }
}
