pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    // Night falls at 18:00 and lifts at 06:00.
    readonly property bool isNight: clock.hours >= 18 || clock.hours < 6
    property real nightness: isNight ? 1 : 0
    Behavior on nightness { enabled: root.animate; NumberAnimation { duration: 4000; easing.type: Easing.InOutQuad } }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    function mix(day: color, night: color): color {
        const t = nightness;
        return Qt.rgba(day.r + (night.r - day.r) * t, day.g + (night.g - day.g) * t, day.b + (night.b - day.b) * t, 1);
    }
    readonly property color ground: mix("#14100c", "#0b0f18")
    readonly property color dusk: mix("#2a2018", "#1a2230")
    readonly property color edge: mix("#4a3a2a", "#2c3a50")
    readonly property color dust: mix("#a08a6e", "#8292ab")
    readonly property color sand: mix("#e6d5b8", "#d5deec")
    readonly property color spice: mix("#d9772f", "#9db8dc")
    readonly property color ibad: "#4a9fe0"
    readonly property color danger: "#e0563a"
    readonly property string font: "Montserrat"

    // Every animation in the shell checks this: plugged in moves, battery is still.
    readonly property bool animate: !UPower.onBattery

    // niri, kitty and hyprlock cannot see this file, so each includes a small one that is rewritten here.
    FileView {
        id: niri
        path: Quickshell.shellPath("../niri/live.kdl")
        printErrors: false
    }
    FileView {
        id: kitty
        path: Quickshell.shellPath("../terminal/live.conf")
        printErrors: false
        // USR1 makes open kitty windows reload their config.
        onSaved: Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
    }
    FileView {
        id: lock
        path: Quickshell.shellPath("../lock/live.conf")
        printErrors: false
    }
    function syncNiri() {
        niri.setText((animate ? "" : "animations { off; }\n") + (isNight ? 'layout { border { inactive-color "#2c3a50"; }; }\n' : "") + "// written by the shell\n");
    }
    function syncTime() {
        lock.setText("$image = " + Quickshell.shellPath(isNight ? "../lock/night.jpg" : "../lock/day.jpg") + "\n"
            + (isNight ? "$ground = rgb(0b0f18)\n$text = rgb(d5deec)\n$dim = rgb(aab6ca)\n$accent = rgb(9db8dc)\n" : ""));
        kitty.setText(isNight ? "include night.conf\n" : "# written by the shell\n");
    }
    onAnimateChanged: syncNiri()
    onIsNightChanged: { syncNiri(); syncTime(); }
    Component.onCompleted: { syncNiri(); syncTime(); }
}
