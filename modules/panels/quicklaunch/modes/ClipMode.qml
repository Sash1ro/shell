import qs.enums
import qs.services
import ".."
import "../../../../lib/fuzzysort.js" as Fuzzy

LauncherMode {
    property int maxRow: 300

    function accepts(kind, query) {
        return kind === LauncherType.Clip;
    }

    function title(c): string {
        const t = (c?.text ?? "").replace(/\n/g, " ");
        const m = t.match(/^\[\[ binary data (.*) \]\]$/);
        return m ? qsTr("Image - ") + m[1] : t;
    }

    function items(q) {
        const history = Clipboard.history ?? [];
        if (!q || q.trim() === "")
            return history.slice(0, maxRow);

        return Fuzzy.go(q, history, {
            key: c => title(c),
            limit: maxRow,
            threshold: 0.3
        }).map(r => r.obj);
    }

    function row(item) {
        const thumb = item?.image ?? "";
        return {
            thumb: thumb,
            glyph: thumb !== "" ? "" : (item?.isImage ? "image" : "content_paste"),
            title: title(item),
            comment: ""
        };
    }

    function activate(item) {
        Clipboard.copy(item.id);
    }

    placeholder: qsTr("clipboard...")
    icon: "content_paste_search"
    emptyIcon: "content_paste_off"
    emptyText: qsTr("Clipboard is empty")
}
