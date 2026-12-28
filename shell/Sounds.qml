pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Small sounds: a thumper for popups, wind for the lock, a tick for the volume. Silent until turned on in the sound panel.
Singleton {
    id: root
    property bool on: false
    Component.onCompleted: on = file.text().trim() === "on"
    function play(name) {
        // One at a time: a held volume key must not start a crowd.
        if (on && !player.running) player.exec(["pw-play", "--volume=0.5", Quickshell.shellPath(`../sounds/${name}.ogg`)]);
    }
    function toggle() {
        on = !on;
        file.setText(on ? "on\n" : "off\n");
        play("thumper");
    }
    Process { id: player }
    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/my-dune/sounds"
        printErrors: false
        blockLoading: true
    }
}
