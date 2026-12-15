//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma UseQApplication
//@ pragma DropExpensiveFonts

import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.modules.background
import qs.modules.bar
import qs.modules.panels
import qs.modules.windows
import qs.modules.panels.quicklaunch

ShellRoot {
    id: shell

    Component.onCompleted: {
        Session.initShell();
    }

    Wallpaper {}

    WallpaperSwitcher {}
    QuickLaunch {}
    ShellPopupHost {}

    Bar {}

    Loader {
        active: GlobalState.settings
        sourceComponent: Settings {}
    }
}
