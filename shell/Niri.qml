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

    function handle(event) {
        if (event.WorkspacesChanged) {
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
