pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components
import qs.animations
import qs.config

BarWidget {
    id: root

    property color text_color: Colors.on_surface
    implicitHeight: Math.ceil(layout.implicitHeight)
    implicitWidth: Math.ceil(layout.implicitWidth)

    readonly property HyprlandWorkspace activeWs: HyprlandService.workspacesForMonitor(targetScreen).find(w => w.active) ?? null
    readonly property HyprlandToplevel activeToplevel: HyprlandService.activeWindowForWorkspace(activeWs)
    readonly property DesktopEntry app: App.getTopLevelEntry(activeToplevel)
    readonly property string icon: Quickshell.iconPath(app?.icon || activeToplevel, "application-x-executable")

    readonly property int outMs: 70
    readonly property int inMs: 190

    Row {
        id: layout

        spacing: Utils.s(7)

        IconImage {
            id: appIcon

            property string shownSource: ""
            property bool armed: false

            anchors.verticalCenter: parent.verticalCenter
            source: shownSource
            implicitSize: Utils.s(Config.iconSize.big) //qmllint disable missing-property
            backer.sourceSize: Qt.size(implicitSize, implicitSize)
            smooth: true
            mipmap: true
            opacity: 0.9

            Component.onCompleted: {
                shownSource = root.icon;
                armed = true;
            }

            Connections {
                target: root
                function onIconChanged() {
                    if (appIcon.armed && appIcon.shownSource !== root.icon)
                        iconSwap.restart();
                }
            }

            SequentialAnimation {
                id: iconSwap

                ParallelAnimation {
                    NumberAnimation {
                        target: appIcon
                        property: "opacity"
                        to: 0
                        duration: root.outMs
                        easing.type: Easing.InCubic
                    }
                    NumberAnimation {
                        target: appIcon
                        property: "scale"
                        to: 0.92
                        duration: root.outMs
                        easing.type: Easing.InCubic
                    }
                }
                ScriptAction {
                    script: appIcon.shownSource = root.icon
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: appIcon
                        property: "opacity"
                        to: 0.9
                        duration: root.inMs
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: appIcon
                        property: "scale"
                        to: 1
                        duration: root.inMs
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        SText {
            id: appName

            property string value: root.app?.name || "Desktop"
            property bool armed: false

            anchors.verticalCenter: parent.verticalCenter
            size: Config.fontSize.medium //qmllint disable missing-property
            opacity: 1 

            transform: Translate {
                id: drift
            }

            Component.onCompleted: {
                text = value;
                armed = true;
            }

            onValueChanged: if (armed && text !== value)
                nameSwap.restart()

            SequentialAnimation {
                id: nameSwap

                NumberAnimation {
                    target: appName
                    property: "opacity"
                    to: 0
                    duration: root.outMs
                    easing.type: Easing.InCubic
                }
                ScriptAction {
                    script: {
                        appName.text = appName.value;
                        drift.y = Utils.s(4);
                    }
                }
                ParallelAnimation {
                    NumberAnimation {
                        target: appName
                        property: "opacity"
                        to: 1
                        duration: root.inMs
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: drift
                        property: "y"
                        to: 0
                        duration: root.inMs
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: root.inMs
            easing.type: Easing.OutCubic
        }
    }
}
