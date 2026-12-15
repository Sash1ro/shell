pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

import qs.components
import qs.config
import qs.enums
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

            readonly property int position: GlobalState.barPosition
            readonly property bool vertical: position === BarPosition.Left || position === BarPosition.Right
            readonly property real barHeight: Utils.s(Cache.bar.height) //qmllint disable missing-property
            readonly property real shadowPad: 32
            readonly property int dirX: position === BarPosition.Left ? 1 : position === BarPosition.Right ? -1 : 0
            readonly property int dirY: position === BarPosition.Top ? 1 : position === BarPosition.Bottom ? -1 : 0
            readonly property real defSpacing: Utils.s(Tokens.spacing.medium) //qmllint disable missing-property

            implicitWidth: vertical ? barHeight + shadowPad : 0
            implicitHeight: vertical ? 0 : barHeight + shadowPad
            exclusiveZone: Cache.bar.autohide ? 0 : barHeight

            WlrLayershell.layer: WlrLayer.Overlay
            aboveWindows: true
            anchors.left: vertical ? position === BarPosition.Left : true
            anchors.right: vertical ? position === BarPosition.Right : true
            anchors.top: vertical ? true : position === BarPosition.Top
            anchors.bottom: vertical ? true : position === BarPosition.Bottom

            margins { //qmllint disable
                top: barWindow.flush ? 0 : Cache.bar.margins //qmllint disable missing-property
                left: barWindow.flush ? 0 : Cache.bar.margins //qmllint disable missing-property
                right: barWindow.flush ? 0 : Cache.bar.margins //qmllint disable missing-property
                bottom: barWindow.flush ? 0 : Cache.bar.margins //qmllint disable missing-property
            }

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

            readonly property bool flush: Cache.bar.autohide || hidden || HyprlandService.fullscreenOnScreen(barWindow.screen) || Cache.bar.margins === 0

            readonly property bool hidden: {
                if (hover.hovered || (PopupService.open && PopupService.screenName === barWindow.screen.name))
                    return false;

                if (Cache.bar.autohide)
                    return true;

                return HyprlandService.fullscreenOnScreen(barWindow.screen);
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
                    spacing: Utils.s(Tokens.spacing.verySmall) //qmllint disable missing-property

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
                    if (barWindow.position === BarPosition.Left)
                        return barWindow.hidden ? -width + 5 : 0;
                    if (barWindow.position === BarPosition.Right)
                        return barWindow.hidden ? parent.width - 5 : parent.width - width;
                    return 0;
                }

                y: {
                    if (barWindow.position === BarPosition.Top)
                        return barWindow.hidden ? -height + 5 : 0;
                    if (barWindow.position === BarPosition.Bottom)
                        return barWindow.hidden ? parent.height - 5 : parent.height - height;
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

                Rectangle {
                    id: bg

                    anchors.fill: parent
                    color: Colors.getBg()
                    radius: barWindow.flush ? 0 : Cache.bar.cornerRadius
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
