pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// The lock screen, a separate program from the bar. Start it with lock/lock.sh, never directly:
// the script falls back to hyprlock unless this ends with exit code 10, "unlocked with the password".
ShellRoot {
    id: root
    readonly property bool box: Quickshell.env("SCENE") === "box"
    property string password: ""
    property bool wrong: false
    property bool right: false
    property string note: "" // what the system says, such as "account locked for 10 minutes"
    readonly property bool checking: pam.active
    signal beat
    signal failed

    function typed(text: string) {
        if (text.length > password.length) beat();
        password = text;
        wrong = false;
    }
    function submit() {
        if (password === "" || checking || right) return;
        note = "";
        wrong = false;
        if (!pam.start()) fail();
    }
    function fail() {
        password = "";
        wrong = true;
        failed();
    }
    function leave() {
        lock.locked = false;
        gone.start();
    }

    // Editing files must not restart a locked screen.
    Component.onCompleted: Quickshell.watchFiles = false

    PamContext {
        id: pam
        config: "login"
        onPamMessage: {
            if (responseRequired) respond(root.password);
            else root.note = (root.note + " " + message).trim();
        }
        onCompleted: result => {
            if (result !== PamResult.Success) return root.fail();
            root.password = "";
            root.right = true;
            if (Theme.animate) leaving.start();
            else root.leave();
        }
    }

    // Timers, not animations, decide when to go: animations stand still while the monitor is off.
    Timer { id: leaving; interval: 700; onTriggered: root.leave() }
    Timer { id: gone; interval: 500; onTriggered: Qt.exit(10) }
    Timer { interval: 2500; running: !lock.secure && !root.right; onTriggered: Qt.exit(1) }

    Process { id: ready; command: ["touch", Quickshell.env("LOCKED")] }

    WlSessionLock {
        id: lock
        locked: true
        onSecureChanged: {
            if (!secure) return;
            ready.running = true;
            Sounds.play("wind");
        }
        onLockedChanged: if (!locked && !root.right) Qt.exit(1)

        WlSessionLockSurface {
            color: Theme.ground

            Loader {
                id: stage
                anchors.fill: parent
                source: root.box ? "LockBox.qml" : "LockWorm.qml"
            }
            Connections {
                target: root
                function onBeat() { if (Theme.animate) stage.item?.beat(); }
                function onFailed() { if (Theme.animate) stage.item?.fail(); }
                function onRightChanged() { if (Theme.animate) stage.item?.leave(); }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.BlankCursor }
            // Only drawn on top: the password can be typed from the first moment.
            Storm { z: 1; duration: 1600; Component.onCompleted: blow() }

            TextInput {
                focus: true
                opacity: 0
                echoMode: TextInput.Password
                readOnly: root.checking || root.right
                text: root.password
                onTextEdited: root.typed(text)
                onAccepted: root.submit()
                Keys.onEscapePressed: root.typed("")
                Component.onCompleted: forceActiveFocus()
            }

            Item {
                anchors.fill: parent
                opacity: root.right ? 0 : 1
                Behavior on opacity { enabled: Theme.animate; NumberAnimation { duration: 150 } }

                SystemClock { id: clock; precision: SystemClock.Minutes }
                Column {
                    x: root.box ? (parent.width - width) / 2 : parent.width * 0.08
                    y: parent.height * (root.box ? 0.09 : 0.14)
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: root.box ? parent.horizontalCenter : undefined
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: Theme.sand
                        font { family: Theme.font; pixelSize: root.box ? 64 : 88; weight: Font.Light }
                    }
                    Text {
                        anchors.horizontalCenter: root.box ? parent.horizontalCenter : undefined
                        text: Qt.formatDateTime(clock.date, "dddd d MMMM").toUpperCase()
                        color: Theme.dust
                        font { family: Theme.font; pixelSize: 14; weight: Font.Medium; letterSpacing: 3 }
                    }
                }

                Column {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.07 }
                    spacing: 14
                    // One mark per typed character.
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: 14
                        spacing: 7
                        Repeater {
                            model: Math.min(root.password.length, 60)
                            Rectangle { width: 2; height: 14; color: root.checking ? Theme.ibad : Theme.sand }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.wrong ? (root.box ? "THE NEEDLE WAITS" : "THE DESERT DOES NOT KNOW YOU")
                            : root.right ? ""
                            : root.checking ? "LISTENING"
                            : root.password !== "" ? (root.box ? root.litany[(root.password.length - 1) % root.litany.length] : "")
                            : root.box ? "PUT YOUR HAND IN THE BOX" : "SPEAK THE WORD"
                        color: root.wrong ? Theme.danger : Theme.sand
                        style: Text.Outline
                        styleColor: Qt.alpha(Theme.ground, 0.4)
                        font { family: Theme.font; pixelSize: 15; weight: Font.Medium; letterSpacing: 4 }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.note !== "" ? root.note : root.wrong ? "Wrong password, try again" : " "
                        textFormat: Text.PlainText
                        color: Theme.sand
                        style: Text.Outline
                        styleColor: Qt.alpha(Theme.ground, 0.4)
                        font { family: Theme.font; pixelSize: 13 }
                    }
                }
            }
        }
    }

    // One line per key in the box scene.
    readonly property list<string> litany: ["FEAR IS THE MIND-KILLER", "LET IT COME", "LET IT PASS THROUGH", "DO NOT PULL AWAY", "WATCH WHERE IT WENT", "NOTHING IS THERE", "ONLY YOU REMAIN"]

    // Waits in the dark behind the lock, then opens onto the desktop: a throat, or two halves of a box.
    Variants {
        model: root.right && Theme.animate ? Quickshell.screens : []
        PanelWindow {
            id: dark
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "my-dune-unlock"
            property real gap: 0
            NumberAnimation on gap {
                running: gone.running
                from: 0; to: 1; duration: 350; easing.type: Easing.InQuad
            }
            Rectangle {
                visible: !root.box
                anchors.centerIn: parent
                width: dark.gap * Math.hypot(dark.width, dark.height) + 2 * border.width
                height: width
                radius: width / 2
                color: "transparent"
                border { color: "black"; width: dark.width }
            }
            Rectangle { visible: root.box; color: "black"; width: dark.width / 2 + 1; height: dark.height; x: -dark.gap * width }
            Rectangle { visible: root.box; color: "black"; width: dark.width / 2 + 1; height: dark.height; x: dark.width / 2 + dark.gap * width }
        }
    }
}
