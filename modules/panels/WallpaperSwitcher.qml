pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.animations
import qs.enums

ShellPanel {
    id: root

    popupId: PopupId.WallSwitcher
    alignment: PanelPosition.Bottom
    padding: Utils.s(Tokens.spacing.big)

    contentComponent: Component {
        FocusScope {
            id: scope

            readonly property int thumbW: Utils.s(256)
            readonly property int thumbH: Math.round(thumbW * 9 / 16)
            readonly property real thumbRadius: Utils.s(Tokens.radius.medium)
            readonly property string query: header.text

            readonly property var filtered: {
                const q = query.trim().toLowerCase();
                if (q === "")
                    return Session.wallpapers;
                return Session.wallpapers.filter(p => p.split("/").pop().toLowerCase().includes(q));
            }

            function isActiveWall(path) {
                const cur = String(Cache.theme.wallpaper.path);
                return path === cur || path.split("/").pop() === cur.split("/").pop();
            }

            clip: true
            implicitWidth: layout.implicitWidth
            implicitHeight: layout.implicitHeight

            Component.onCompleted: header.focusInput()

            ColumnLayout {
                id: layout

                anchors.fill: parent
                spacing: 0

                SearchHeader {
                    id: header

                    Layout.fillWidth: true
                    icon: "wallpaper"
                    placeholder: qsTr("Search wallpaper")
                    onAccepted: grid.activateCurrent()
                    onKeyPressed: event => event.accepted = grid.handleKey(event)

                    Row {
                        id: palettes

                        visible: Cache.theme.useWallColor
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        spacing: Utils.s(Tokens.spacing.small)
                        clip: true
                        Layout.preferredWidth: implicitWidth

                        Behavior on Layout.preferredWidth {
                            Pop {}
                        }

                        Repeater {
                            model: Ui.sourceColors

                            Item {
                                id: swatch

                                required property int index
                                required property string modelData

                                width: Utils.s(22)
                                height: width

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width
                                    height: width
                                    radius: Utils.s(Tokens.radius.small)
                                    color: swatch.modelData
                                    border.width: 1
                                    border.color: Colors.outline_variant

                                    TextIcon {
                                        visible: Cache.theme.sourceColorIndex === swatch.index
                                        anchors.centerIn: parent
                                        text: "check_small"
                                        scale: visible ? 1 : 0.8

                                        Behavior on scale {
                                            Pop {}
                                        }
                                    }
                                }

                                SMArea {
                                    anchors.fill: parent
                                    onClicked: Ui.setSourceColorIndex(swatch.index)
                                }
                            }
                        }
                    }
                }

                SelectionGrid {
                    id: grid

                    values: scope.filtered
                    columns: 4
                    visibleRows: 3
                    itemWidth: scope.thumbW
                    itemHeight: scope.thumbH
                    indicatorRadius: scope.thumbRadius
                    initialIndex: list => {
                        if (scope.query.trim() !== "")
                            return 0;
                        const idx = list.findIndex(p => scope.isActiveWall(p));
                        return idx < 0 ? 0 : idx;
                    }

                    onActivated: index => {
                        header.focusInput();
                        Ui.setWall(scope.filtered[index]);
                    }

                    delegate: Item {
                        id: cell

                        required property string modelData
                        required property int index

                        width: GridView.view.cellWidth
                        height: GridView.view.cellHeight

                        Rectangle {
                            width: scope.thumbW
                            height: scope.thumbH
                            radius: scope.thumbRadius
                            color: Qt.alpha(Colors.surface_container_highest, Cache.theme.surface.alpha)

                            TextIcon {
                                id: imgStateIcon

                                anchors.centerIn: parent
                                color: Colors.on_surface_variant
                                text: "hourglass_empty"
                                transformOrigin: Item.Center

                                Loading {
                                    target: imgStateIcon
                                    running: imgStateIcon.visible && img.imgStatus === Image.Loading
                                }
                            }
                        }

                        LoadedImage {
                            id: img

                            load: true
                            imgSource: cell.modelData
                            fill: false
                            rounded: true
                            radius: scope.thumbRadius
                            width: scope.thumbW
                            height: scope.thumbH

                            Rectangle {
                                readonly property bool active: scope.isActiveWall(cell.modelData)

                                anchors.right: parent.right
                                anchors.top: parent.top
                                color: Colors.primary
                                implicitHeight: selectedIcon.implicitHeight + Utils.s(5)
                                implicitWidth: selectedIcon.implicitWidth + Utils.s(5)
                                bottomLeftRadius: scope.thumbRadius
                                topRightRadius: scope.thumbRadius
                                visible: opacity > 0
                                opacity: active ? 1 : 0
                                scale: active ? 1 : 0.4
                                transformOrigin: Item.TopRight

                                Behavior on opacity {
                                    Fade {}
                                }
                                Behavior on scale {
                                    Pop {}
                                }

                                TextIcon {
                                    id: selectedIcon

                                    anchors.centerIn: parent
                                    color: Colors.on_primary
                                    text: "check"
                                }
                            }
                        }

                        SMArea {
                            width: scope.thumbW
                            height: scope.thumbH
                            onLeftClicked: grid.activate(cell.index)
                            onWheelUp: grid.scrollBy(-1)
                            onWheelDown: grid.scrollBy(1)
                        }
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: Utils.s(Tokens.spacing.small)

                        TextIcon {
                            id: stateIcon

                            anchors.verticalCenter: parent.verticalCenter
                            color: Colors.on_surface_variant
                            text: Session.wallpapersScanned ? "sentiment_dissatisfied" : "hourglass_empty"
                            transformOrigin: Item.Center

                            Loading {
                                target: stateIcon
                                running: Session.wallpapersScanning
                            }
                        }

                        SText {
                            anchors.verticalCenter: parent.verticalCenter
                            alt: true
                            text: Session.wallpapersScanned ? qsTr("No wallpapers found") : qsTr("Loading…")
                        }
                    }
                }
            }
        }
    }
}
