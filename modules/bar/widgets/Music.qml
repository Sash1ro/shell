pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.services
import qs.components
import qs.animations
import qs.config

BarWidget {
    id: root
    visible: !noMedia
    implicitHeight: Math.ceil(rlayout.implicitHeight + Utils.s(5))
    implicitWidth: Math.ceil(rlayout.implicitWidth)

    readonly property MprisPlayer current: Media.currentPlayer ?? null
    readonly property bool noMedia: current === null

    readonly property string song: root.current?.trackTitle ?? ""
    readonly property string artist: root.current?.trackArtist ?? ""
    readonly property string art: root.current?.trackArtUrl ?? ""

    property string shownSong: ""
    property string shownArtist: ""
    property string shownArt: ""

    function sync() {
        shownSong = song;
        shownArtist = artist;
        shownArt = art;
    }

    Component.onCompleted: {
        sync();
    }

    onSongChanged: swap.restart()

    SwapTransition {
        id: swap
        drift: Utils.s(4)
        onCommit: root.sync()
    }

    SMArea {
        onLeftClicked: PopupService.toggle("music", root, root.targetScreen)
    }

    RowLayout {
        id: rlayout
        anchors.left: parent.left
        anchors.leftMargin: Utils.s(2)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Tokens.spacing.small //qmllint disable missing-property
        opacity: swap.level
        transform: Translate {
            y: swap.offset //qmllint disable
        }

        LoadedImage {
            fill: false
            Layout.preferredHeight: Utils.s(22)
            rounded: true
            radius: Utils.s(4)
            imgSource: root.shownArt
            fallbackIcon: "equalizer"
            showBg: false
            iconSize: Tokens.iconSize.big //qmllint disable missing-property
        }

        SText {
            Layout.maximumWidth: Utils.s(200)
            text: root.shownSong !== "" ? root.shownSong : "Unknown"
            color: Colors.on_surface
            elide: Text.ElideRight
            opacity: 1
        }

        SText {
            Layout.maximumWidth: Utils.s(160)
            text: root.shownArtist
            alt: true
            elide: Text.ElideRight
            visible: text !== ""
        }
    }

    Behavior on implicitWidth {
        Settle {}
    }
}
