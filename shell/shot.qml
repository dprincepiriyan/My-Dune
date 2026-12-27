import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Screenshots: freeze the screen, drag an area, then copy, save or draw on it. Started by session/shot.
// A program of its own: letting go of a ScreencopyView crashes Quickshell 0.3.2, and that must not take the bar along.
ShellRoot {
PanelWindow {
    id: root
    property bool open: true // choosing or drawing
    readonly property bool whole: Quickshell.env("AREA") === "screen" // take everything at once
    readonly property alias frozen: view.hasContent
    property bool drawing: false
    property bool dragging: false
    property rect area: Qt.rect(0, 0, 0, 0)
    readonly property bool chosen: area.width > 0 && !dragging
    property var strokes: [] // { color, points }
    property color ink: Theme.danger
    readonly property real dpr: view.sourceSize.width > 0 && width > 0 ? view.sourceSize.width / width : 1

    screen: Quickshell.screens.find(s => s.name === Quickshell.env("OUTPUT")) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { width: root.open ? root.width : 0; height: root.open ? root.height : 0 } // the animation lets clicks through
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "my-dune-shot"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Always copies; also writes a file when saving.
    function take(saving) {
        if (!frozen || !open || write.running) return;
        // `cut` still has to be drawn when nothing was dragged; the scene is there already.
        const from = chosen ? cut : scene;
        if (!chosen) area = Qt.rect(0, 0, width, height);
        const file = Quickshell.env("XDG_RUNTIME_DIR") + "/my-dune-shot.png";
        open = false;
        const ok = from.grabToImage(result => {
            if (!result.saveToFile(file)) return Qt.exit(1);
            write.saving = saving;
            write.command = ["sh", "-c", 'trap \'rm -f "$1"\' EXIT; [ -z "$2" ] || { mkdir -p "$(dirname "$2")" && cp "$1" "$2"; } && wl-copy -t image/png <"$1"', "sh", file,
                saving ? Quickshell.env("HOME") + "/Pictures/Screenshots/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + ".png" : ""];
            write.running = true;
            if (Theme.animate) fly.start();
        }, Qt.size(Math.round(area.width * dpr), Math.round(area.height * dpr)));
        if (!ok) Qt.exit(1);
    }
    function leave() { if (!write.running && !fly.running) Qt.exit(0); }
    Process {
        id: write
        property bool saving
        onExited: code => {
            Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("."), "ipc", "call", "osd", "message", "Screenshot", code !== 0 ? "Failed" : saving ? "Saved" : "Copied"]);
            root.leave();
        }
    }
    // No picture of the screen: session/shot turns to niri's own tool.
    Timer { interval: 2000; running: !root.frozen; onTriggered: Qt.exit(1) }
    // Editing files must not restart it halfway.
    Component.onCompleted: { Quickshell.watchFiles = false; keys.forceActiveFocus(); }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.isAutoRepeat) return;
            if (event.key === Qt.Key_Escape) Qt.exit(0);
            else if (event.key === Qt.Key_Z && event.modifiers & Qt.ControlModifier) root.strokes = root.strokes.slice(0, -1);
            else if (event.key === Qt.Key_C) root.take(false);
            else if (event.key === Qt.Key_S || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.take(true);
            else if (event.key === Qt.Key_D && root.chosen) root.drawing = !root.drawing;
        }

        // The frozen screen with the drawing on it. Only seen through `cut`.
        Item {
            id: scene
            anchors.fill: parent
            opacity: fly.running ? 0 : 1
            visible: root.frozen
            ScreencopyView {
                id: view
                anchors.fill: parent
                captureSource: root.screen
                onHasContentChanged: if (hasContent && root.whole) root.take(true)
            }
            Repeater {
                model: root.strokes.length
                Shape {
                    id: stroke
                    required property int index
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: root.strokes[stroke.index]?.color ?? "transparent"
                        strokeWidth: 4
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline { path: root.strokes[stroke.index]?.points ?? [] }
                    }
                }
            }
        }
        Rectangle { anchors.fill: parent; visible: scene.visible && root.open && !root.whole; color: Qt.alpha(Theme.ground, 0.6) }

        ShaderEffectSource {
            id: cut
            x: root.area.x; y: root.area.y
            width: root.area.width; height: root.area.height
            visible: scene.visible && root.open && width > 0
            sourceItem: scene
            live: !fly.running // the animation keeps the last picture
            sourceRect: root.area
            textureSize: Qt.size(Math.max(1, Math.round(width * root.dpr)), Math.max(1, Math.round(height * root.dpr)))
        }
        ShaderEffect {
            id: sand
            anchors.fill: parent
            visible: fly.running
            property real progress: 0
            property real night: Theme.nightness
            property size res: Qt.size(width, height)
            property vector4d area: Qt.vector4d(root.area.x, root.area.y, root.area.width, root.area.height)
            property var picture: cut
            fragmentShader: "shot.frag.qsb"
            NumberAnimation { id: fly; target: sand; property: "progress"; from: 0; to: 1; duration: 1100; onFinished: root.leave() }
        }

        Rectangle {
            visible: cut.visible && !root.whole
            x: cut.x - 1; y: cut.y - 1; width: cut.width + 2; height: cut.height + 2
            color: "transparent"
            border { width: 1; color: Theme.ibad }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.open && !root.whole
            cursorShape: Qt.CrossCursor
            property point begin
            function clamped(event) { return Qt.point(Math.max(0, Math.min(width, Math.round(event.x))), Math.max(0, Math.min(height, Math.round(event.y)))); }
            onPressed: event => {
                begin = clamped(event);
                if (root.drawing) root.strokes = [...root.strokes, { color: root.ink, points: [begin, begin] }];
                else { root.area = Qt.rect(0, 0, 0, 0); root.strokes = []; root.dragging = true; }
            }
            onPositionChanged: event => {
                const p = clamped(event);
                if (root.drawing) {
                    const last = root.strokes[root.strokes.length - 1];
                    if (last) root.strokes = [...root.strokes.slice(0, -1), { color: last.color, points: [...last.points, p] }];
                } else {
                    root.area = Qt.rect(Math.min(p.x, begin.x), Math.min(p.y, begin.y), Math.abs(p.x - begin.x), Math.abs(p.y - begin.y));
                }
            }
            onReleased: {
                root.dragging = false;
                if (!root.drawing && (root.area.width < 5 || root.area.height < 5)) root.area = Qt.rect(0, 0, 0, 0);
            }
        }

        Rectangle {
            visible: scene.visible && root.open && !root.whole && !root.dragging
            readonly property real below: root.area.y + root.area.height + 12
            x: root.chosen ? Math.max(8, Math.min(parent.width - width - 8, root.area.x + (root.area.width - width) / 2)) : (parent.width - width) / 2
            y: !root.chosen ? parent.height * 0.82 : below + height < parent.height ? below : Math.max(8, root.area.y + root.area.height - height - 12)
            width: tools.width + 40
            height: 42
            color: Qt.alpha(Theme.ground, 0.96)
            border { width: 1; color: Theme.edge }
            MouseArea { anchors.fill: parent }
            Row {
                id: tools
                anchors.centerIn: parent
                spacing: 24
                Flyout.Label { visible: !root.chosen; text: "Drag over what you want to keep, or press Enter for everything" }
                Flyout.Press { visible: root.chosen; text: "Copy"; onPressed: root.take(false) }
                Flyout.Press { visible: root.chosen; text: "Save"; onPressed: root.take(true) }
                Flyout.Press {
                    visible: root.chosen
                    text: "Draw"
                    onPressed: root.drawing = !root.drawing
                    Rectangle { visible: root.drawing; anchors { top: parent.bottom; topMargin: 4 } width: parent.width; height: 2; color: Theme.ibad }
                }
                Repeater {
                    model: root.drawing ? [Theme.danger, Theme.ibad, "#f0c890", "#14100c"] : []
                    Rectangle {
                        required property color modelData
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14; height: 14; radius: 7
                        color: modelData
                        border { width: Qt.colorEqual(root.ink, modelData) ? 2 : 1; color: Qt.colorEqual(root.ink, modelData) ? Theme.sand : Theme.edge }
                        MouseArea { anchors { fill: parent; margins: -5 } onClicked: root.ink = parent.modelData }
                    }
                }
                Flyout.Press { visible: root.strokes.length > 0; text: "Undo"; onPressed: root.strokes = root.strokes.slice(0, -1) }
                Flyout.Press { visible: root.chosen; text: "Cancel"; onPressed: Qt.exit(0) }
            }
        }
    }
}
}
