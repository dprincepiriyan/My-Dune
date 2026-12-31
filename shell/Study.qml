pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "study.js" as Logic

// Study mode: 25 quiet minutes. Also holds do not disturb and the notification history.
Singleton {
    id: root
    readonly property int length: 25 * 60000
    readonly property bool running: saved.until > 0
    readonly property bool quiet: running || saved.muted
    readonly property real left: running ? Math.min(length, Math.max(0, saved.until - clock.date.getTime())) : 0
    readonly property int minutes: Math.ceil(left / 60000)
    // The worm's way to the thumper, 0 to 1. On battery it moves once a minute.
    readonly property real progress: 1 - (Theme.animate ? left : minutes * 60000) / length
    // Always read from `saved`: that is filled in only after Component.onCompleted, so a copy made there is empty.
    readonly property var history: JSON.parse(saved.history)
    readonly property alias held: saved.held

    // Survives a reload of the shell, not a restart. Messages are never written to disk.
    PersistentProperties {
        id: saved
        reloadableId: "study"
        property real until: 0
        property bool muted: false
        property int held: 0 // came in while quiet
        property string history: "[]" // text, because a list does not survive a reload
    }
    function savedText(value, limit) {
        if (value.length <= limit) return value;
        const finish = /[\uD800-\uDBFF]/.test(value[limit - 1]) ? limit - 1 : limit;
        return value.slice(0, finish);
    }
    // The wall clock, not a Timer: those stand still while the laptop sleeps.
    SystemClock {
        id: clock
        enabled: root.running
        precision: SystemClock.Seconds
        // Not `left`: it is still 0 at the tick that comes with starting.
        onDateChanged: if (saved.until > 0 && date.getTime() >= saved.until) root.finish()
    }
    onQuietChanged: if (quiet) saved.held = 0

    function toggle() { saved.until = running ? 0 : Date.now() + length; }
    function mute() { saved.muted = !saved.muted; }
    function stop() { saved.until = 0; saved.muted = false; }
    function finish() {
        const waiting = held;
        // Long past the end means the laptop slept through it: not a harvest.
        const done = Date.now() - saved.until < 60000;
        if (done) harvest();
        saved.until = 0;
        show("Study", done ? "The worm has come" : "The worm went by", (done ? "25 minutes done. Take a break." : "The laptop slept through the end, so this one does not count.")
            + (waiting ? `\n${waiting} notification${waiting > 1 ? "s" : ""} waited: Super+Shift+N.` : ""), 0);
    }
    // One line per finished session, only ever added to: the date and the minutes.
    property var log: []
    readonly property string logPath: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/my-dune/study"
    FileView {
        id: file
        path: root.logPath
        printErrors: false
        onLoaded: root.log = Logic.parse(text())
    }
    Process { id: append; onExited: file.reload() }
    function harvest() {
        append.command = ["sh", "-c", 'mkdir -p "$(dirname "$1")" && echo "$2" >>"$1"', "sh", logPath,
            Qt.formatDate(new Date(), "yyyy-MM-dd") + " " + Math.round(length / 60000)];
        append.running = true;
    }
    // Our own popups: shown even when quiet, and not remembered.
    function show(app, title, body, timeout) {
        Quickshell.execDetached(["notify-send", "-e", "-c", "my-dune", "-t", String(timeout), "-a", app, "--", title, body]);
    }
    function remember(notification, critical) {
        if (notification.transient) return;
        const known = history.some(e => e.id === notification.id);
        if (quiet && !critical && !known) saved.held++;
        const at = Qt.formatDateTime(new Date(), "HH:mm");
        saved.history = JSON.stringify(Logic.remember(history, {
            id: notification.id,
            at,
            app: savedText(notification.appName, 256),
            title: savedText(notification.summary, 1024),
            body: savedText(notification.body, 16384)
        }));
    }

    IpcHandler {
        target: "study"
        function toggle(): void { root.toggle(); }
        function mute(): void { root.mute(); }
    }
}
