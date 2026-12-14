pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.services
import qs.config
import qs.animations

Item {
    id: root
    implicitWidth: Utils.s(280)
    implicitHeight: Utils.s(300)

    property int displayMonth: new Date().getMonth()
    property int displayYear: new Date().getFullYear()
    property date selectedDate: new Date()
    property date today: new Date()

    readonly property bool selectedInView: selectedDate.getMonth() === displayMonth && selectedDate.getFullYear() === displayYear

    function syncIndicator(cell: Item): void {
        const p = cell.mapToItem(gridHolder, 0, 0);
        const l = p.x;
        const t = p.y;
        const r = p.x + cell.width;
        const b = p.y + cell.height;

        if (!_indicatorPlaced) {
            _indicatorPlaced = true;
            indicator.snapTo(l, t, r, b);
        } else {
            indicator.moveTo(l, t, r, b);
        }
    }

    property bool _indicatorPlaced: false

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true

            Row {
                spacing: Utils.s(Tokens.spacing.small) //qmllint disable missing-property
                SText {
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.locale().standaloneMonthName(root.displayMonth).toLocaleUpperCase()
                    color: Colors.primary

                    SMArea {
                        anchors.fill: parent
                        onClicked: {
                            root.displayMonth = root.today.getMonth();
                            root.displayYear = root.today.getFullYear();
                        }
                    }
                }

                SText {
                    horizontalAlignment: Text.AlignHCenter
                    text: root.displayYear

                    SMArea {
                        anchors.fill: parent
                        onClicked: {
                            root.displayMonth = root.today.getMonth();
                            root.displayYear = root.today.getFullYear();
                            root._indicatorPlaced = false;
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }

            IconButton {
                icon: "chevron_backward"
                onLeftClicked: {
                    root._indicatorPlaced = false;
                    if (root.displayMonth === 0) {
                        root.displayMonth = 11;
                        root.displayYear -= 1;
                    } else {
                        root.displayMonth -= 1;
                    }
                }
            }

            IconButton {
                icon: "chevron_forward"
                onLeftClicked: {
                    root._indicatorPlaced = false;
                    if (root.displayMonth === 11) {
                        root.displayMonth = 0;
                        root.displayYear += 1;
                    } else {
                        root.displayMonth += 1;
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
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: Colors.on_surface_variant
            }
        }

        Item {
            id: gridHolder
            Layout.fillWidth: true
            Layout.fillHeight: true

            StretchBar2D {
                id: indicator
                color: Colors.primary_container
                opacity: root.selectedInView ? 1 : 0
                scale: opacity > 0 ? 1 : 0.8

                Behavior on scale {
                    Pop {}
                }
            }

            MonthGrid {
                id: grid
                anchors.fill: parent
                month: root.displayMonth
                year: root.displayYear
                locale: Qt.locale()

                delegate: Item {
                    id: wrapper
                    required property var model

                    readonly property bool isToday: model.date.toDateString() === new Date().toDateString()
                    readonly property bool isCurrentMonth: model.month === grid.month
                    readonly property bool isSelected: isCurrentMonth && model.date.toDateString() === root.selectedDate.toDateString()

                    onIsSelectedChanged: if (isSelected)
                        root.syncIndicator(wrapper)
                    onXChanged: if (isSelected)
                        root.syncIndicator(wrapper)
                    onYChanged: if (isSelected)
                        root.syncIndicator(wrapper)
                    onWidthChanged: if (isSelected)
                        root.syncIndicator(wrapper)
                    onHeightChanged: if (isSelected)
                        root.syncIndicator(wrapper)
                    Component.onCompleted: if (isSelected)
                        root.syncIndicator(wrapper)

                    SText {
                        id: day
                        anchors.centerIn: parent
                        text: wrapper.model.day
                        font.weight: wrapper.isToday && !wrapper.isSelected ? 500 : 450
                        color: wrapper.isSelected ? Colors.on_primary_container: !wrapper.isCurrentMonth ? Qt.darker(Colors.on_surface_variant) : wrapper.isToday ? Colors.primary : Colors.on_surface_variant
                    }

                    SMArea {
                        enabled: wrapper.isCurrentMonth
                        onClicked: root.selectedDate = wrapper.model.date
                    }
                }
            }
        }
    }
}
