pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    readonly property color night: "#14100c"
    readonly property color dusk: "#2a2018"
    readonly property color dust: "#a08a6e"
    readonly property color sand: "#e6d5b8"
    readonly property color spice: "#d9772f"
    readonly property color ibad: "#4a9fe0"
    readonly property color danger: "#e0563a"
    readonly property string font: "Montserrat"

    // Every animation in the shell checks this: plugged in moves, battery is still.
    readonly property bool animate: !UPower.onBattery

    // niri reloads this file by itself, so its animations follow the charger too.
    FileView {
        id: power
        path: Quickshell.shellPath("../niri/power.kdl")
        printErrors: false
    }
    function syncNiri() {
        power.setText(animate ? "// plugged in\n" : "animations { off; }\n");
    }
    onAnimateChanged: syncNiri()
    Component.onCompleted: syncNiri()
}
