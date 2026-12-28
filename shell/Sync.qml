import QtQuick
import Quickshell
import Quickshell.Io

// niri, kitty and hyprlock cannot see Theme.qml, so each includes a small file that is rewritten here.
// Apart from Theme.qml because the lock screen uses the colours but must not write anything.
Scope {
    id: sync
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
    FileView {
        id: gtk
        path: Quickshell.shellPath("../gtk/live.css")
        printErrors: false
    }
    FileView {
        id: zen
        path: Quickshell.shellPath("../apps/zen/live.css")
        printErrors: false
    }
    function syncNiri() {
        niri.setText((Theme.animate ? "" : "animations { off; }\n") + (Theme.isNight ? 'layout { border { inactive-color "#2c3a50"; }; }\n' : "") + "// written by the shell\n");
    }
    function syncTime() {
        lock.setText("$image = " + Quickshell.shellPath(Theme.isNight ? "../lock/night.jpg" : "../lock/day.jpg") + "\n"
            + (Theme.isNight ? "$ground = rgb(0b0f18)\n$text = rgb(d5deec)\n$dim = rgb(aab6ca)\n$accent = rgb(9db8dc)\n" : ""));
        gtk.setText(`@import url("${Theme.isNight ? "night" : "day"}.css");\n`);
        zen.setText(`@import url("${Theme.isNight ? "night" : "day"}.css");\n@import url("look.css");\n`);
        kitty.setText(Theme.isNight ? "include night.conf\n" : "# written by the shell\n");
    }
    Connections {
        target: Theme
        function onAnimateChanged() { sync.syncNiri(); }
        function onIsNightChanged() { sync.syncNiri(); sync.syncTime(); }
    }
    Component.onCompleted: { syncNiri(); syncTime(); }
}
