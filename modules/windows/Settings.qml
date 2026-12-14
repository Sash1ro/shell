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
        spacing: 8

        TextButton {
            text: Mode.toString(Cache.theme.mode) //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                switch (Cache.theme.mode) {
                //qmllint disable missing-property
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
            text: `Color ${Cache.theme.sourceColorIndex + 1}` //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                Cache.theme.sourceColorIndex = (Cache.theme.sourceColorIndex + 1) % 5;
                Cache.save().then(() => Ui.updateTheme());
            }
        }

        TextButton {
            text: Mode.typeToString(Cache.theme.schemeType).replace("scheme-", "") //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                const types = [Mode.TonalSpot, Mode.Content, Mode.Expressive, Mode.Fidelity, Mode.FruitSalad, Mode.MonoChrome, Mode.Neutral, Mode.Rainbow, Mode.Vibrant];
                const index = types.indexOf(Cache.theme.schemeType); //qmllint disable missing-property
                Cache.theme.schemeType = types[(index + 1 + types.length) % types.length];
                Cache.save().then(() => Ui.updateTheme());
            }
        }

        TextButton {
            text: "Reset"
            textColor: Colors.on_surface
            onLeftClicked: Cache.reset()
        }

        TextButton {
            text: "Autohide"
            textColor: Colors.on_surface
            onLeftClicked: {
                Cache.bar.autohide = !Cache.bar.autohide;
                Cache.save();
            }
        }

        TextButton {
            text: "Tint"
            textColor: Colors.on_surface
            onLeftClicked: {
                Cache.theme.wallpaper.tinted = !Cache.theme.wallpaper.tinted;
                Cache.save();
            }
        }
    }

    onClosed: GlobalState.settings = false
}
