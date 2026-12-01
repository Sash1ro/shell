pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland


PanelWindow { // qmllint disable uncreatable-type
    required property string name

    WlrLayershell.namespace: `hyprlab-${name}`
    color: "transparent"

}
