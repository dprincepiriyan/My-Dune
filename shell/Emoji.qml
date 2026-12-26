import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Picker {
    id: root
    WlrLayershell.namespace: "my-dune-emoji"
    prompt: "Express"
    onChosen: emoji => Quickshell.execDetached(["wl-copy", emoji.symbol])

    // One "symbol name" per line. The name comes first in the list so search finds it.
    FileView {
        path: Quickshell.shellPath("emoji.txt")
        onLoaded: root.items = text().trim().split("\n").map(line => {
            const space = line.indexOf(" ");
            const symbol = line.slice(0, space);
            return { symbol: symbol, name: line.slice(space + 1) + "   " + symbol };
        })
    }
    IpcHandler {
        target: "emoji"
        function toggle(): void { root.open = !root.open; }
    }
}
