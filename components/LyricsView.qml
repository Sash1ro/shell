pragma ComponentBehavior: Bound

import QtQuick

import qs.config
import qs.services
import qs.components
import qs.animations

Item {
    id: root

    required property bool active
    required property real position
    property bool canSeek: true
    property real fontSize: Tokens.fontSize.huge //qmllint disable missing-property

    signal seekRequested(real position)

    readonly property bool synced: Lyrics.lines.length > 0
    readonly property string status: Lyrics.loading ? "..." : Lyrics.error
    readonly property int lyricIndex: active ? Lyrics.indexAt(position) : -1

    SText {
        anchors.centerIn: parent
        visible: root.status !== "" && root.active
        text: root.status
        size: root.fontSize
    }

    ListView {
        id: lyricList
        anchors.fill: parent
        clip: true
        visible: root.status === "" && root.active
        spacing: Utils.s(Tokens.spacing.small) //qmllint disable missing-property

        model: root.synced ? Lyrics.lines : Lyrics.plainLyrics.split("\n")

        interactive: !root.synced
        currentIndex: root.synced ? Math.max(0, root.lyricIndex) : -1
        highlightRangeMode: root.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        preferredHighlightBegin: height * 0.3
        preferredHighlightEnd: height * 0.3
        highlightMoveDuration: 450
        highlightMoveVelocity: -1

        delegate: Item {
            id: line
            required property var modelData
            required property int index

            readonly property string lineText: root.synced ? modelData.text : modelData
            readonly property int dist: Math.abs(index - root.lyricIndex)
            readonly property bool isCurrentLine: root.synced && index === root.lyricIndex

            width: ListView.view.width
            height: txt.implicitHeight + Utils.s(14)

            opacity: !root.synced ? 0.9 : isCurrentLine ? 1 : Math.max(0.12, 0.45 - dist * 0.1)
            transformOrigin: Item.Left

            Behavior on opacity {
                Fade {}
            }

            SText {
                id: txt
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Utils.s(8)
                anchors.rightMargin: Utils.s(8)
                wrapMode: Text.WordWrap
                text: line.lineText === "" ? "♪" : line.lineText
                color: Colors.on_surface
                size: !root.synced || line.isCurrentLine ? root.fontSize : root.fontSize * 0.88

                Behavior on size {
                    Settle {}
                }
            }

            SMArea {
                enabled: root.synced && root.canSeek
                onLeftClicked: root.seekRequested(line.modelData.t)
            }
        }
    }
}
