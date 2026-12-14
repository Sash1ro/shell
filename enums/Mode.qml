pragma Singleton
import QtQuick
import Quickshell

Singleton {
    enum Mode {
        Light,
        Dark,
        Smart
    }

    enum Type {
        TonalSpot,
        Content,
        Expressive,
        Fidelity,
        FruitSalad,
        MonoChrome,
        Neutral,
        Rainbow,
        Vibrant
    }

    function toString(e: int): string {
        switch (e) {
        // Mode
        case Mode.Light:
            return "light";
        case Mode.Dark:
            return "dark";
        case Mode.Smart:
            return "smart";

        }

        return "";
    }

    function typeToString(type: int): string {
        switch (type) {
        case Mode.TonalSpot:
            return "scheme-tonal-spot";
        case Mode.Content:
            return "scheme-content";
        case Mode.Expressive:
            return "scheme-expressive";
        case Mode.Fidelity:
            return "scheme-fidelity";
        case Mode.FruitSalad:
            return "scheme-fruit-salad";
        case Mode.MonoChrome:
            return "scheme-monochrome";
        case Mode.Neutral:
            return "scheme-neutral";
        case Mode.Rainbow:
            return "scheme-rainbow";
        case Mode.Vibrant:
            return "scheme-vibrant";
        }

        return "";
    }
}
