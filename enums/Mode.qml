pragma Singleton
import QtQuick
import Quickshell

Singleton {
    enum Mode {
        Light,
        Dark,
        Smart
    }

    function toString(e: int): string {
        switch (e) {
        case Mode.Light:
            return "light";
        case Mode.Dark:
            return "dark";
        case Mode.Smart:
            return "smart";
        }
        return "";
    }
}
