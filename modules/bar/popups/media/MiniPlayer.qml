pragma ComponentBehavior: Bound

import QtQuick

import qs.config
import qs.enums
import qs.services
import qs.components

import "./shared"

MediaBase {
    id: root

    property bool compact: false

    pageWidth: compact ? Utils.s(300) : Utils.s(250)

    pageDelegate: PlayerPage {
        id: page

        popupCurrent: root.isCurrent
        currentIndex: root.currentIndex
        pageWidth: root.pageWidth
        showThumbnail: root.compact
        compact: root.compact

        topContent: LoadedImage {
            anchors.fill: parent
            visible: !root.compact
            fill: false
            load: visible && page.isCurrentPage && page.shouldBeLoaded
            rounded: true
            fallbackIcon: page.playing ? "equalizer" : "sentiment_stressed"
            radius: Utils.s(Tokens.radius.small) //qmllint disable missing-property
            imgSource: page.songArt
        }

        leftActions: IconButton {
            icon: "queue_music"
            onLeftClicked: PopupService.toggle(PopupId.Lyrics, null, root.targetScreen)
        }
    }
}
