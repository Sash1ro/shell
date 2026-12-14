import QtQuick
import qs.config
import qs.services

TextInput {
    id: root

    property int size: Tokens.fontSize.medium //qmllint disable missing-property
    property bool transparent: false
    property string placeholder: ""

    color: Colors.on_surface
    selectionColor: Colors.primary
    selectedTextColor: Colors.on_primary
    selectByMouse: true
    clip: true
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter

    font {
        family: Config.font.fontUi //qmllint disable missing-property
        hintingPreference: Font.PreferDefaultHinting
        weight: 450
        pixelSize: Utils.s(root.size)
        variableAxes: {
            "wght": 450,
            "wdth": 100
        }
    }

    SText {
        visible: !root.text
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.verticalCenter
        text: root.placeholder
        color: Colors.on_surface_variant
    }
}
