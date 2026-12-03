pragma ComponentBehavior: Bound

import qs.config
import qs.services
import qs.components

import "./shared"

MediaBase {
    id: root

    pageWidth: Utils.s(250)

    pageDelegate: PlayerPage {
        id: page
        popupCurrent: root.isCurrent
        currentIndex: root.currentIndex
        pageWidth: root.pageWidth

        topContent: LoadedImage {
            anchors.fill: parent
            fill: false
            load: page.isCurrentPage && page.shouldBeLoaded
            rounded: true
            fallbackIcon: "equalizer"
            radius: Utils.s(Tokens.radius.small) //qmllint disable missing-property
            imgSource: page.songArt
        }

        leftActions: IconButton {
            icon: "queue_music"
            onLeftClicked: PopupService.toggleOrigin("lyrics", root.targetScreen)
        }
    }
}
