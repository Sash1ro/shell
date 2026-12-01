import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.services
import qs.animations

Scope {
    Variants {
        id: main
        model: Quickshell.screens

        delegate: PanelWindow {
            id: root
            required property var modelData

            screen: modelData

            color: "transparent"
            aboveWindows: false
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "hyprlab-background"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            anchors {
                left: true
                right: true
                bottom: true
                top: true
            }

            Item {
                anchors.fill: parent
                clip: true

                Image {
                    id: wallpaper
                    anchors.fill: parent
                    source: Cache.theme.wallpaper.path //qmllint disable missing-property
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(root.width, root.height)

                    opacity: 0
                    visible: opacity > 0

                    onStatusChanged: {
                        if (status === Image.Ready) {
                            opacityAnimator.restart();
                        }
                    }

                    SequentialAnimation {
                        id: opacityAnimator
                        Fade {
                            target: wallpaper
                            properties: "opacity"
                            from: 0
                            to: 1
                            duration: 500
                        }
                    }
                }
            }
        }
    }
}
