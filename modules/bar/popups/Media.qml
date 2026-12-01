pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Mpris
import qs.config
import qs.services
import qs.components

Item {
    id: root

    readonly property int innerPopupWidth: Utils.s(250)
    readonly property int innerPopupHeight: Utils.s(400)

    implicitWidth: Math.ceil(layout.implicitWidth)
    implicitHeight: Math.ceil(layout.implicitHeight)

    SwipeView {
        id: layout

        clip: true
        spacing: Utils.s(10)
        anchors.fill: parent

        implicitWidth: root.innerPopupWidth
        implicitHeight: root.innerPopupHeight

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
                readonly property DesktopEntry app: App.getEntry(modelData.desktopEntry)
                readonly property string icon: Quickshell.iconPath(app?.icon ?? "", "application-x-executable")
                property real pos: 0

                property real currentPos: modelData.position

                readonly property real displayPosition: songSlider.pressed ? songSlider.value * modelData.length : currentPos

                Timer {
                    interval: 500
                    repeat: true
                    running: player.modelData.playbackState === MprisPlaybackState.Playing && !songSlider.pressed && player.visible
                    onTriggered: player.currentPos = player.modelData.position
                }

                Connections {
                    target: player.modelData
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
                    anchors.fill: parent
                    spacing: Utils.s(Tokens.spacing.normal)

                    LoadedImage {
                        fill: false
                        Layout.preferredHeight: width
                        Layout.fillWidth: true
                        rounded: true
                        fallbackIcon: "equalizer"
                        radius: Utils.s(Tokens.radius.small)
                        imgSource: player.modelData.trackArtUrl
                    }

                    RowLayout {
                        Layout.preferredWidth: baseLayout.width

                        ColumnLayout {
                            spacing: Utils.s(2)
                            Layout.fillWidth: true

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

                        IconImageButton {
                            icon: player.icon
                            Layout.alignment: Qt.AlignRight
                            iconSize: Utils.s(Tokens.iconSize.big)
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
                                size: Tokens.fontSize.small
                                text: Utils.formatTime(player.displayPosition)
                            }

                            SText {
                                alt: true
                                Layout.alignment: Qt.AlignRight
                                visible: text !== ""
                                size: Tokens.fontSize.small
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
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter

                                IconButton {
                                    icon: "queue_music"
                                }
                            }
                        }

                        Row {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Utils.s(Tokens.spacing.verySmall)

                            IconButton {
                                icon: "skip_previous"
                                enabled: player.modelData.canGoPrevious
                                opacity: enabled ? 1 : 0.35
                                iconSize: Tokens.iconSize.xl
                                onLeftClicked: Media.previous(player.modelData)
                            }

                            IconButton {
                                icon: Media.getPlayIcon(player.modelData)
                                enabled: player.modelData.canTogglePlaying
                                fill: true
                                iconSize: Tokens.iconSize.xl
                                onLeftClicked: Media.playPause(player.modelData)
                            }

                            IconButton {
                                icon: "skip_next"
                                enabled: player.modelData.canGoNext
                                opacity: enabled ? 1 : 0.35
                                iconSize: Tokens.iconSize.xl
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
}
