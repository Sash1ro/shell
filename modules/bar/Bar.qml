pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

import qs.components
import qs.config
import qs.services
import qs.animations
import "./widgets"

Variants {
    model: Quickshell.screens
    Scope {
        id: scope
        required property ShellScreen modelData

        ShellSurface {
            id: barWindow
            name: `bar-${screen.name}`
            screen: scope.modelData

            readonly property string position: "top"
            readonly property bool vertical: position === "left" || position === "right"
            readonly property real barHeight: Utils.s(Cache.bar.height) //qmllint disable missing-property
            readonly property real shadowPad: 32
            readonly property int dirX: position === "left" ? 1 : position === "right" ? -1 : 0
            readonly property int dirY: position === "top" ? 1 : position === "bottom" ? -1 : 0
            readonly property real defSpacing: Utils.s(Tokens.spacing.medium) //qmllint disable missing-property

            implicitWidth: vertical ? barHeight + shadowPad : 0
            implicitHeight: vertical ? 0 : barHeight + shadowPad
            exclusiveZone: barHeight

            WlrLayershell.layer: WlrLayer.Overlay

            Component.onCompleted: PopupService.bars.push(barWindow)

            aboveWindows: true
            anchors.left: vertical ? position === "left" : true
            anchors.right: vertical ? position === "right" : true
            anchors.top: vertical ? true : position === "top"
            anchors.bottom: vertical ? true : position === "bottom"
            color: "transparent"

            mask: Region {
                item: content
            }

            HoverHandler {
                id: hover
            }

            BarPopup {
                targetScreen: scope.modelData
                bar: barWindow
            }

            readonly property bool hidden: {
                let win = ToplevelManager.activeToplevel;

                if (hover.hovered || PopupService.open)
                    return false;
                if (!win || !win.fullscreen)
                    return false;

                let screens = win.screens; //qmllint disable unresolved-type
                if (!screens || screens.length === 0) //qmllint disable missing-property
                    return true;

                for (let screen of screens) {
                    if (screen === barWindow.screen)
                        return true;
                }

                return false;
            }

            Component {
                id: leftRow
                Row {
                    spacing: barWindow.defSpacing

                    Icon {
                        bar: barWindow
                        targetScreen: barWindow.screen
                    }

                    Workspaces {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }

                    Music {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                }
            }

            Component {
                id: centerRow
                Row {
                    spacing: barWindow.defSpacing
                    Clock {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                }
            }

            Component {
                id: rightRow
                Row {
                    spacing: Utils.s(Tokens.spacing.small) //qmllint disable missing-property
                    Tray {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                    Connectivity {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                    Bluetooth {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                    Volume {
                        bar: barWindow
                        targetScreen: barWindow.screen //qmllint disable missing-type
                    }
                }
            }

            Component {
                id: leftColumn
                Column {
                    spacing: Utils.s(18)
                }
            }

            Component {
                id: centerColumn
                Column {}
            }

            Component {
                id: rightColumn
                Column {}
            }

            Item {
                id: content
                width: barWindow.vertical ? barWindow.barHeight : parent.width
                height: barWindow.vertical ? parent.height : barWindow.barHeight

                x: {
                    if (barWindow.position === "left")
                        return barWindow.hidden ? -width : 0;
                    if (barWindow.position === "right")
                        return parent.width - width + (barWindow.hidden ? width : 0);
                    return 0;
                }

                y: {
                    if (barWindow.position === "top")
                        return barWindow.hidden ? -height + 5 : 0;
                    if (barWindow.position === "bottom")
                        return parent.height - height + (barWindow.hidden ? height - 5 : 0);
                    return 0;
                }

                opacity: barWindow.hidden ? 0 : 1

                Behavior on opacity {
                    Fade {}
                }

                Behavior on x {
                    Reposition {}
                }

                Behavior on y {
                    Reposition {}
                }

                Item {
                    id: shadowClip
                    clip: true

                    x: barWindow.position === "left" ? content.width : barWindow.position === "right" ? -barWindow.shadowPad : 0
                    y: barWindow.position === "top" ? content.height : barWindow.position === "bottom" ? -barWindow.shadowPad : 0
                    width: barWindow.vertical ? barWindow.shadowPad : content.width
                    height: barWindow.vertical ? content.height : barWindow.shadowPad

                    Item {
                        id: caster
                        width: barWindow.vertical ? content.width : shadowClip.width + 120
                        height: barWindow.vertical ? shadowClip.height + 120 : content.height

                        x: barWindow.position === "left" ? -content.width : barWindow.position === "right" ? shadowClip.width : -60
                        y: barWindow.position === "top" ? -content.height : barWindow.position === "bottom" ? shadowClip.height : -60

                        Rectangle {
                            id: casterRect
                            anchors.fill: parent
                            color: Colors.shadow
                            visible: false
                            layer.enabled: true
                        }

                        MultiEffect {
                            anchors.fill: parent
                            source: casterRect
                            shadowEnabled: true
                            shadowColor: Colors.shadow
                            shadowOpacity: 0.26
                            shadowBlur: 1.0
                            shadowHorizontalOffset: 6 * barWindow.dirX
                            shadowVerticalOffset: 6 * barWindow.dirY
                        }

                        MultiEffect {
                            anchors.fill: parent
                            source: casterRect
                            shadowEnabled: true
                            shadowColor: Colors.shadow
                            shadowOpacity: 0.14
                            shadowBlur: 0.4
                            shadowHorizontalOffset: 1 * barWindow.dirX
                            shadowVerticalOffset: 1 * barWindow.dirY
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Colors.getBg()
                }

                Loader {
                    sourceComponent: barWindow.vertical ? leftColumn : leftRow
                    anchors.left: barWindow.vertical ? undefined : content.left
                    anchors.leftMargin: Utils.s(8)
                    anchors.top: barWindow.vertical ? content.top : undefined
                    anchors.topMargin: Utils.s(8)
                    anchors.verticalCenter: barWindow.vertical ? undefined : content.verticalCenter
                    anchors.horizontalCenter: barWindow.vertical ? content.horizontalCenter : undefined
                }

                Loader {
                    sourceComponent: barWindow.vertical ? centerColumn : centerRow
                    anchors.centerIn: content
                }

                Loader {
                    sourceComponent: barWindow.vertical ? rightColumn : rightRow

                    anchors.right: barWindow.vertical ? undefined : content.right
                    anchors.rightMargin: Utils.s(8)
                    anchors.bottom: barWindow.vertical ? content.bottom : undefined
                    anchors.bottomMargin: Utils.s(8)
                    anchors.verticalCenter: barWindow.vertical ? undefined : content.verticalCenter
                    anchors.horizontalCenter: barWindow.vertical ? content.horizontalCenter : undefined
                }
            }
        }
    }
}
