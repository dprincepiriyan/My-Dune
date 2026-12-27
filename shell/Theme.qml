pragma Singleton
import QtQuick
import Quickshell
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
    readonly property real water: UPower.displayDevice.percentage
    readonly property bool lowWater: UPower.onBattery && UPower.displayDevice.isLaptopBattery && water <= 0.2
}
