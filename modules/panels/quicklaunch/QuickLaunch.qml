pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.animations
import qs.components
import qs.config
import qs.enums
import qs.services
import "modes"

ShellPanel {
    id: root

    popupId: PopupId.QuickLaunch
    alignment: PanelPosition.Center
    padding: Utils.s(Tokens.spacing.big)

    contentComponent: Component {
        FocusScope {
            id: scope

            readonly property int contentWidth: Utils.s(480)
            readonly property string query: header.text
            readonly property string finalQuery: query.trim().toLowerCase()
            readonly property int kind: PanelService.payload ?? LauncherType.Runner

            readonly property var modeList: [commandMode, mathsMode, shortcutsMode, clipMode, filesMode, appsMode]
            readonly property LauncherMode mode: modeList.find(m => m.accepts(kind, finalQuery)) ?? noMode

            readonly property var filtered: mode.items(finalQuery)
            readonly property bool isBlank: finalQuery === ""
            readonly property string emptyIcon: isBlank ? mode.emptyIcon : mode.notFoundIcon
            readonly property string emptyText: isBlank ? mode.emptyText : mode.notFoundText

            function submit() {
                if (!mode.customSubmit)
                    return list.activateCurrent();
                if (mode.submit(query))
                    PanelService.requestClose();
            }

            onKindChanged: header.text = ""

            clip: true
            implicitWidth: layout.implicitWidth
            implicitHeight: layout.implicitHeight

            Component.onCompleted: header.focusInput()

            CommandMode {
                id: commandMode
            }
            MathsMode {
                id: mathsMode
            }
            ShortcutsMode {
                id: shortcutsMode
            }
            ClipMode {
                id: clipMode
            }
            FilesMode {
                id: filesMode
            }
            AppsMode {
                id: appsMode
            }
            LauncherMode {
                id: noMode
            }

            ColumnLayout {
                id: layout

                anchors.fill: parent
                spacing: 0

                SearchHeader {
                    id: header

                    Layout.fillWidth: true
                    Layout.preferredWidth: scope.contentWidth
                    icon: scope.mode.icon
                    placeholder: scope.mode.placeholder
                    onAccepted: scope.submit()
                    onKeyPressed: event => event.accepted = list.handleKey(event)
                }

                SelectionList {
                    id: list

                    Layout.fillWidth: true
                    values: scope.filtered

                    onActivated: index => {
                        header.focusInput();

                        const item = scope.filtered[index];
                        if (!item)
                            return;

                        const keepOpen = scope.mode.keepOpen;
                        scope.mode.activate(item);

                        if (!keepOpen)
                            PanelService.requestClose();
                    }

                    delegate: SelectionRow {
                        id: cell

                        required property var modelData
                        readonly property var viewRow: scope.mode.row(modelData)

                        spacing: Utils.s(Tokens.spacing.small)

                        IconImage {
                            visible: cell.viewRow.appIcon !== undefined
                            Layout.alignment: Qt.AlignVCenter
                            source: cell.viewRow.appIcon ?? ""
                            implicitSize: Utils.s(Tokens.iconSize.xxl)
                        }

                        LoadedImage {
                            visible: cell.viewRow.thumb !== ""
                            load: visible
                            rounded: true
                            qSize: Qt.size(128, 128)
                            radius: Utils.s(4)
                            Layout.alignment: Qt.AlignVCenter
                            fill: false
                            Layout.preferredWidth: Utils.s(Tokens.iconSize.xxl)
                            Layout.preferredHeight: Utils.s(Tokens.iconSize.xxl)
                            imgSource: cell.viewRow.thumb
                        }

                        TextIcon {
                            visible: cell.viewRow.glyph !== ""
                            color: Colors.on_surface
                            size: Tokens.iconSize.huge
                            text: cell.viewRow.glyph
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 0

                            SText {
                                Layout.fillWidth: true
                                text: cell.viewRow.title.replace(/\n/g, " ")
                            }

                            SText {
                                Layout.fillWidth: true
                                visible: text !== ""
                                alt: true
                                text: cell.viewRow.comment.replace(/\n/g, " ")
                            }
                        }

                        TextIcon {
                            color: Colors.on_surface_variant
                            text: "keyboard_return"
                            visible: opacity > 0
                            opacity: cell.current ? 1 : 0
                            scale: cell.current ? 1 : 0.4
                            transformOrigin: Item.Right

                            Behavior on opacity {
                                Fade {}
                            }
                            Behavior on scale {
                                Pop {}
                            }
                        }
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: Utils.s(Tokens.spacing.small)

                        TextIcon {
                            id: stateIcon

                            anchors.verticalCenter: parent.verticalCenter
                            color: Colors.on_surface_variant
                            text: scope.mode.loading ? "hourglass_top" : scope.emptyIcon

                            Loading {
                                target: stateIcon
                                running: scope.mode.loading
                            }
                        }

                        SText {
                            anchors.verticalCenter: parent.verticalCenter
                            alt: true
                            text: scope.mode.loading ? "Looking for results" : scope.emptyText
                        }
                    }
                }
            }
        }
    }
}
