pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property real userScale: 1
    property string mode: "height"  // "height" | "dpi" | "manual"
    property real referenceHeight: 1080
    property real referenceDpi: 96
    property real minScale: 0.75
    property real maxScale: 2.5

    function screenOrDefault(screen) {
        return screen ?? (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
    }

    function factor(screen) {
        const sc = screenOrDefault(screen);
        let f = 1;
        if (sc && mode !== "manual") {
            const byHeight = sc.height / referenceHeight;
            if (mode === "dpi") {
                const dpi = sc.logicalPixelDensity * 25.4;
                f = (dpi > 30 && dpi < 400) ? dpi / referenceDpi : byHeight;
            } else {
                f = byHeight;
            }
        }
        return Math.min(maxScale, Math.max(minScale, f)) * userScale;
    }

    function s(v, screen) {
        const sc = screenOrDefault(screen);
        const dpr = sc && sc.devicePixelRatio > 0 ? sc.devicePixelRatio : 1;
        const out = Math.round(v * factor(sc) * dpr) / dpr;
        return v > 0 ? Math.max(out, 1 / dpr) : out;
    }
}
