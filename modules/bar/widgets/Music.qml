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

    readonly property MprisPlayer current: Media.currentPlayer ?? null
    readonly property bool noMedia: current === null
    readonly property string song: root.current?.trackTitle ?? ""
    readonly property string artist: root.current?.trackArtist ?? ""
    readonly property string art: root.current?.trackArtUrl ?? ""

    enum Type {
        Default,
        Visualizer
    }

    property int layout: Music.Default

    property string shownSong: ""
    property string shownArtist: ""
    property string shownArt: ""

    function sync() {
        shownSong = song;
        shownArtist = artist;
        shownArt = art;
    }

    visible: !noMedia
    implicitHeight: Math.ceil(rlayout.implicitHeight + Utils.s(5))
    implicitWidth: Math.ceil(rlayout.implicitWidth)

    Component.onCompleted: {
        sync();

        if (root.layout === Music.Visualizer) {
            Cava.start();
        }
    }

    onSongChanged: swap.restart()

    SwapTransition {
        id: swap
        drift: Utils.s(4)
        onCommit: root.sync()
    }

    SMArea {
        onLeftClicked: if (!root.noMedia)
            PopupService.toggle("music", root, root.targetScreen)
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
            Layout.preferredHeight: Utils.s(Tokens.iconSize.big) //qmllint disable missing-property
            rounded: true
            radius: Utils.s(4)
            imgSource: root.shownArt
            fallbackIcon: root.noMedia ? "music_note" : "equalizer"
            showBg: false
            iconSize: Tokens.iconSize.big //qmllint disable missing-property
        }

        CavaVisualizer {
            visible: root.layout === Music.Visualizer
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignVCenter
            position: "center"
            Layout.preferredWidth: 30
        }

        SText {
            visible: !(root.layout === Music.Visualizer)
            Layout.maximumWidth: Utils.s(Tokens.maxTextSize)
            text: root.shownSong !== "" ? root.shownSong : root.noMedia ? "No media" : "Unknown"
            color: Colors.on_surface
            elide: Text.ElideRight
        }

        SText {
            Layout.maximumWidth: Utils.s(Tokens.maxAltTextSize)
            text: root.shownArtist
            alt: true
            elide: Text.ElideRight
            visible: text !== "" && !(root.layout === Music.Visualizer)
        }
    }

    Behavior on implicitWidth {
        Settle {}
    }
}
