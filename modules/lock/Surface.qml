pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import qs.services
import qs.config
import qs.components
import qs.animations

Item {
    id: root

    required property Context context
    required property ShellScreen targetScreen
    required property bool lockStatus

    function validate() {
        root.context.currentText = box.text;
        root.context.unlock();
    }

    Component.onCompleted: Qt.callLater(() => {
        bg.scale = 1.2;
        content.opacity = 1;
    })

    HoverHandler {
        id: hover
    }

    Loader {
        active: Lock.locked
        anchors.fill: parent

        Image {
            id: bg

            source: Cache.theme.wallpaper.path  //qmllint disable missing-property
            sourceSize: Qt.size(root.targetScreen.width, root.targetScreen.height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
        }
    }

    MultiEffect {
        id: blurredBg

        anchors.fill: parent
        source: bg
        visible: Lock.locked && bg.status === Image.Ready
        blurEnabled: visible
        blur: 1
        blurMax: 64

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.5
        }
    }

    Item {
        id: content

        anchors.fill: parent
        opacity: 0
        visible: hover.hovered

        onVisibleChanged: opacity = visible ? 1 : 0

        Behavior on opacity {
            Fade {}
        }

        ColumnLayout {
            visible: Media.isPlaying
            anchors.centerIn: parent
            spacing: 0

            LoadedImage {
                gif: true
                Layout.preferredHeight: 300
                Layout.preferredWidth: 300
                Layout.alignment: Qt.AlignHCenter
                fill: false
                rounded: true
                radius: Tokens.radius.normal //qmllint disable missing-property
                imgSource: Media.currentPlayer.trackArtUrl ?? ""
            }

            SText {
                Layout.topMargin: 20
                Layout.maximumWidth: 200
                Layout.alignment: Qt.AlignHCenter
                text: Media.currentPlayer.trackTitle ?? "Unknown"
            }
            SText {
                Layout.maximumWidth: 200
                Layout.alignment: Qt.AlignHCenter
                text: Media.currentPlayer.trackArtist ?? "Unknown"
            }
        }

        Column {
            anchors.top: parent.top
            anchors.margins: 40
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 5

            SText {
                id: clock

                anchors.horizontalCenter: parent.horizontalCenter
                text: Time.time
                size: 85
            }

            SText {
                id: date

                anchors.horizontalCenter: parent.horizontalCenter
                text: Time.date
                size: 25
            }
        }

        SButton {
            fixedAspectRatio: false
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 10
            text: "unlock"
            onClick: root.context.unlocked()
        }

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.margins: 30
            implicitHeight: loginrow.implicitHeight + 18 * 2
            implicitWidth: loginrow.implicitWidth + 18 * 2

            color: Colors.bg
            radius: height / 2

            RowLayout {
                id: loginrow

                anchors.centerIn: parent
                spacing: 20

                LoadedImage {
                    id: imageLoader

                    fill: false
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                    Layout.preferredHeight: 60
                    Layout.preferredWidth: 60
                    imgSource: Cache.display.user.avatar
                    load: Lock.locked
                    radius: height / 2
                    rounded: true
                }

                Rectangle {
                    id: rectcontent

                    Layout.alignment: Qt.AlignHCenter
                    implicitHeight: textRow.implicitHeight + 8 * 2
                    implicitWidth: textRow.implicitWidth + 8 * 2
                    color: Colors.surface_container
                    radius: height / 2

                    RowLayout {
                        id: textRow

                        anchors.centerIn: parent
                        anchors.margins: 10
                        spacing: 8

                        TextIcon {
                            id: lockIcon

                            Layout.alignment: Qt.AlignCenter
                            text: root.context.unlocking ? "lock_open" : "lock"
                        }

                        // STextField {
                        //     id: box
                        //     focus: true
                        //     transparent: true
                        //     echoMode: TextInput.Password
                        //     inputMethodHints: Qt.ImhSensitiveData
                        //     Layout.alignment: Qt.AlignCenter
                        //     Layout.preferredWidth: 250
                        //     transformOrigin: Item.Center
                        //     placeholderText: SysInfo.username

                        //     onTextChanged: () => {
                        //         if (text != "") {
                        //             root.context.showFail = false;
                        //         }
                        //     }

                        //     onAccepted: () => {
                        //         root.validate();
                        //     }

                        //     Connections {
                        //         target: root.context

                        //         function onUnlockingChanged() {
                        //             if (root.context.unlocking === false) {
                        //                 box.text = "";
                        //             }
                        //         }

                        //         function onPamSuccess() {
                        //             lockIcon.text = "lock_open_right";
                        //             bg.scale = 1;
                        //             content.opacity = 0;
                        //             delay.restart();
                        //         }
                        //     }

                        //     Timer {
                        //         id: delay
                        //         interval: 200
                        //         onTriggered: {
                        //             root.context.unlocked();
                        //             console.log("unlock successfully");
                        //         }
                        //     }

                        //     Behavior on implicitWidth {
                        //         Resize {}
                        //     }
                        // }

                        TextIcon {
                            Layout.alignment: Qt.AlignCenter
                            text: box.echoMode === TextInput.Password ? "visibility" : "visibility_off"

                            SMArea {
                                onClicked: box.echoMode === TextInput.Password ? box.echoMode = TextInput.Normal : box.echoMode = TextInput.Password
                            }
                        }
                    }
                }

                SButton {
                    icon: "arrow_forward"
                    onClick: root.validate()
                }
            }
        }
    }
}
