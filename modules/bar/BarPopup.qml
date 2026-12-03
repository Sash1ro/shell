pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.services
import qs.config
import qs.animations
import qs.components

import "./popups"
import "./popups/media"
import "./popups/tray"

ShellSurface {
    id: win

    required property ShellScreen targetScreen
    required property PanelWindow bar

    readonly property bool present: PopupService.open && PopupService.screenName === targetScreen.name

    property real gap: 8
    property real edgeMargin: 8
    property real padding: Utils.s(10)
    property point barOrigin: Qt.point(0, 0)
    property int moveDuration: 300
    property real popDelay: 0.35

    property bool grabReady: false

    screen: targetScreen
    name: "popups"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: present ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    visible: true
    focusable: true

    Item {
        id: maskItem
        x: card.x
        y: card.y
        width: card.opacity > 0 ? card.width : 0
        height: card.opacity > 0 ? card.height : 0
    }

    mask: Region {
        item: maskItem
    }

    readonly property var slots: ({
            music: musicSlot,
            lyrics: lyricsSlot,
            calendar: calSlot,
            tray: traySlot
        })

    readonly property var activeSlot: slots[PopupService.current] ?? null
    readonly property real contentW: activeSlot?.item?.implicitWidth ?? 0
    readonly property real contentH: activeSlot?.item?.implicitHeight ?? 0

    property real lastW: 0
    property real lastH: 0
    onContentWChanged: if (contentW > 0)
        lastW = contentW
    onContentHChanged: if (contentH > 0)
        lastH = contentH

    readonly property real targetW: Math.ceil((contentW > 0 ? contentW : lastW) + padding * 2)
    readonly property real targetH: Math.ceil((contentH > 0 ? contentH : lastH) + padding * 2)

    property real targetX: 0
    property real targetY: 0

    function reposition(): void {
        const a = PopupService.anchor;
        if (!a && !present)
            return;
        if (!a) {
            targetX = (screen.width / 2) - (targetW / 2);
            targetY = (screen.height / 2) - (targetH / 2);
            return;
        }
        const p = a.mapToItem(null, 0, 0);
        const cx = barOrigin.x + p.x + a.width / 2;
        targetX = Math.max(edgeMargin, Math.min(screen.width - targetW - edgeMargin, cx - targetW / 2));
        targetY = bar.position === "bottom" ? screen.height - (bar.barHeight + gap) - targetH : bar.barHeight + gap; //qmllint disable missing-property
    }

    onPresentChanged: {
        reposition();
        if (present) {
            Qt.callLater(() => win.activeSlot?.forceActiveFocus());
            grabDelay.restart();
        } else {
            grabDelay.stop();
            grabReady = false;
        }
    }

    Timer {
        id: grabDelay
        interval: 30
        repeat: false
        onTriggered: {
            if (win.present) {
                win.grabReady = true;
                win.activeSlot?.forceActiveFocus();
            }
        }
    }

    onTargetWChanged: reposition()
    onTargetHChanged: reposition()

    Connections {
        target: PopupService
        function onShown() {
            win.reposition();
        }
    }

    HyprlandFocusGrab {
        id: grab
        windows: [win, win.bar]
        active: win.grabReady
        onCleared: PopupService.requestClose()
    }

    Item {
        id: shadowBox

        readonly property real ext: 56

        x: card.x
        y: card.y
        width: card.width
        height: card.height
        opacity: card.opacity
        scale: card.scale
        transformOrigin: Item.Top

        Item {
            id: shadowSrc
            anchors.fill: parent
            anchors.margins: -shadowBox.ext
            visible: false
            layer.enabled: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: shadowBox.ext
                radius: card.radius
                color: Colors.shadow
            }
        }

        MultiEffect {
            id: shadowFx
            anchors.fill: parent
            anchors.margins: -shadowBox.ext
            source: shadowSrc
            visible: false
            layer.enabled: true
            autoPaddingEnabled: false

            shadowEnabled: true
            shadowColor: Colors.shadow
            shadowOpacity: 0.45
            shadowBlur: 1.0
            blurMax: 40
            shadowVerticalOffset: 6
            shadowHorizontalOffset: 0
        }

        Item {
            id: holeSrc
            anchors.fill: parent
            anchors.margins: -shadowBox.ext
            visible: false
            layer.enabled: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: shadowBox.ext
                radius: card.radius
            }
        }

        MultiEffect {
            anchors.fill: parent
            anchors.margins: -shadowBox.ext
            source: shadowFx
            autoPaddingEnabled: false

            maskEnabled: true
            maskInverted: true
            maskSource: holeSrc
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }
    }

    Rectangle {
        id: card
        readonly property bool moving: win.present && opacity > 0.5

        x: win.targetX
        y: win.targetY

        width: win.targetW
        height: win.targetH

        radius: Utils.s(Tokens.radius.small)
        color: Colors.getBg()
        clip: false

        opacity: win.present ? 1 : 0
        scale: win.present ? 1 : 0.9
        transformOrigin: Item.Top

        Slot {
            id: calSlot
            slotId: "calendar"
            sourceComponent: CalendarP {
                isCurrent: calSlot.isCurrent
                targetScreen: win.targetScreen
            }
        }

        Slot {
            id: musicSlot
            slotId: "music"
            sourceComponent: MiniPlayer {
                isCurrent: musicSlot.isCurrent
                targetScreen: win.targetScreen
            }
        }

        Slot {
            id: traySlot
            slotId: "tray"
            sourceComponent: TrayGrid {
                isCurrent: traySlot.isCurrent
                targetScreen: win.targetScreen
            }
        }

        Slot {
            id: lyricsSlot
            slotId: "lyrics"
            sourceComponent: LyricsPlayer {
                isCurrent: lyricsSlot.isCurrent
                targetScreen: win.targetScreen
            }
        }

        Behavior on opacity {
            Fade {}
        }

        Behavior on scale {
            Pop {}
        }

        Behavior on x {
            enabled: card.moving
            Reposition {}
        }

        Behavior on y {
            enabled: card.moving
            Reposition {}
        }

        Behavior on width {
            enabled: card.moving
            Resize {}
        }

        Behavior on height {
            enabled: card.moving
            Resize {}
        }
    }

    component Slot: Loader {
        id: slot

        required property string slotId
        readonly property bool isCurrent: PopupService.current === slotId

        x: win.padding
        y: win.padding

        active: true
        focus: isCurrent
        visible: isCurrent
        asynchronous: false
        transformOrigin: Item.Center
        clip: false
        onIsCurrentChanged: {
            pop.stop();
            if (!isCurrent)
                return;
            if (win.present)
                Qt.callLater(() => slot.forceActiveFocus());
            if (card.moving) {
                opacity = 0;
                scale = 0.8;
                pop.start();
            } else {
                opacity = 1;
                scale = 1;
            }
        }

        SequentialAnimation {
            id: pop

            PauseAnimation {
                duration: win.moveDuration * win.popDelay
            }

            ParallelAnimation {
                Fade {
                    target: slot
                    property: "opacity"
                    to: 1
                    duration: 120
                }

                Pop {
                    target: slot
                    property: "scale"
                    to: 1
                    duration: 120
                }
            }
        }
    }
}
