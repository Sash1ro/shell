import QtQuick
import qs.animations
import qs.config
import qs.services

Text {
    id: root

    property double size: Tokens.fontSize.normal //qmllint disable missing-property
    property bool alt: false
    property bool vertical: false
    property bool rightRot: false

    rotation: vertical ? rightRot ? -90 : 90 : 0
    text: ""
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    color: alt ? Qt.alpha(Colors.on_surface_variant, Tokens.altOpacity) : Colors.on_background
    linkColor: Colors.primary
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    topPadding: 0
    bottomPadding: 0
    leftPadding: 0
    rightPadding: 0

    font {
        family: Config.font.fontUi //qmllint disable missing-property
        hintingPreference: Font.PreferDefaultHinting
        weight: 450
        pixelSize: Utils.s(root.size)
        variableAxes: {
            "wght": root.fontInfo.weight,
            "wdth": 100
        }
    }
}
