import QtQuick
import Quickshell

import qs.services
import qs.components
import qs.enums

FloatingWindow {
    id: root
    color: Colors.getBg()

    Row {
        anchors.centerIn: parent

        TextButton {
            text: Engine.toString(Cache.theme.engine)
            textColor: Colors.on_surface
            onLeftClicked: {
                Cache.theme.engine = Engine.Matugen;
                Cache.save();
            }
        }

        TextButton {
            text: Mode.toString(Cache.theme.mode)
            textColor: Colors.on_surface
            onLeftClicked: {
                switch (Cache.theme.mode) {
                case Mode.Dark:
                    Cache.theme.mode = Mode.Light;
                    break;
                case Mode.Light:
                    Cache.theme.mode = Mode.Smart;
                    break;
                case Mode.Smart:
                    Cache.theme.mode = Mode.Dark;
                    break;
                }

                Cache.save().then(() => Ui.updateTheme());
            }
        }

        TextButton {
            text: "Reset"
            textColor: Colors.on_surface
            onLeftClicked: Cache.reset()
        }
    }

    onClosed: GlobalState.settings = false
}
