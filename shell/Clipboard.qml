pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Picker {
    id: root
    WlrLayershell.namespace: "my-dune-clipboard"
    prompt: "Recall"
    readonly property var page: history.item
    items: open ? page?.entries ?? [] : []
    onQueryChanged: if (query.trim()) page?.loadAll()
    onEndReached: page?.loadAll()
    onChosen: entry => Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", entry.id])

    // Drop both the previews and their stdout buffer on close. Search and scrolling
    // still reach older entries, even when the first page has already loaded.
    Loader {
        id: history
        active: root.open
        sourceComponent: Process {
            id: reader
            property var entries: []
            property bool all: false
            function loadAll() {
                if (!root.open || all || running || entries.length < 250) return;
                all = true;
                running = true;
            }
            running: true
            command: all ? ["timeout", "-k", "1", "10", "cliphist", "list"]
                : ["timeout", "-k", "1", "10", "sh", "-c", "cliphist list | head -n 250"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const rows = [];
                    for (const line of text.split("\n")) {
                        const tab = line.indexOf("\t");
                        if (tab > 0) rows.push({ id: line.slice(0, tab), name: line.slice(tab + 1) });
                    }
                    reader.entries = rows;
                }
            }
            onExited: if (!reader.all && root.query.trim()) Qt.callLater(reader.loadAll)
        }
    }
    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.open = !root.open; }
    }
}
