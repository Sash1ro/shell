pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services
import qs.animations
import qs.enums

ShellPanel {
    id: root
    popupId: "quick-launch"
    alignment: PanelPosition.Center
    padding: Utils.s(Tokens.spacing.big)

    contentComponent: Component {
        FocusScope {
            id: scope

            readonly property int contentWidth: Utils.s(480)
            readonly property string query: header.text
            readonly property string finalQuery: query.trim().toLowerCase()
            readonly property bool commandMode: finalQuery.startsWith(">")
            readonly property bool shortMode: finalQuery.startsWith("/")

            readonly property var cmds: [
                {
                    name: "K",
                    comment: "a shortcut to test",
                    execute: () => console.log("TESTED"),
                    icon: "bug_report"
                },
                {
                    name: "B",
                    comment: "a shortcut to test",
                    execute: () => console.log("TESTED"),
                    icon: "bug_report"
                },
                {
                    name: "C",
                    comment: "a shortcut to test",
                    execute: () => console.log("TESTED"),
                    icon: "bug_report"
                }
            ]

            readonly property var filtered: {
                const q = finalQuery;
                if (q === "")
                    return [];
                if (shortMode) {
                    const cmd = q.slice(1);
                    if (cmd === "")
                        return cmds;
                    return cmds.filter(a => a.name.trim().toLowerCase().includes(cmd));
                }
                const all = Apps.displayedApps ?? [];
                return all.filter(app => app && ((app.name ?? "").trim().toLowerCase().includes(q) || (app.id ?? "").trim().toLowerCase().includes(q)));
            }

            function submit() {
                if (commandMode) {
                    const cmd = query.trim().slice(1).trim();
                    if (cmd === "")
                        return;

                    const finalCmd = cmd.replace(/(^|[;&|]\s*)sudo(?=\s|$)/g, "$1pkexec");

                    Quickshell.execDetached(["sh", "-c", finalCmd]);
                    ShellPopupService.requestClose();
                } else {
                    list.activateCurrent();
                }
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
                    Layout.preferredWidth: scope.contentWidth
                    icon: "sprint"
                    placeholder: qsTr("run...")
                    onAccepted: scope.submit()
                    onKeyPressed: event => event.accepted = list.handleKey(event)
                }

                SelectionList {
                    id: list
                    Layout.fillWidth: true
                    values: scope.filtered

                    onActivated: index => {
                        header.focusInput();
                        scope.filtered[index]?.execute();
                        ShellPopupService.requestClose();
                    }

                    delegate: SelectionRow {
                        id: cell

                        required property var modelData
                        readonly property string icon: modelData && !scope.shortMode ? (Apps.getIcon(modelData) ?? "") : ""

                        IconImage {
                            visible: !scope.shortMode
                            Layout.alignment: Qt.AlignVCenter
                            source: cell.icon
                            implicitSize: Utils.s(Tokens.iconSize.xxl)
                        }

                        Rectangle {
                            visible: scope.shortMode
                            Layout.alignment: Qt.AlignVCenter
                            implicitHeight: Utils.s(Tokens.iconSize.xxl)
                            implicitWidth: implicitHeight
                            color: Qt.alpha(Colors.surface_container_highest, Tokens.targetOpacity)
                            radius: Utils.s(Tokens.radius.medium)

                            TextIcon {
                                anchors.centerIn: parent
                                color: Colors.on_surface_variant
                                text: cell.modelData?.icon ?? ""
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 0

                            SText {
                                Layout.fillWidth: true
                                text: (cell.modelData?.name ?? "").replace(/\n/g, " ")
                                maximumLineCount: 1
                                elide: Text.ElideRight
                            }

                            SText {
                                Layout.fillWidth: true
                                text: (cell.modelData?.comment ?? "").replace(/\n/g, " ")
                                maximumLineCount: 1
                                alt: true
                                elide: Text.ElideRight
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
                            anchors.verticalCenter: parent.verticalCenter
                            color: Colors.on_surface_variant
                            text: {
                                if (scope.finalQuery === "")
                                    return "search";
                                if (scope.commandMode)
                                    return "send";
                                return "sentiment_dissatisfied";
                            }
                        }

                        SText {
                            anchors.verticalCenter: parent.verticalCenter
                            alt: true
                            text: {
                                if (scope.finalQuery === "")
                                    return qsTr("Search an app or run a command");
                                if (scope.commandMode)
                                    return qsTr("Run a command");
                                return qsTr("Not found");
                            }
                        }
                    }
                }
            }
        }
    }
}
