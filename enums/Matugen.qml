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
        case Matugen.Light:
            return "light";
        case Matugen.Dark:
            return "dark";
        case Matugen.Smart:
            return "smart";
        }

        return "";
    }

    function typeToString(type: int): string {
        switch (type) {
        case Matugen.TonalSpot:
            return "scheme-tonal-spot";
        case Matugen.Content:
            return "scheme-content";
        case Matugen.Expressive:
            return "scheme-expressive";
        case Matugen.Fidelity:
            return "scheme-fidelity";
        case Matugen.FruitSalad:
            return "scheme-fruit-salad";
        case Matugen.MonoChrome:
            return "scheme-monochrome";
        case Matugen.Neutral:
            return "scheme-neutral";
        case Matugen.Rainbow:
            return "scheme-rainbow";
        case Matugen.Vibrant:
            return "scheme-vibrant";
        }

        return "";
    }
}
