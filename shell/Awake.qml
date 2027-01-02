pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Keeps the screen on and unlocked while nobody touches anything. Off again after a restart.
Singleton {
    readonly property alias on: saved.on
    function toggle() { saved.on = !saved.on; }
    PersistentProperties {
        id: saved
        reloadableId: "awake"
        property bool on: false
    }
    // hypridle waits for this. Not Wayland's own inhibitor: that stops when a full-screen window covers the bar.
    Process {
        running: saved.on
        // cat ends when the shell does, so a crash cannot keep the screen on for ever.
        command: ["systemd-inhibit", "--what=idle", "--who=My-Dune", "--why=Kept awake from the bar", "cat"]
        stdinEnabled: true
    }
}
