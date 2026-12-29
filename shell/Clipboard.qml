pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Picker {
    id: root
    WlrLayershell.namespace: "my-dune-clipboard"
    prompt: "Recall"
    items: history.item?.entries ?? []
    onChosen: entry => Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", entry.id])

    // Drops the previews and their stdout buffer on close. cliphist itself keeps 750 at most.
    Loader {
        id: history
        active: root.open
        sourceComponent: Process {
            id: reader
            property var entries: []
            running: true
            command: ["timeout", "-k", "1", "10", "cliphist", "list"]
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
        }
    }
    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.open = !root.open; }
    }
}
