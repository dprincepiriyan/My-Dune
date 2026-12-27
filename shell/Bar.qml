import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    required property var modelData
    signal leave
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: 34
    color: Qt.alpha(Theme.ground, 0.72)

    readonly property var places: Niri.workspaces.filter(w => w.output === screen.name)
    readonly property int current: places.findIndex(w => w.is_active)

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected)?.networks.values.find(n => n.connected)

    // What plays now, else what played last, so that a second click resumes what the first one paused.
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var played: null
    onPlayingChanged: if (playing) played = playing
    readonly property var player: playing ?? (Mpris.players.values.includes(played) ? played : Mpris.players.values.find(p => p.trackTitle)) ?? null

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        id: row
        anchors { left: parent.left; leftMargin: 10; top: parent.top; bottom: parent.bottom }
        Repeater {
            id: labels
            // A count, not the list: a new list would rebuild every label and kill the animations.
            model: bar.places.length
            Item {
                id: place
                required property int index
                readonly property var workspace: bar.places[index]
                readonly property bool active: index === bar.current
                height: parent.height
                width: label.implicitWidth + 22

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: (place.workspace?.name ?? place.workspace?.idx ?? "").toString().toUpperCase()
                    color: place.active ? Theme.sand : hover.containsMouse ? Theme.spice : Theme.dust
                    font { family: Theme.font; pixelSize: 10; letterSpacing: 2; weight: Font.Medium }
                    Behavior on color { enabled: Theme.animate; ColorAnimation { duration: 300 } }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Niri.focus(place.workspace.name ?? place.workspace.idx)
                }
            }
        }
    }

    Rectangle {
        readonly property Item target: labels.count > bar.current && bar.current >= 0 ? labels.itemAt(bar.current) : null
        anchors.bottom: parent.bottom
        height: 2
        x: target ? row.x + target.x + 10 : 0
        width: target ? target.width - 20 : 0
        color: Theme.ibad
        Behavior on x { enabled: Theme.animate; NumberAnimation { duration: 600; easing.type: Easing.OutExpo } }
        Behavior on width { enabled: Theme.animate; NumberAnimation { duration: 600; easing.type: Easing.OutExpo } }
    }

    Link {
        // Hidden without the lockin script, and when many workspaces push it into the clock.
        visible: Goals.day !== "" && x + width < (study.visible ? study.x - 20 : bar.width / 2 - 50)
        anchors { left: row.right; leftMargin: 20 }
        label: Goals.day.toUpperCase()
        value: Goals.status
        maxWidth: 220
        onClicked: Quickshell.execDetached([Goals.script, "open", "daily"])
    }

    Link {
        id: study
        visible: Study.quiet && x > row.x + row.width + 10
        x: bar.width / 2 - 60 - width
        label: Study.running ? "STUDY" : "QUIET"
        value: Study.running ? Study.minutes + " min" : Study.held + " held"
        onClicked: Study.stop()
    }
    Worm { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } }

    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.sand
        font { family: Theme.font; pixelSize: 13; letterSpacing: 6; weight: Font.Medium }
    }

    Link {
        readonly property real room: stats.x - 30 - x
        visible: bar.player !== null && bar.player.trackTitle !== "" && room > 160
        x: bar.width / 2 + 60
        label: bar.player?.isPlaying ? "PLAYING" : "PAUSED"
        value: [bar.player?.trackTitle, bar.player?.trackArtist].filter(s => s).join("  ·  ")
        maxWidth: Math.min(260, room - 65)
        onClicked: if (bar.player.canTogglePlaying) bar.player.togglePlaying()
    }

    TrayMenu { id: menu; anchor.window: bar }

    Row {
        id: stats
        anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
        spacing: 14
        Repeater {
            model: SystemTray.items
            Image {
                id: icon
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: 16; height: 16
                sourceSize { width: 32; height: 32 }
                source: modelData.icon
                Accessible.name: modelData.title
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        const item = icon.modelData;
                        if (item.hasMenu && (event.button === Qt.RightButton || item.onlyMenu)) menu.show(item.menu, icon.mapToItem(null, 0, 0).x);
                        else item.activate();
                    }
                }
            }
        }
        Link {
            // Too narrow a bar would run into the clock.
            visible: bar.width >= 1200 && Networking.devices.values.length > 0
            label: "WIFI"
            value: !Networking.wifiEnabled ? "Off" : bar.wifi?.name ?? "Not connected"
            onClicked: Quickshell.execDetached(["kitty", "-c", Quickshell.shellPath("../terminal/kitty.conf"), "--class", "my-dune-float", "nmtui", "connect"])
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Link {
            readonly property var adapter: Bluetooth.defaultAdapter
            visible: bar.width >= 1200 && adapter !== null
            label: "BT"
            value: !adapter?.enabled ? "Off" : Bluetooth.devices.values.find(d => d.connected)?.name ?? "On"
            onClicked: Quickshell.execDetached(["blueman-manager"])
            onToggled: adapter.enabled = !adapter.enabled
        }
        Stat { anchors.verticalCenter: parent.verticalCenter; label: "CPU"; value: Stats.cpu + "%"; high: Stats.cpu >= 90 }
        Stat { anchors.verticalCenter: parent.verticalCenter; label: "RAM"; value: Stats.memory.gib.toFixed(1) + "G"; high: Stats.memory.percent >= 90 }
        Stat { anchors.verticalCenter: parent.verticalCenter; visible: Stats.temp > 0; label: "TEMP"; value: Stats.temp + "°"; high: Stats.temp >= 90 }
        Water { anchors.verticalCenter: parent.verticalCenter }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "⏻"
            color: off.containsMouse ? Theme.danger : Theme.sand
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 }
            Accessible.role: Accessible.Button
            Accessible.name: "Power menu"
            // Reaches into the corner of the screen.
            MouseArea { id: off; anchors { fill: parent; margins: -8; rightMargin: -20 } hoverEnabled: true; onClicked: bar.leave() }
        }
    }
}
