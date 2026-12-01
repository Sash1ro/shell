pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Qt5Compat.GraphicalEffects
import qs.services
import qs.components

BarWidget {
    id: root

    property color text_color: Colors.on_surface

    implicitHeight: Utils.s(24)
    implicitWidth: Utils.s(24)

    FileView {
        id: osRelease
        path: "/etc/os-release"
    }

    readonly property string distroId: {
        const match = osRelease.text().match(/^ID=(.*)$/m);

        if (!match)
            return "linux";

        return match[1].replace(/^["']|["']$/g, "").toLowerCase();
    }

    readonly property string distroLogo: {
        const aliases = {
            "arch": "archlinux",
            "opensuse-tumbleweed": "opensuse",
            "opensuse-leap": "opensuse",
            "linuxmint": "linux"
        };

        return aliases[distroId] || distroId;
    }

    Image {
        id: icon

        anchors.fill: parent
        source: Quickshell.shellPath("/assets/os/" + root.distroLogo + ".svg")

        asynchronous: true
        fillMode: Image.PreserveAspectFit
        smooth: true

        layer.enabled: true
        layer.effect: ColorOverlay {
            color: Colors.primary
        }
    }
}
