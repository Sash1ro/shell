pragma Singleton

import QtQuick
import Quickshell

import qs.services
import qs.global

Singleton {
    id: root

    function init(): void {
        try {
            Logger.info("Services", "Loading services");
            GlobalState.ready = true; //qmllint disable missing-property
            Session.init();
            Network.init();
            Cache.init();
            Ipc.init();
            Lock.init();
            Ui.init();
            Colors.init();
            HyprlandService.init();
            App.init();
            SysInfo.init();
            Media.init();
            Cava.init();
            Audio.init();
            Logger.success("Services", "All services successfully loaded");
        } catch (error) {
            Logger.error("Services", error);
        }
    }
}
