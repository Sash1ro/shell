pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.components

import "./shared"

MediaBase {
    id: root

    pageWidth: Utils.s(450)

    pageDelegate: PlayerPage {
        id: page
        popupCurrent: root.isCurrent
        currentIndex: root.currentIndex
        pageWidth: root.pageWidth
        showThumbnail: true

        readonly property bool wantsLyrics: popupCurrent && isCurrentPage
        readonly property string trackKey: songTitle + "|" + songArtist

        onShouldBeLoadedChanged: shouldBeLoaded ? Cava.start() : Cava.stop()
        onWantsLyricsChanged: if (wantsLyrics)
            lyricsTimer.restart()
        onTrackKeyChanged: if (wantsLyrics)
            lyricsTimer.restart()
        Component.onCompleted: if (wantsLyrics)
            lyricsTimer.restart()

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
            position: "center"
        }
    }
}
