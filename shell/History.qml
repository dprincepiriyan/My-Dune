import Quickshell.Io
import Quickshell.Wayland

// Notifications of this session. Choosing one shows it again in full.
Picker {
    id: root
    WlrLayershell.namespace: "my-dune-history"
    prompt: "Remember"
    items: open ? Study.history.map(entry => Object.assign({}, entry, {
        name: [entry.at, entry.app, entry.title, entry.body.replace(/\s+/g, " ")].filter(s => s).join("  ·  ")
    })) : []
    onChosen: entry => Study.show(entry.app, entry.title, entry.body, 15000)

    IpcHandler {
        target: "history"
        function toggle(): void { root.open = !root.open; }
    }
}
