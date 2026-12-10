pragma Singleton
import QtQuick
import Quickshell

Singleton {
    enum Engine {
        Matugen,
        Static
    }

    function toString(e: int): string {
        switch (e) {
        case Engine.Matugen:
            return "matugen";
        case Engine.Static:
            return "static";
        }
        return "";
    }
}
