import QtQuick
import Quickshell
import qs.config
import qs.services

Text {
    id: root
    property real fill: 0
    property int grad: 0
    property real size: Tokens.iconSize.semiBig //qmllint disable missing-property
    property real truncatedFill: fill.toFixed(1)

    verticalAlignment: Text.AlignVCenter

    font.family: Config.font.fontIcon //qmllint disable missing-property
    font.pixelSize: Utils.s(size)
    font.hintingPreference: Font.PreferNoHinting
    antialiasing: true

    font.weight: Font.Normal

    font.variableAxes: {
        "FILL": root.truncatedFill,
        "opsz": Math.round(root.fontInfo.pixelSize),
        "wght": Font.Normal
    }
    renderType: Text.NativeRendering
    color: Colors.on_surface

    text: ""

    padding: 0
}
