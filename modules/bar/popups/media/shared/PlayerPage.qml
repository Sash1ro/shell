pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services
import Quickshell.Services.Mpris

Item {
    id: page

    required property MprisPlayer modelData
    required property int index

    property bool popupCurrent: false
    property int currentIndex: 0
    property real pageWidth: Utils.s(250)
    property bool showThumbnail: false
    property bool compact: false

    property alias topContent: topSlot.data
    property alias leftActions: leftSlot.data

    readonly property DesktopEntry app: Apps.getEntry(modelData.desktopEntry)
    readonly property string icon: Apps.getIcon(app)

    readonly property string songTitle: modelData.trackTitle ?? ""
    readonly property string songArtist: modelData.trackArtist ?? ""
    readonly property string songArt: modelData.trackArtUrl ?? ""
    readonly property double songDuration: modelData.length ?? 0.0

    property real currentPos: modelData.position

    readonly property real displayPosition: songSlider.pressed ? songSlider.value * songDuration : currentPos
    readonly property bool isCurrentPage: currentIndex === index
    readonly property bool playing: !(modelData.playbackState === MprisPlaybackState.Stopped)
    readonly property bool shouldBeLoaded: page.visible && popupCurrent && PopupService.open
    readonly property bool shouldBeShown: playing && !songSlider.pressed && shouldBeLoaded

    function seekTo(pos: real): void {
        currentPos = pos;
        Media.seek(pos, modelData);
    }

    implicitWidth: pageWidth
    implicitHeight: baseLayout.implicitHeight

    Timer {
        interval: 500
        repeat: true
        running: page.shouldBeShown
        onTriggered: page.currentPos = page.modelData.position
    }

    Connections {
        function onPositionChanged() {
            if (!songSlider.pressed)
                page.currentPos = page.modelData.position;
        }
        function onTrackTitleChanged() {
            page.currentPos = 0;
        }

        target: page.modelData
        enabled: page.shouldBeShown
    }

    ColumnLayout {
        id: baseLayout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Utils.s(Tokens.spacing.normal) //qmllint disable missing-property

        Item {
            id: topSlot

            visible: !page.compact
            Layout.fillWidth: true
            Layout.preferredHeight: width
        }

        RowLayout {
            Layout.preferredWidth: baseLayout.width

            RowLayout {
                Layout.fillWidth: true

                LoadedImage {
                    visible: page.showThumbnail
                    fill: false
                    load: page.showThumbnail && page.isCurrentPage && page.shouldBeLoaded
                    Layout.preferredWidth: height
                    Layout.fillHeight: true
                    rounded: true
                    fallbackIcon: page.playing ? "equalizer" : "sentiment_stressed"
                    radius: Utils.s(Tokens.radius.small) //qmllint disable missing-property
                    imgSource: page.songArt
                }

                ColumnLayout {
                    spacing: Utils.s(2)
                    Layout.fillWidth: true

                    SText {
                        Layout.maximumWidth: Math.ceil(baseLayout.width * 0.7)
                        text: page.playing ? page.songTitle : qsTr("Noting is playing")
                    }
                    SText {
                        alt: true
                        Layout.maximumWidth: Math.ceil(baseLayout.width * 0.7)
                        text: page.playing ? page.songArtist : qsTr("Choose a song !!")
                    }
                }
            }

            IconImageButton {
                icon: page.icon
                visible: page.isCurrentPage && page.shouldBeLoaded
                Layout.alignment: Qt.AlignRight
                iconSize: Utils.s(Tokens.iconSize.big) //qmllint disable missing-property
                onLeftClicked: Media.focus(page.modelData)
            }
        }

        Column {
            spacing: Utils.s(2)

            SSlider {
                id: songSlider

                anchors.horizontalCenter: parent.horizontalCenter
                width: baseLayout.width
                enabled: page.modelData.canSeek && page.songDuration > 0
                value: page.songDuration > 0 ? Math.min(1, Math.max(0, page.currentPos / page.songDuration)) : 0

                onPressedChanged: {
                    Media.seeking = pressed;
                    if (!pressed)
                        page.seekTo(value * page.songDuration);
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
                    text: Utils.formatTime(page.displayPosition)
                }
                SText {
                    alt: true
                    Layout.alignment: Qt.AlignRight
                    visible: text !== ""
                    size: Tokens.fontSize.small //qmllint disable missing-property
                    text: Utils.formatTime(page.songDuration)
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
                implicitHeight: leftSlot.implicitHeight

                Row {
                    id: leftSlot

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                Layout.alignment: Qt.AlignVCenter
                spacing: Utils.s(Tokens.spacing.verySmall) //qmllint disable missing-property

                IconButton {
                    icon: "skip_previous"
                    enabled: page.modelData.canGoPrevious
                    opacity: enabled ? 1 : 0.35
                    iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                    onLeftClicked: Media.previous(page.modelData)
                }
                IconButton {
                    icon: Media.getPlayIcon(page.modelData)
                    enabled: page.modelData.canTogglePlaying
                    fill: true
                    iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                    onLeftClicked: Media.playPause(page.modelData)
                }
                IconButton {
                    icon: "skip_next"
                    enabled: page.modelData.canGoNext
                    opacity: enabled ? 1 : 0.35
                    iconSize: Tokens.iconSize.xl //qmllint disable missing-property
                    onLeftClicked: Media.next(page.modelData)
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
                        visible: page.modelData.shuffleSupported
                        opacity: page.modelData.shuffle ? 1 : 0.4
                        onLeftClicked: Media.toggleShuffle(page.modelData)
                    }
                    IconButton {
                        icon: page.modelData.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                        visible: page.modelData.loopSupported
                        opacity: page.modelData.loopState === MprisLoopState.None ? 0.4 : 1
                        onLeftClicked: Media.toggleLoop(page.modelData)
                    }
                }
            }
        }
    }
}
