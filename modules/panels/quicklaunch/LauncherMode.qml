import QtQuick

QtObject {
    property string placeholder: ""
    property string icon: ""
    property bool keepOpen: false
    property bool customSubmit: false

    property string emptyIcon: "search"
    property string emptyText: ""
    property string notFoundIcon: "sentiment_dissatisfied"
    property string notFoundText: qsTr("Not found")
    property bool loading: false

    function accepts(kind: int, query: string): bool {
        return false;
    }

    function items(query: string): var {
        return [];
    }

    function row(item): var {
        return {
            thumb: "",
            glyph: "",
            title: item?.name ?? "",
            comment: item?.comment ?? ""
        };
    }

    function activate(item): void {
    }

    function submit(rawQuery: string): bool {
        return false;
    }

    function matches(text, q: string): bool {
        return (text ?? "").trim().toLowerCase().includes(q);
    }
}
