import QtQuick
import Quickshell
import Quickshell.Wayland

// Full-screen dark layer with a centred column. Escape or a click outside closes it.
PanelWindow {
    id: root
    property bool open: false
    default property alias content: column.data
    property alias top: column.y
    property alias columnWidth: column.width
    property alias shade: veil.color
    property bool stormy: false // opens in a gust of sand
    signal opened

    // True only for real movement: a mouse that is just resting must not steal the selection.
    property var mouse: null
    function moved(item, event) {
        const at = item.mapToItem(veil, event.x, event.y);
        const real = mouse !== null && (at.x !== mouse.x || at.y !== mouse.y);
        mouse = at;
        return real;
    }

    visible: veil.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Opens opaque: niri throttles a surface whose first frame is transparent, so a fade-in stalls.
    onOpenChanged: {
        fade.stop();
        if (open) {
            veil.opacity = 1;
            mouse = null;
            opened();
            if (Theme.animate) rise.restart();
            if (stormy) storm.blow();
        } else if (Theme.animate) {
            fade.start();
        } else {
            veil.opacity = 0;
        }
    }
    NumberAnimation { id: fade; target: veil; property: "opacity"; to: 0; duration: 250; easing.type: Easing.OutQuad }
    NumberAnimation { id: rise; target: lift; property: "y"; from: 40; to: 0; duration: 450; easing.type: Easing.OutExpo }

    Rectangle {
        id: veil
        anchors.fill: parent
        color: Qt.alpha(Theme.ground, 0.91)
        opacity: 0
        Keys.onEscapePressed: root.open = false

        MouseArea { anchors.fill: parent; onClicked: root.open = false }
        Storm { id: storm; duration: 700; opacity: 0.7 }

        Column {
            id: column
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24
            transform: Translate { id: lift }
        }
    }
}
