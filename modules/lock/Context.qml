pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

Scope {
    id: root
    property bool unlocking: false
    property bool showFail: false
    property string currentText: ""

    onCurrentTextChanged: showFail = false

    signal pamSuccess
    signal unlocked
    signal failed

    function unlock() {
        if (root.currentText === "")
            return;

        root.unlocking = true;
        pam.start();
    }

    PamContext {
        id: pam
        configDirectory: "pam"
        config: "password.conf"

        onPamMessage: {
            if (this.responseRequired) {
                this.respond(root.currentText);
            }
        }

        onCompleted: result => {
            if (result == PamResult.Success) {
                root.pamSuccess();
            } else {
                root.currentText = "";
                root.showFail = true;
            }

            root.unlocking = false;
        }
    }
}
