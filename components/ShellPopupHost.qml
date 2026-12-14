pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.services
import qs.config
import qs.animations
import qs.components
import qs.enums

Scope {
    Variants {
        model: Quickshell.screens

        delegate: ShellSurface {
            id: win

            required property ShellScreen modelData

            readonly property ShellScreen targetScreen: modelData
            readonly property bool present: ShellPopupService.open && ShellPopupService.screenName === targetScreen.name
            readonly property var activePopup: ShellPopupService.popups[ShellPopupService.current] ?? null
            readonly property real contentW: contentLoader.item?.implicitWidth ?? 0
            readonly property real contentH: contentLoader.item?.implicitHeight ?? 0
            property real lastW: 0
            property real lastH: 0
            property real lastPadding: Utils.s(Tokens.spacing.normal)
            onContentWChanged: if (contentW > 0)
                lastW = contentW
            onContentHChanged: if (contentH > 0)
                lastH = contentH
            onActivePopupChanged: if (activePopup)
                lastPadding = activePopup.padding
            readonly property real padding: activePopup?.padding ?? lastPadding
            readonly property real edgeMargin: activePopup?.edgeMargin ?? Utils.s(Tokens.spacing.normal)
            readonly property real popupRadius: activePopup?.popupRadius ?? Utils.s(Tokens.radius.normal)
            readonly property real maxContentW: Math.max(0, screen.width - 2 * (edgeMargin + padding))
            readonly property real popupW: Math.min(contentW > 0 ? contentW : lastW, maxContentW) + padding * 2
            readonly property real popupH: (contentH > 0 ? contentH : lastH) + padding * 2
            readonly property int barPosition: GlobalState.barPosition
            readonly property real barSpace: Cache.bar.autohide ? Utils.s(Cache.bar.height) : Tokens.realBarSpace
            readonly property int alignment: activePopup?.alignment ?? PanelPosition.Center
            readonly property point position: activePopup?.position ?? Qt.point(-1, -1)
            readonly property bool alignLeft: alignment === PanelPosition.Left || alignment === PanelPosition.TopLeft || alignment === PanelPosition.BottomLeft
            readonly property bool alignRight: alignment === PanelPosition.Right || alignment === PanelPosition.TopRight || alignment === PanelPosition.BottomRight
            readonly property bool alignTop: alignment === PanelPosition.Top || alignment === PanelPosition.TopLeft || alignment === PanelPosition.TopRight
            readonly property bool alignBottom: alignment === PanelPosition.Bottom || alignment === PanelPosition.BottomLeft || alignment === PanelPosition.BottomRight
            readonly property real leftInset: barPosition === BarPosition.Left ? barSpace : 0
            readonly property real rightInset: barPosition === BarPosition.Right ? barSpace : 0
            readonly property real topInset: barPosition === BarPosition.Top ? barSpace : 0
            readonly property real bottomInset: barPosition === BarPosition.Bottom ? barSpace : 0
            readonly property real minX: edgeMargin + leftInset
            readonly property real maxX: screen.width - popupW - edgeMargin - rightInset
            readonly property real minY: edgeMargin + topInset
            readonly property real maxY: screen.height - popupH - edgeMargin - bottomInset
            readonly property real alignedX: alignLeft ? minX : (alignRight ? maxX : (screen.width - popupW + leftInset - rightInset) / 2)
            readonly property real alignedY: alignTop ? minY : (alignBottom ? maxY : (screen.height - popupH + topInset - bottomInset) / 2)
            readonly property real targetX: present ? Math.round(Math.max(minX, Math.min(maxX, position.x < 0 ? alignedX : position.x))) : closingX
            readonly property real targetY: present ? Math.round(Math.max(minY, Math.min(maxY, position.y < 0 ? alignedY : position.y))) : closingY
            property real closingX: 0
            property real closingY: 0
            property real lastX: 0
            property real lastY: 0
            property bool grabReady: false

            screen: targetScreen
            name: `shell-popup-host-${targetScreen.name}`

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

            onPresentChanged: {
                if (present) {
                    focusDelay.restart();
                    grabDelay.restart();
                } else {
                    closingX = lastX;
                    closingY = lastY;
                    focusDelay.stop();
                    grabDelay.stop();
                    grabReady = false;
                }
            }

            onLastXChanged: if (present)
                closingX = lastX
            onLastYChanged: if (present)
                closingY = lastY

            Timer {
                id: focusDelay
                interval: 30
                repeat: false
                onTriggered: win.focusPopupContent()
            }

            Timer {
                id: grabDelay
                interval: 30
                repeat: false
                onTriggered: win.grabReady = win.present
            }

            function focusPopupContent(): void {
                const target = activePopup?.initialFocusItem ?? contentLoader.item;
                if (present && target)
                    target.forceActiveFocus();
                else if (present)
                    focusScope.forceActiveFocus();
            }

            HyprlandFocusGrab {
                active: win.grabReady
                windows: [win]
                onCleared: ShellPopupService.requestClose()
            }

            ShadowBox {
                visible: win.activePopup?.showShadow ?? true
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
                width: win.popupW
                height: win.popupH
                radius: win.popupRadius
                color: Colors.getBg()
                clip: true
                opacity: win.present ? 1 : 0
                scale: win.present ? 1 : 0.9
                transformOrigin: win.alignBottom ? (win.alignLeft ? Item.BottomLeft : (win.alignRight ? Item.BottomRight : Item.Bottom)) : (win.alignTop ? (win.alignLeft ? Item.TopLeft : (win.alignRight ? Item.TopRight : Item.Top)) : (win.alignLeft ? Item.Left : (win.alignRight ? Item.Right : Item.Center)))

                border {
                    width: (win.activePopup?.showBorder ?? true) ? 1 : 0
                    color: Colors.outline_variant
                }

                FocusScope {
                    id: focusScope
                    anchors.fill: parent
                    focus: win.present

                    Keys.onEscapePressed: event => {
                        event.accepted = true;
                        ShellPopupService.requestClose();
                    }

                    Loader {
                        id: contentLoader
                        x: win.padding
                        y: win.padding
                        width: win.contentW
                        height: win.contentH
                        sourceComponent: win.activePopup?.contentComponent ?? null
                        active: win.present
                        onLoaded: {
                            win.activePopup?.loaded();
                            Qt.callLater(() => win.focusPopupContent());
                        }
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

                onXChanged: if (win.present)
                    win.lastX = x
                onYChanged: if (win.present)
                    win.lastY = y
            }

            Connections {
                target: ShellPopupService
                function onShown(): void {
                    if (win.present)
                        win.focusPopupContent();
                }
            }
        }
    }
}
