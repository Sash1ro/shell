pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Mpris
import qs.config
import qs.services
import qs.components

PopupContent {
    id: root

    implicitWidth: Math.ceil(layout.implicitWidth)
    implicitHeight: Math.ceil(layout.implicitHeight + indic.height)

    SwipeView {
        id: layout

        clip: true
        spacing: Utils.s(10)
        anchors.fill: parent
        implicitWidth: Utils.s(450)
        implicitHeight: currentItem ? currentItem.implicitHeight : 0
        currentIndex: getCurrentIndex()

        function getCurrentIndex(): int {
            return rep.model.indexOf(Media.currentPlayer);
        }

        Repeater {
            id: rep
            model: Media.getPlayers()

            delegate: Item {
                id: player
                required property MprisPlayer modelData
                required property int index
                readonly property DesktopEntry app: App.getEntry(modelData.desktopEntry)
                readonly property string icon: Quickshell.iconPath(app?.icon ?? "", "application-x-executable")

                property real currentPos: modelData.position

                readonly property real displayPosition: songSlider.pressed ? songSlider.value * modelData.length : currentPos
                readonly property bool shouldBeLoaded: player.visible && root.isCurrent && PopupService.open
                readonly property bool shouldBeShown: player.modelData.playbackState === MprisPlaybackState.Playing && !songSlider.pressed && player.shouldBeLoaded

                property bool isCurrent: root.isCurrent
                property int currentIndex: layout.currentIndex
                readonly property bool isCurrentPage: currentIndex === index
                readonly property bool wantsLyrics: isCurrent && isCurrentPage
                readonly property string trackKey: modelData.trackTitle + "|" + modelData.trackArtist

                onShouldBeLoadedChanged: shouldBeLoaded ? Cava.start() : Cava.stop()
                onWantsLyricsChanged: if (wantsLyrics)
                    lyricsTimer.restart()
                onTrackKeyChanged: if (wantsLyrics)
                    lyricsTimer.restart()
                Component.onCompleted: if (wantsLyrics)
                    lyricsTimer.restart()

                Timer {
                    id: lyricsTimer
                    interval: 300
                    onTriggered: if (player.wantsLyrics)
                        Lyrics.fetch(player.modelData)
                }

                readonly property int lyricIndex: isCurrentPage ? Lyrics.indexAt(displayPosition) : -1

                implicitWidth: layout.implicitWidth
                implicitHeight: baseLayout.implicitHeight

                Timer {
                    interval: 500
                    repeat: true
                    running: player.shouldBeShown
                    onTriggered: player.currentPos = player.modelData.position
                }

                Connections {
                    target: player.modelData
                    enabled: player.shouldBeShown
                    function onPositionChanged() {
                        if (!songSlider.pressed) {
                            player.currentPos = player.modelData.position;
                        }
                    }
                    function onTrackTitleChanged() {
                        player.currentPos = 0;
                    }
                }

                ColumnLayout {
                    id: baseLayout
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    spacing: Utils.s(Tokens.spacing.normal) //qmllint disable missing-property

                    LyricsView {
                        id: lyricsArea
                        Layout.preferredHeight: width
                        Layout.fillWidth: true
                        active: player.isCurrentPage && player.shouldBeLoaded
                        position: player.displayPosition
                        canSeek: player.modelData.canSeek
                        onSeekRequested: pos => {
                            player.currentPos = pos;
                            Media.seek(pos, player.modelData);
                        }
                    }

                    RowLayout {
                        Layout.preferredWidth: baseLayout.width

                        RowLayout {
                            Layout.fillWidth: true

                            LoadedImage {
                                fill: false
                                load: player.isCurrentPage && player.shouldBeLoaded
                                Layout.preferredWidth: height
                                Layout.fillHeight: true
                                rounded: true
                                fallbackIcon: "equalizer"
                                radius: Utils.s(Tokens.radius.small) //qmllint disable missing-property
                                imgSource: player.modelData.trackArtUrl
                            }

                            ColumnLayout {
                                spacing: Utils.s(2)

                                SText {
                                    Layout.maximumWidth: Math.ceil(baseLayout.width * 0.7)
                                    text: player.modelData.trackTitle ?? "Unknown"
                                }

                                SText {
                                    alt: true
                                    Layout.maximumWidth: Math.ceil(baseLayout.width * 0.7)
                                    text: player.modelData.trackArtist ?? ""
                                }
                            }
                        }

                        IconImageButton {
                            icon: player.icon
                            visible: player.isCurrentPage && player.shouldBeLoaded
                            Layout.alignment: Qt.AlignRight
                            iconSize: Utils.s(Tokens.iconSize.big) //qmllint disable missing-property
                            onLeftClicked: Media.focus(player.modelData)
                        }
                    }

                    Column {
                        spacing: Utils.s(2)

                        SSlider {
                            id: songSlider
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: baseLayout.width
                            enabled: player.modelData.canSeek && player.modelData.length > 0
                            value: player.modelData.length > 0 ? Math.min(1, Math.max(0, player.currentPos / player.modelData.length)) : 0

                            onPressedChanged: {
                                Media.seeking = pressed;
                                if (!pressed) {
                                    const targetPos = value * player.modelData.length;
                                    player.currentPos = targetPos;
                                    Media.seek(targetPos, player.modelData);
                                }
                            }
                        }

                        RowLayout {
                            width: baseLayout.width

                            SText {
                                alt: true
                                Layout.alignment: Qt.AlignLeft
                                Layout.fillWidth: true
                                visible: text !== ""
                                size: Tokens.fontSize.small //qmllint disable missing-property
                                text: Utils.formatTime(player.displayPosition)
                            }

                            SText {
                                alt: true
                                Layout.alignment: Qt.AlignRight
                                visible: text !== ""
                                size: Tokens.fontSize.small //qmllint disable missing-property
                                text: Utils.formatTime(player.modelData.length)
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignBottom
                        spacing: 0

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: leftRow.implicitHeight

                            Row {
                                id: leftRow

                                CavaVisualizer {
                                    position: "center"
                                }
                            }
                        }

                        Row {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Utils.s(Tokens.spacing.verySmall) //qmllint disable missing-property

                            IconButton {
                                icon: "skip_previous"
                                enabled: player.modelData.canGoPrevious
                                opacity: enabled ? 1 : 0.35
                                iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                                onLeftClicked: Media.previous(player.modelData)
                            }

                            IconButton {
                                icon: Media.getPlayIcon(player.modelData)
                                enabled: player.modelData.canTogglePlaying
                                fill: true
                                iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                                onLeftClicked: Media.playPause(player.modelData)
                            }

                            IconButton {
                                icon: "skip_next"
                                enabled: player.modelData.canGoNext
                                opacity: enabled ? 1 : 0.35
                                iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                                onLeftClicked: Media.next(player.modelData)
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: rightRow.implicitHeight

                            Row {
                                id: rightRow
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter

                                IconButton {
                                    icon: "shuffle"
                                    visible: player.modelData.shuffleSupported
                                    opacity: player.modelData.shuffle ? 1 : 0.4
                                    onLeftClicked: Media.toggleShuffle(player.modelData)
                                }

                                IconButton {
                                    icon: player.modelData.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                                    visible: player.modelData.loopSupported
                                    opacity: player.modelData.loopState === MprisLoopState.None ? 0.4 : 1
                                    onLeftClicked: Media.toggleLoop(player.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    SPageIndicator {
        id: indic
        current: layout.currentIndex
        length: layout.count
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        onClicked: i => layout.currentIndex = i
    }
}
