pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import Quickshell
import Quickshell.Hyprland
import QtQuick

/**
 * The tiling engine keybind (Super+Ctrl+Tab), seen from the shell.
 *
 * hyprland/lib's cycle_layout() switches general:layout and remembers the choice itself (in a
 * state file, so no config file is written and Hyprland does not reload), then reports
 * `iilayout,<step>,<layout>,<a;b;c>` as a custom event. This only turns that into what the OSD
 * draws: every layout in the cycle, and which one is on.
 */
Singleton {
    id: root

    /// The cycle as the keybind sent it: [{ value, label, icon }].
    property var options: []
    /// Index into `options` of the layout now in use.
    property int index: 0
    /// Grows or shrinks by one per press and never wraps, so the OSD strip can keep scrolling
    /// the way the keys went instead of jumping back at the end of the list.
    property int position: 0

    signal switched

    readonly property var known: ({
        "dwindle": { label: Translation.tr("Dwindle"), icon: "splitscreen" },
        "master": { label: Translation.tr("Master"), icon: "view_sidebar" },
        "scrolling": { label: Translation.tr("Scrolling"), icon: "view_carousel" },
        "lua:zscroll": { label: Translation.tr("Rows"), icon: "view_agenda" },
        "monocle": { label: Translation.tr("Monocle"), icon: "crop_square" }
    })

    function describe(value: string): var {
        const entry = root.known[value];
        if (entry) return { value: value, label: entry.label, icon: entry.icon };
        // A layout this file does not know: "lua:foo" reads as "Foo".
        const bare = value.replace(/^lua:/, "");
        return { value: value, label: bare.charAt(0).toUpperCase() + bare.slice(1), icon: "view_quilt" };
    }

    function _onEvent(data: string): void {
        const parts = data.split(",");
        const step = Number(parts[1]) || 1;
        const current = parts[2] ?? "";
        const list = (parts[3] ?? "").split(";").filter(name => name.length > 0);
        if (current === "" || list.length === 0) return;
        root.options = list.map(name => root.describe(name));
        root.index = Math.max(0, list.indexOf(current));
        root.position += step;
        root.switched();
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name !== "custom")
                return;
            const data = String(event.data);
            if (data.startsWith("iilayout,"))
                root._onEvent(data);
        }
    }
}
