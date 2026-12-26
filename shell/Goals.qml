pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The lockin script's bar text. Running it also sends its morning, 9pm and weekly reminders.
Singleton {
    id: root
    property string day: ""
    property string status: ""
    readonly property string script: Quickshell.env("HOME") + "/.config/scripts/lockin"
    property string seen: ""

    Process {
        id: bar
        command: [root.script, "bar"]
        stdout: StdioCollector {
            // "Day 28 ▰▱▱ 337d left · 2/5 · Lv 3"
            onStreamFinished: if (text) [root.day, root.status] = JSON.parse(text).text.split(/ [▰▱]+ /)
        }
        onExited: file.reload()
    }
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/share/lockin/goals.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        // The script saves this file on every run, so only new content may start it again.
        onLoaded: if (!bar.running && text() !== root.seen) { root.seen = text(); bar.running = true; }
    }
    Timer { interval: 600000; repeat: true; running: true; triggeredOnStart: true; onTriggered: bar.running = true }
}
