pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.services
import qs.config
import qs.enums
import qs.animations
import qs.components

import qs.modules.bar.popups.tray
import qs.modules.bar.popups.media
import qs.modules.bar.popups

ShellSurface {
    id: win

    required property ShellScreen targetScreen
    required property PanelWindow bar
    readonly property bool present: PopupService.open && PopupService.screenName === targetScreen.name

    property bool showBorder: true
    property bool showShadow: true
    property real gap: Utils.s(8)
    property real edgeMargin: Utils.s(8)
    property point barOrigin: Qt.point(0, 0)
    property int moveDuration: 300
    property real popDelay: 0.35
    property bool grabReady: false
    property real popupRadius: Utils.s(Tokens.radius.normal)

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
    WlrLayershell.keyboardFocus: present ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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
            tray: traySlot,
            trayMenu: trayMenuSlot
        })

    readonly property var activeSlot: slots[PopupService.current] ?? null
    readonly property real contentW: activeSlot?.item?.implicitWidth ?? 0
    readonly property real contentH: activeSlot?.item?.implicitHeight ?? 0
    readonly property real contentPadding: activeSlot?.item?.padding ?? 0

    property real lastW: 0
    property real lastH: 0
    onContentWChanged: if (contentW > 0)
        lastW = contentW
    onContentHChanged: if (contentH > 0)
        lastH = contentH

    readonly property real targetW: Math.ceil((contentW > 0 ? contentW : lastW) + contentPadding * 2)
    readonly property real targetH: Math.ceil((contentH > 0 ? contentH : lastH) + contentPadding * 2)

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
        targetX = Math.round(Math.max(edgeMargin, Math.min(screen.width - targetW - edgeMargin, cx - targetW / 2)));
        targetY = Math.round(bar.position === BarPosition.Bottom ? screen.height - (Tokens.realBarSpace + gap) - targetH : Tokens.realBarSpace + gap); //qmllint disable missing-property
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

    ShadowBox {
        id: shadowBox
        visible: win.showShadow
        radius: card.radius
        x: card.x
        y: card.y
        width: card.width
        height: card.height
        opacity: card.opacity
        scale: card.scale
    }

    Rectangle {
        id: card
        readonly property bool moving: win.present && opacity > 0.5

        x: win.targetX
        y: win.targetY

        width: win.targetW
        height: win.targetH

        radius: win.popupRadius
        color: Colors.getBg()
        clip: true

        opacity: win.present ? 1 : 0
        scale: win.present ? 1 : 0.9
        transformOrigin: Item.Top

        border {
            width: win.showBorder ? 1 : 0
            color: Colors.outline_variant
        }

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
            id: trayMenuSlot
            slotId: "trayMenu"
            sourceComponent: TrayMenu {
                isCurrent: trayMenuSlot.isCurrent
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

        x: slot.item?.padding ?? 0
        y: slot.item?.padding ?? 0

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
                    duration: Motion.fastFadeMs
                }

                Pop {
                    target: slot
                    property: "scale"
                    to: 1
                    duration: Motion.fastPopMs
                }
            }
        }
    }
}
