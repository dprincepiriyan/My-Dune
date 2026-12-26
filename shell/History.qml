import Quickshell.Io
import Quickshell.Wayland

// Notifications of this session. Choosing one shows it again in full.
Picker {
    id: root
    WlrLayershell.namespace: "my-dune-history"
    prompt: "Remember"
    items: Study.history
    onChosen: entry => Study.show(entry.app, entry.title, entry.body, 15000)

    IpcHandler {
        target: "history"
        function toggle(): void { root.open = !root.open; }
    }
}
