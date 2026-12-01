pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.services

Rectangle {
    id: root
    width: 280
    height: 300
    color: "transparent"

    property int displayMonth: new Date().getMonth()
    property int displayYear: new Date().getFullYear()
    property date selectedDate: new Date()

    property date today: new Date()

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true

            STextIcon {
                text: "chevron_backward"
                color: Colors.on_surface_variant
                font.bold: true
                SMArea {
                    anchors.fill: parent
                    onClicked: {
                        if (root.displayMonth === 0) {
                            root.displayMonth = 11;
                            root.displayYear -= 1;
                        } else {
                            root.displayMonth -= 1;
                        }
                    }
                }
            }

            SText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().standaloneMonthName(root.displayMonth) + " " + root.displayYear

                SMArea {
                    anchors.fill: parent
                    onClicked: {
                        root.displayMonth = root.today.getMonth();
                        root.displayYear = root.today.getFullYear();
                    }
                }
            }

            STextIcon {
                text: "chevron_forward"
                color: Colors.on_surface_variant
                font.bold: true
                SMArea {
                    anchors.fill: parent
                    onClicked: {
                        if (root.displayMonth === 11) {
                            root.displayMonth = 0;
                            root.displayYear += 1;
                        } else {
                            root.displayMonth += 1;
                        }
                    }
                }
            }
        }

        DayOfWeekRow {
            id: dayHeader
            locale: Qt.locale()
            Layout.fillWidth: true

            delegate: SText {
                required property var model
                text: model.shortName
                color: Colors.primary
                font.pixelSize: 12
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        MonthGrid {
            id: grid
            month: root.displayMonth
            year: root.displayYear
            locale: Qt.locale()
            Layout.fillWidth: true
            Layout.fillHeight: true

            delegate: Rectangle {
                id: wrapper
                required property var model

                readonly property bool isToday: model.date.toDateString() === new Date().toDateString()
                readonly property bool isSelected: model.date.toDateString() === root.selectedDate.toDateString()
                readonly property bool isCurrentMonth: model.month === grid.month

                implicitHeight: 34
                radius: 5
                color: isSelected ? Colors.primary : isToday ? Colors.surface_container_highest : "transparent"

                SText {
                    id: day
                    anchors.centerIn: parent
                    text: wrapper.model.day
                    font.pixelSize: 14
                    color: wrapper.isSelected ? Colors.on_primary : !wrapper.isCurrentMonth ? Qt.darker(Colors.on_surface_variant) : wrapper.isToday ? Colors.primary : Colors.on_surface
                }

                SMArea {
                    anchors.fill: parent
                    enabled: wrapper.model.month === grid.month
                    onClicked: root.selectedDate = wrapper.model.date
                }
            }
        }
    }
}
