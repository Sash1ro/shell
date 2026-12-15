import qs.enums
import qs.services
import ".."

LauncherMode {
    readonly property var cmds: [
        {
            name: "clipboard",
            comment: "show the system clipboard",
            icon: "content_paste_search",
            execute: () => PanelService.payload = LauncherType.Clip
        },
        {
            name: "files",
            comment: "search accross the system files",
            icon: "folder",
            execute: () => PanelService.payload = LauncherType.Files
        },
        {
            name: "wallpapers",
            comment: "show the wallpaper panel",
            icon: "wallpaper",
            execute: () => PanelService.toggle(PopupId.WallSwitcher, PanelService.screen)
        }
    ]

    function accepts(kind, query) {
        return kind === LauncherType.Runner && query.startsWith("/");
    }

    function items(q) {
        const cmd = q.slice(1);
        return cmd === "" ? cmds : cmds.filter(c => matches(c.name, cmd));
    }

    function row(item) {
        return {
            thumb: "",
            glyph: item?.icon ?? "",
            title: item?.name ?? "",
            comment: item?.comment ?? ""
        };
    }

    function activate(item) {
        item.execute();
    }

    placeholder: qsTr("run...")
    icon: "action_key"
    keepOpen: true
}
