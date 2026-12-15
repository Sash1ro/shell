import QtQuick
import Quickshell
import qs.components
import qs.enums
import qs.services

FloatingWindow {
    id: root

    color: Colors.getBg()
    onClosed: GlobalState.settings = false

    Row {
        anchors.centerIn: parent
        spacing: 8

        TextButton {
            text: Matugen.toString(Cache.theme.mode) //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                switch (Cache.theme.mode) {
                //qmllint disable missing-property
                case Matugen.Dark:
                    Cache.theme.mode = Matugen.Light;
                    break;
                case Matugen.Light:
                    Cache.theme.mode = Matugen.Smart;
                    break;
                case Matugen.Smart:
                    Cache.theme.mode = Matugen.Dark;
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
            text: Cache.theme.useWallColor ? "Wall" : "Custom" //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                Cache.theme.useWallColor = !Cache.theme.useWallColor;
                Cache.save().then(() => Ui.updateTheme());
            }
        }

        TextButton {
            text: Matugen.typeToString(Cache.theme.schemeType).replace("scheme-", "") //qmllint disable missing-property
            textColor: Colors.on_surface
            onLeftClicked: {
                const types = [Matugen.TonalSpot, Matugen.Content, Matugen.Expressive, Matugen.Fidelity, Matugen.FruitSalad, Matugen.MonoChrome, Matugen.Neutral, Matugen.Rainbow, Matugen.Vibrant];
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
}
