pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var workspaces: []

    function focus(place) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(place)]);
    }

    // Older niri versions only report the window's logical size.
    property var windows: ({})
    function geometry(w) {
        return { is_fullscreen: w.is_fullscreen, size: w.layout?.window_size };
    }
    function covered(screen) {
        if (!screen) return false;
        const current = workspaces.find(w => w.output === screen.name && w.is_active);
        const window = windows[current?.active_window_id];
        if (!window) return false;
        return window.is_fullscreen ?? (window.size?.[0] === screen.width
            && window.size?.[1] === screen.height);
    }

    function handle(event) {
        if (event.WindowsChanged) {
            const next = {};
            for (const w of event.WindowsChanged.windows) next[w.id] = geometry(w);
            windows = next;
        } else if (event.WindowOpenedOrChanged) {
            const w = event.WindowOpenedOrChanged.window;
            const before = windows[w.id];
            const size = w.layout?.window_size;
            if (!before || before.is_fullscreen !== w.is_fullscreen || before.size?.[0] !== size?.[0]
                    || before.size?.[1] !== size?.[1]) {
                windows[w.id] = geometry(w);
                windowsChanged();
            }
        } else if (event.WindowLayoutsChanged) {
            // Entering or leaving full screen only sends this.
            for (const [id, layout] of event.WindowLayoutsChanged.changes) if (windows[id]) windows[id].size = layout.window_size;
            windowsChanged();
        } else if (event.WindowClosed) {
            delete windows[event.WindowClosed.id];
            windowsChanged();
        } else if (event.WorkspacesChanged) {
            workspaces = event.WorkspacesChanged.workspaces.sort((a, b) => a.idx - b.idx);
        } else if (event.WorkspaceActivated) {
            const id = event.WorkspaceActivated.id;
            const output = workspaces.find(w => w.id === id)?.output;
            workspaces = workspaces.map(w => w.output === output ? Object.assign({}, w, { is_active: w.id === id }) : w);
        } else if (event.WorkspaceActiveWindowChanged) {
            const change = event.WorkspaceActiveWindowChanged;
            workspaces = workspaces.map(w => w.id === change.workspace_id ? Object.assign({}, w, { active_window_id: change.active_window_id }) : w);
        }
    }

    Process {
        running: true
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser { onRead: line => root.handle(JSON.parse(line)) }
    }
}
