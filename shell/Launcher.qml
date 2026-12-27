import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Picker {
    id: root
    WlrLayershell.namespace: "my-dune-launcher"
    prompt: "Speak"
    stormy: true
    items: [...DesktopEntries.applications.values].sort((a, b) => a.name.localeCompare(b.name))
    onChosen: app => {
        if (app.runInTerminal)
            Quickshell.execDetached({ command: ["kitty", "-c", Quickshell.shellPath("../terminal/kitty.conf"), ...app.command], workingDirectory: app.workingDirectory });
        else
            app.execute();
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open = !root.open; }
    }
}
