pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.animations
import qs.services
import qs.components
import qs.config

Scope {
    Variants {
        id: main

        model: Quickshell.screens

        delegate: PanelWindow {
            id: root

            required property ShellScreen modelData
            property bool tinted: Cache.theme.wallpaper.tinted
            property real tintAmount: tinted ? 0.8 : 0
            property int transition: Cache.theme.wallpaper.transition

            Behavior on tintAmount {
                Settle {}
            }

            screen: modelData
            color: Colors.surface
            aboveWindows: false
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "quickshell-background"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            anchors {
                left: true
                right: true
                bottom: true
                top: true
            }

            Loader {
                anchors.fill: parent
                active: stage.front.status !== Image.Ready
                sourceComponent: Item {
                    anchors.fill: parent

                    Row {
                        spacing: Utils.s(Tokens.spacing.huge)
                        anchors.centerIn: parent

                        TextIcon {
                            id: loadingIcon

                            anchors.verticalCenter: parent.verticalCenter
                            size: 60
                            text: stage.back.status === Image.Error ? "broken_image" : "refresh"

                            Loading {
                                target: loadingIcon
                                running: stage.back.status === Image.Loading
                            }
                        }

                        SText {
                            anchors.verticalCenter: parent.verticalCenter
                            size: Tokens.fontSize.xxl
                            text: stage.back.status === Image.Error ? "No Wallpaper !!!" : "Loading wallpaper"
                        }
                    }
                }
            }

            Item {
                id: stage

                property string path: Cache.theme.wallpaper.path
                property WallLayer front: layerA
                property WallLayer back: layerB
                property bool animating: false

                anchors.fill: parent
                clip: true

                layer.enabled: root.tintAmount > 0
                layer.effect: MultiEffect {
                    colorization: root.tintAmount
                    colorizationColor: Colors.primary
                }

                onPathChanged: load()
                Component.onCompleted: load()

                function load(): void {
                    if (!path)
                        return;
                    if (animating)
                        settle();
                    back.source = "";
                    back.source = path;
                }

                function settle(): void {
                    front.finish();
                    back.hide();
                    back.source = "";
                    animating = false;
                }

                function reveal(): void {
                    const incoming = back;
                    const outgoing = front;
                    outgoing.z = 0;
                    incoming.z = 1;
                    front = incoming;
                    back = outgoing;
                    animating = true;
                    incoming.show();
                }

                function done(): void {
                    animating = false;
                    back.hide();
                    back.source = "";
                }

                WallLayer {
                    id: layerA

                    targetSize: Qt.size(root.screen.width, root.screen.height)
                    transition: root.transition
                    onLoaded: {
                        if (stage.back === layerA)
                            stage.reveal();
                    }
                    onShown: {
                        if (stage.front === layerA)
                            stage.done();
                    }
                }

                WallLayer {
                    id: layerB

                    targetSize: Qt.size(root.screen.width, root.screen.height)
                    transition: root.transition
                    onLoaded: {
                        if (stage.back === layerB)
                            stage.reveal();
                    }
                    onShown: {
                        if (stage.front === layerB)
                            stage.done();
                    }
                }
            }
        }
    }
}
