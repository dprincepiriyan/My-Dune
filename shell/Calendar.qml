pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Io
import Quickshell.Wayland
import "study.js" as Logic

// Below the clock: the month, the weather and what study mode has brought in.
Flyout {
    id: root
    property date today: new Date()
    property bool moving: false // typing a new city
    readonly property var report: Logic.report(Study.log, today)
    WlrLayershell.namespace: "my-dune-calendar"
    centred: true
    title: Qt.formatDate(new Date(grid.year, grid.month, 1), "MMMM yyyy")
    action: grid.month !== today.getMonth() || grid.year !== today.getFullYear() ? "Today" : ""
    onActed: turn(0)
    onOpened: { today = new Date(); turn(0); moving = false; Weather.refresh(); grid.forceActiveFocus(); }

    function turn(by) {
        const to = by ? new Date(grid.year, grid.month + by, 1) : today;
        grid.year = to.getFullYear();
        grid.month = to.getMonth();
    }
    IpcHandler {
        target: "calendar"
        function toggle(): void { root.open = !root.open; }
    }

    DayOfWeekRow {
        width: root.innerWidth
        padding: 0
        locale: grid.locale
        delegate: Flyout.Label {
            required property string shortName
            horizontalAlignment: Text.AlignHCenter
            text: shortName.toUpperCase()
            font { pixelSize: 9; letterSpacing: 1 }
        }
    }
    MonthGrid {
        id: grid
        width: root.innerWidth
        height: 200
        padding: 0
        focus: true
        Keys.onLeftPressed: root.turn(-1)
        Keys.onRightPressed: root.turn(1)
        delegate: Item {
            id: day
            required property var model
            readonly property bool now: model.year === root.today.getFullYear() && model.month === root.today.getMonth() && model.day === root.today.getDate()
            readonly property int studied: Study.log[Logic.key(new Date(model.year, model.month, model.day))] ?? 0
            opacity: model.month === grid.month ? 1 : 0.3
            Rectangle { anchors.centerIn: parent; width: 28; height: 28; color: "transparent"; border { width: day.now ? 1 : 0; color: Theme.ibad } }
            Flyout.Label { anchors.centerIn: parent; text: day.model.day; font.pixelSize: 12; color: day.now ? Theme.sand : Theme.dust }
            // Spice: one session is faint, four or more glow.
            Rectangle {
                visible: day.studied > 0
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 1 }
                width: 12; height: 3
                color: Theme.spice
                opacity: Math.min(1, 0.25 + day.studied / 130)
            }
        }
        WheelHandler { onWheel: event => root.turn(event.angleDelta.y > 0 ? -1 : 1) }
    }
    Item {
        width: root.innerWidth
        height: 14
        Flyout.Press { text: "‹ Before"; onPressed: root.turn(-1) }
        Flyout.Press { anchors.right: parent.right; text: "After ›"; onPressed: root.turn(1) }
    }

    Rectangle { width: root.innerWidth; height: 1; color: Theme.edge }
    Item {
        width: root.innerWidth
        height: 34
        Flyout.Label { text: "Spice harvested this week"; }
        Flyout.Label { anchors.right: parent.right; text: Logic.hours(root.report.week); color: Theme.sand }
        Flyout.Label { anchors.bottom: parent.bottom; text: "Last week " + Logic.hours(root.report.last) }
        Flyout.Label { anchors { right: parent.right; bottom: parent.bottom } text: root.report.streak + (root.report.streak === 1 ? " day" : " days") + " in a row" }
    }

    Rectangle { width: root.innerWidth; height: 1; color: Theme.edge }
    Item {
        visible: Weather.city !== "" && !root.moving
        width: root.innerWidth
        height: 56
        Flyout.Label {
            text: Weather.now ? Weather.now.temp + "°" : ""
            color: Theme.sand
            font { pixelSize: 26; weight: Font.Light }
        }
        Flyout.Press { anchors.right: parent.right; text: Weather.now?.place ?? Weather.city; onPressed: root.moving = true }
        Flyout.Label {
            anchors.right: parent.right; y: 18
            text: Weather.now ? `${Weather.sky}  ·  ${Weather.now.low}° to ${Weather.now.high}°  ·  ${Weather.now.wind} km/h` : Weather.problem || "Reading the sky..."
        }
        Flyout.Label { anchors.bottom: parent.bottom; text: Weather.advice; color: Theme.spice }
    }
    Column {
        visible: Weather.city === "" || root.moving
        width: root.innerWidth
        spacing: 8
        TextInput {
            id: city
            width: parent.width
            height: 26
            clip: true
            maximumLength: 80
            activeFocusOnTab: true
            color: Theme.sand
            selectionColor: Theme.ibad
            font { family: Theme.font; pixelSize: 13 }
            Accessible.name: "City for the weather"
            onVisibleChanged: { text = ""; if (visible && root.moving) forceActiveFocus(); }
            Keys.onReturnPressed: if (text.trim()) { Weather.move(text); root.moving = false; grid.forceActiveFocus(); }
            Flyout.Label { visible: !parent.text; text: "Your city, then Enter"; font.pixelSize: 13 }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.ibad }
        }
        Flyout.Label { text: "The city is sent to open-meteo.com for the weather"; font.pixelSize: 10 }
    }
}
