import QtQuick
import Quickshell

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: 34
    color: Qt.alpha(Theme.ground, 0.72)

    readonly property var places: Niri.workspaces.filter(w => w.output === screen.name)
    readonly property int current: places.findIndex(w => w.is_active)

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

    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.sand
        font { family: Theme.font; pixelSize: 13; letterSpacing: 6; weight: Font.Medium }
    }

    Row {
        anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
        spacing: 14
        Stat { anchors.verticalCenter: parent.verticalCenter; label: "CPU"; value: Stats.cpu + "%"; high: Stats.cpu >= 90 }
        Stat { anchors.verticalCenter: parent.verticalCenter; label: "RAM"; value: Stats.memory.gib.toFixed(1) + "G"; high: Stats.memory.percent >= 90 }
        Stat { anchors.verticalCenter: parent.verticalCenter; visible: Stats.temp > 0; label: "TEMP"; value: Stats.temp + "°"; high: Stats.temp >= 90 }
        Water { anchors.verticalCenter: parent.verticalCenter }
    }
}
