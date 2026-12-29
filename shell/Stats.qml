pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "stats.js" as Parse

Singleton {
    id: root
    property int cpu: 0
    property var memory: ({ gib: 0, percent: 0 })
    property int temp: 0
    property var ticks: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const now = Parse.cpuTicks(text());
            if (root.ticks) root.cpu = Parse.cpuPercent(root.ticks, now);
            root.ticks = now;
        }
    }
    FileView { id: meminfo; path: "/proc/meminfo"; onLoaded: root.memory = Parse.memory(text()) }
    FileView { id: sensor; onLoaded: root.temp = Math.round(Number(text()) / 1000) }

    // hwmon numbers change between boots, so look the CPU sensor up by name.
    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do case $(cat \"$h/name\") in coretemp|k10temp|zenpower) echo \"$h/temp1_input\"; break;; esac; done"]
        stdout: SplitParser { onRead: line => sensor.path = line }
    }
    Timer {
        interval: 3000; repeat: true; running: true
        onTriggered: { stat.reload(); meminfo.reload(); if (sensor.path) sensor.reload(); }
    }
}
