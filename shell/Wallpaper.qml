pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: wallpaper
    required property var modelData
    property bool paused: false
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.ground
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "my-dune-wallpaper"

    ShaderEffect {
        id: dunes
        property real night: Theme.nightness
        anchors.fill: parent
        visible: false
        layer.enabled: true
        // Only the cached background is downsampled. Text and moving sand stay native.
        layer.smooth: true
        layer.textureSize: Qt.size(Math.max(1, Math.round(width * scaleFactor)), Math.max(1, Math.round(height * scaleFactor)))
        readonly property real scaleFactor: Math.min(Screen.devicePixelRatio,
            Math.sqrt(2560 * 1440 / Math.max(1, width * height)))
        property real aspect: width / Math.max(height, 1)
        fragmentShader: "dunes.frag.qsb"
    }

    ShaderEffect {
        id: sand
        property real night: Theme.nightness
        anchors.fill: parent
        property var land: dunes
        property real time: 0
        property real aspect: dunes.aspect
        // Wormsign: from 40% CPU something stirs, and after 8 seconds at 90% it surfaces.
        property real hot: 0 // seconds at 90% or more
        property bool up: false
        property real stir: Theme.animate ? Math.max(0, Math.min(1, (Stats.cpu - 40) / 50)) : 0
        property real rise: up && Theme.animate ? 1 : 0
        property real where: 0
        Behavior on stir { enabled: Theme.animate; NumberAnimation { duration: 3000 } }
        Behavior on rise { enabled: Theme.animate; NumberAnimation { duration: 3000; easing.type: Easing.InOutQuad } }
        fragmentShader: "sand.frag.qsb"
        FrameAnimation {
            running: Theme.animate && wallpaper.visible && !wallpaper.paused && !Niri.covered(wallpaper.screen)
            onTriggered: {
                const dt = Math.min(frameTime, 0.1);
                sand.time = (sand.time + dt) % 3600;
                sand.hot = Stats.cpu >= 90 ? sand.hot + dt : 0;
                // Surfaces only where it can be seen.
                sand.up = sand.hot > 8 && (sand.up || (sand.where > 0.25 && sand.where < 0.75));
                // Crosses in 40 seconds, and stands still while its mouth is up.
                if (sand.stir > 0) sand.where = (sand.where + dt / 40 * (1 - sand.rise)) % 1;
            }
        }
    }

    Saying {
        x: parent.width * 0.08; y: parent.height * 0.14
        // Windows are a little see-through: no words behind words.
        opacity: Niri.workspaces.some(w => w.output === wallpaper.screen.name && w.is_active && w.active_window_id !== null) ? 0 : 1
        Behavior on opacity { enabled: Theme.animate; NumberAnimation { duration: 300 } }
    }
}
