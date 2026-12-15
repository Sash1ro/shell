pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import "./shared"

MediaBase {
    id: root

    function syncCava(): void {
        Cava.setActive("lyrics-popup", root.isCurrent && PopupService.open);
    }

    pageWidth: Utils.s(450)
    Component.onCompleted: syncCava()
    onIsCurrentChanged: syncCava()

    pageDelegate: PlayerPage {
        id: page

        readonly property bool wantsLyrics: popupCurrent && isCurrentPage
        readonly property string trackKey: songTitle + "|" + songArtist

        popupCurrent: root.isCurrent
        currentIndex: root.currentIndex
        pageWidth: root.pageWidth
        showThumbnail: true

        onWantsLyricsChanged: if (wantsLyrics)
            lyricsTimer.restart()
        onTrackKeyChanged: if (wantsLyrics)
            lyricsTimer.restart()
        Component.onCompleted: {
            if (wantsLyrics)
                lyricsTimer.restart();
        }

        topContent: [
            LyricsView {
                anchors.fill: parent
                active: page.isCurrentPage && page.shouldBeLoaded
                position: page.displayPosition
                canSeek: page.modelData.canSeek
                onSeekRequested: pos => page.seekTo(pos)
            },
            Timer {
                id: lyricsTimer

                interval: 300
                onTriggered: if (page.wantsLyrics)
                    Lyrics.fetch(page.songTitle, page.songArtist, page.songDuration)
            }
        ]

        leftActions: CavaVisualizer {
            width: 30
            position: "center"
        }
    }

    Connections {
        function onOpenChanged(): void {
            root.syncCava();
        }

        target: PopupService
    }
}
