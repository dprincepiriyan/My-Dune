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
    property bool installed: false

    Process {
        command: ["test", "-x", root.script]
        running: true
        onExited: code => root.installed = code === 0
    }

    Process {
        id: bar
        command: ["timeout", "-k", "1", "15", root.script, "bar"]
        stdout: StdioCollector {
            // "Day 28 ▰▱▱ 337d left · 2/5 · Lv 3"
            onStreamFinished: {
                if (!text) return;
                try {
                    const [day, status] = JSON.parse(text).text.split(/ [▰▱]+ /);
                    root.day = day;
                    root.status = status ?? "";
                } catch (error) {
                    console.warn("Invalid lockin bar response", error);
                }
            }
        }
        onExited: {
            refresh.stop();
            settle.restart();
        }
    }
    // Ignore writes made by the script itself, including delayed file system events.
    Timer { id: settle; interval: 350 }
    Timer {
        id: refresh
        interval: 150
        onTriggered: if (!bar.running) bar.running = true
    }
    FileView {
        path: root.installed ? Quickshell.env("HOME") + "/.local/share/lockin/goals.json" : ""
        printErrors: false
        watchChanges: root.installed
        onFileChanged: {
            reload();
            if (!bar.running && !settle.running) refresh.restart();
        }
    }
    Timer {
        interval: 600000
        repeat: true
        running: root.installed
        triggeredOnStart: true
        onTriggered: if (!bar.running) bar.running = true
    }
}
