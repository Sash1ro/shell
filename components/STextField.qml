import QtQuick
import QtQuick.Controls

import qs.services
import qs.config

TextField {
    id: root

    property color borderColor: Colors.primary
    property color bgColor: Colors.bg
    property int fontSize: Tokens.fontSize.medium //qmllint disable missing-property

    property bool transparent: false

    padding: 8
    leftPadding: 10

    placeholderTextColor: Colors.on_surface_variant
    color: Colors.on_surface
    selectionColor: Colors.primary
    selectedTextColor: Colors.on_primary
    focus: true
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter

    font {
        family: Config.font.fontUi //qmllint disable missing-property
        hintingPreference: Font.PreferDefaultHinting
        weight: 450
        pixelSize: Utils.s(root.fontSize)
        variableAxes: {
            "wght": 450,
            "wdth": 100
        }
    }

    background: Rectangle {
        visible: !root.transparent
        color: root.transparent ? Colors.transparent : root.bgColor
        radius: height / 2

        border {
            width: root.transparent ? 0 : 1
            color: root.borderColor
        }
    }
}
