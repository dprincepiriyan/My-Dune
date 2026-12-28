import QtQuick
import Quickshell

// On the wallpaper: the time, the date and a line for the day.
Column {
    id: root
    spacing: 6
    // Written for this desktop, not taken from the books or films.
    readonly property list<string> lines: [
        "The dune moves one grain at a time.", "Walk without rhythm. Work with it.", "Water first. Everything else can wait.",
        "The storm does not ask if you are ready.", "Who fears the sand never sees the worm.", "Patience is a well that others walk past.",
        "Plans are maps of a desert that has moved.", "Small steps leave no trace, and still arrive.", "The quiet ones hear the thumper first.",
        "Every drop you save today, you drink tomorrow.", "Night comes to every desert. So does morning.", "Sharpen the blade before you need it.",
        "The spice is under the hard ground.", "A full stillsuit beats a full purse."
    ]
    SystemClock { id: clock; precision: SystemClock.Minutes }
    component Line: Text {
        color: Theme.sand
        style: Text.Outline
        styleColor: Qt.alpha(Theme.ground, 0.25)
        font { family: Theme.font; pixelSize: 14; weight: Font.Medium }
    }
    Line { text: Qt.formatDateTime(clock.date, "HH:mm"); font { pixelSize: 72; weight: Font.Light } }
    Line { text: Qt.formatDateTime(clock.date, "dddd d MMMM").toUpperCase(); font { pixelSize: 12; letterSpacing: 3 } }
    Item { width: 1; height: 8 }
    Line {
        // Days since 1970, so each day has its own line until all have been used.
        text: root.lines[Math.floor((clock.date.getTime() - clock.date.getTimezoneOffset() * 60000) / 86400000) % root.lines.length]
        opacity: 0.85
    }
}
