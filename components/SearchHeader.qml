pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

ColumnLayout {
    id: root

    property string icon: "search"
    property string placeholder: ""
    property alias text: field.text
    default property alias trailing: topBar.data

    signal accepted
    signal keyPressed(var event)

    function focusInput() {
        field.forceActiveFocus();
    }

    spacing: 0
    Component.onCompleted: field.forceActiveFocus()

    RowLayout {
        id: topBar

        Layout.fillWidth: true
        Layout.preferredHeight: Utils.s(30)
        Layout.bottomMargin: Utils.s(Tokens.spacing.verySmall)
        spacing: Utils.s(Tokens.spacing.big)

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: Utils.s(120)
            Layout.rightMargin: Utils.s(14)
            spacing: Utils.s(Tokens.spacing.medium)

            TextIcon {
                color: Colors.on_surface_variant
                text: root.icon
            }

            STextInput {
                id: field

                Layout.fillWidth: true
                placeholder: root.placeholder
                focus: true
                onAccepted: root.accepted()

                Keys.onPressed: event => {
                    event.accepted = false;
                    root.keyPressed(event);
                }

                Keys.onEscapePressed: event => {
                    if (text !== "") {
                        text = "";
                        event.accepted = true;
                    } else {
                        event.accepted = false;
                    }
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        Layout.bottomMargin: Utils.s(Tokens.spacing.small)
        color: Colors.outline_variant
    }
}
