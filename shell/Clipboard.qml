import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Picker {
    id: root
    WlrLayershell.namespace: "my-dune-clipboard"
    prompt: "Recall"
    onOpened: history.running = true
    onChosen: entry => Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", entry.id])

    // Newest first, one "id<tab>preview" per line.
    Process {
        id: history
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(line => line).map(line => {
                const tab = line.indexOf("\t");
                return { id: line.slice(0, tab), name: line.slice(tab + 1) };
            })
        }
    }
    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.open = !root.open; }
    }
}
