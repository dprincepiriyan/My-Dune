pragma ComponentBehavior: Bound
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
    readonly property string snapshot: Quickshell.env("MY_DUNE_SNAPSHOT") ?? ""
    readonly property bool frozen: snapshot ? still.status === Image.Ready : !!view.item?.hasContent
    onFrozenChanged: if (frozen && whole) Qt.callLater(root.take, true)
    property bool drawing: false
    property bool dragging: false
    property rect area: Qt.rect(0, 0, 0, 0)
    readonly property bool chosen: area.width > 0 && !dragging
    property var strokes: []
    // One mutable buffer for the live line. Publish it at most once per frame.
    property var activeStroke: null
    function undo() {
        activeStroke = null;
        strokes = strokes.slice(0, -1);
    }
    function flushStroke() {
        if (!activeStroke || !activeStroke.dirty) return;
        const shape = lines.itemAt(strokes.length - 1);
        if (shape) {
            shape.polyline = activeStroke.points;
            activeStroke.dirty = false;
        }
    }
    FrameAnimation {
        running: root.activeStroke !== null
        onTriggered: root.flushStroke()
    }
    property color ink: Theme.danger
    readonly property real dpr: frozen && width > 0 ? (snapshot ? still.sourceSize.width : view.item.sourceSize.width) / width : 1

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
        flushStroke();
        activeStroke = null;
        // `cut` still has to be drawn when nothing was dragged; the scene is there already.
        const from = chosen ? cut : scene;
        if (!chosen) area = Qt.rect(0, 0, width, height);
        const file = Quickshell.env("XDG_RUNTIME_DIR") + "/my-dune-shot.png";
        open = false;
        const ok = from.grabToImage(result => {
            if (!result.saveToFile(file)) return Qt.exit(1);
            write.saving = saving;
            write.command = ["sh", "-c", 'trap \'rm -f "$1"\' EXIT; [ -z "$2" ] || { mkdir -p "$(dirname "$2")" && cp "$1" "$2"; } && timeout -k 1 10 wl-copy -t image/png <"$1"', "sh", file,
                saving ? Quickshell.env("HOME") + "/Pictures/Screenshots/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + ".png" : ""];
            write.running = true;
            if (Theme.animate) fly.start();
        }, Qt.size(Math.round(area.width * dpr), Math.round(area.height * dpr)));
        if (!ok) Qt.exit(1);
    }
    function leave() { if (!write.running && !fly.running) Qt.exit(0); }
    Timer { interval: 15000; running: !root.open; onTriggered: Qt.exit(1) }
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
            else if (event.key === Qt.Key_Z && event.modifiers & Qt.ControlModifier) root.undo();
            else if (event.key === Qt.Key_C) root.take(false);
            else if (event.key === Qt.Key_Space || event.key === Qt.Key_S || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.take(true);
            else if (event.key === Qt.Key_D && root.chosen) root.drawing = !root.drawing;
        }

        // The frozen screen with the drawing on it. Only seen through `cut`.
        Item {
            id: scene
            anchors.fill: parent
            opacity: fly.running ? 0 : 1
            visible: root.frozen
            Loader {
                id: view
                anchors.fill: parent
                active: !root.snapshot
                sourceComponent: ScreencopyView {
                    captureSource: root.screen
                }
            }
            Image {
                id: still
                anchors.fill: parent
                visible: !!root.snapshot
                asynchronous: true
                cache: false
                source: root.snapshot ? "file://" + root.snapshot.split("/").map(encodeURIComponent).join("/") : ""
                onStatusChanged: if (status === Image.Error) Qt.exit(1)
            }
            Repeater {
                id: lines
                model: root.strokes.length
                Shape {
                    id: stroke
                    property alias polyline: segment.path
                    required property int index
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: root.strokes[stroke.index]?.color ?? "transparent"
                        strokeWidth: 4
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline { id: segment; path: root.strokes[stroke.index]?.points ?? [] }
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
                if (root.drawing) {
                    root.activeStroke = { color: root.ink, points: [begin, begin], dirty: false };
                    root.strokes = [...root.strokes, root.activeStroke];
                } else { root.area = Qt.rect(0, 0, 0, 0); root.strokes = []; root.dragging = true; }
            }
            onPositionChanged: event => {
                if (!pressed) return;
                const p = clamped(event);
                if (root.drawing) {
                    const stroke = root.activeStroke;
                    if (!stroke) return;
                    const points = stroke.points;
                    const end = points[points.length - 1];
                    if (end.x === p.x && end.y === p.y) return;
                    const prev = points[points.length - 2];
                    const dx = end.x - prev.x, dy = end.y - prev.y;
                    if ((p.x - end.x) * dy === (p.y - end.y) * dx && dx * (p.x - end.x) + dy * (p.y - end.y) >= 0)
                        points[points.length - 1] = p;
                    else
                        points.push(p);
                    stroke.dirty = true;
                } else {
                    root.area = Qt.rect(Math.min(p.x, begin.x), Math.min(p.y, begin.y), Math.abs(p.x - begin.x), Math.abs(p.y - begin.y));
                }
            }
            onCanceled: { root.flushStroke(); root.activeStroke = null; root.dragging = false; }
            onReleased: {
                root.flushStroke();
                root.activeStroke = null;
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
                Flyout.Press { visible: root.strokes.length > 0; text: "Undo"; onPressed: root.undo() }
                Flyout.Press { visible: root.chosen; text: "Cancel"; onPressed: Qt.exit(0) }
            }
        }
    }
}
}
