pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland

PanelWindow {
    id: root
    visible: cards.count > 0
    anchors { top: true; right: true }
    margins { top: 14; right: 14 }
    implicitWidth: 360
    implicitHeight: Math.max(1, column.height)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "my-dune-notifications"

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true
        onNotification: notification => {
            notification.tracked = true;
            Qt.callLater(root.trimQueue);
            if (root.shown(notification)) Sounds.play("thumper");
        }
    }

    // Persistent notifications also keep timers, actions and images alive.
    function trimQueue() {
        const pending = server.trackedNotifications.values;
        const excess = pending.length - 50;
        if (excess <= 0) return;
        const ordinary = pending.filter(n => n.urgency !== NotificationUrgency.Critical);
        const critical = pending.filter(n => n.urgency === NotificationUrgency.Critical);
        for (const n of ordinary.concat(critical).slice(0, excess)) n.expire();
    }

    // While quiet only critical ones and our own show; the rest wait in the history.
    function shown(n) { return !Study.quiet || n.urgency === NotificationUrgency.Critical || n.hints.category === "my-dune"; }

    // lock/lock.sh keeps this file while the screen is locked.
    property bool locked: false
    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/my-dune-locked-" + Quickshell.env("WAYLAND_DISPLAY").split("/").pop()
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.locked = true
        onLoadFailed: root.locked = false
    }

    // Lives outside the cards, so ones waiting behind the first five expire too.
    Instantiator {
        model: server.trackedNotifications
        Timer {
            required property var modelData
            // -1: the app leaves it to us. 0: stay until clicked.
            interval: modelData.expireTimeout > 0 ? modelData.expireTimeout : 6000
            // Waits while locked, so what came in is still there afterwards.
            running: !root.locked && modelData.urgency !== NotificationUrgency.Critical && modelData.expireTimeout !== 0
            onTriggered: modelData.expire()
            readonly property string words: modelData.summary + modelData.body
            onWordsChanged: {
                Study.remember(modelData, modelData.urgency === NotificationUrgency.Critical);
                if (running) restart();
            }
        }
    }

    Column {
        id: column
        width: parent.width
        spacing: 10
        move: Transition { enabled: Theme.animate; NumberAnimation { property: "y"; duration: 350; easing.type: Easing.OutExpo } }

        Repeater {
            id: cards
            model: ScriptModel { values: [...server.trackedNotifications.values].reverse().filter(root.shown).slice(0, 5) }
            Rectangle {
                id: card
                required property var modelData
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                width: column.width
                height: content.height + 28
                color: Qt.alpha(Theme.ground, 0.94)
                border { width: 1; color: critical ? Theme.danger : Theme.edge }
                transform: Translate { id: slide }
                NumberAnimation { target: slide; property: "x"; from: 60; to: 0; duration: 450; easing.type: Easing.OutExpo; running: Theme.animate }

                Rectangle { width: 2; height: parent.height; color: card.critical ? Theme.danger : Theme.spice }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        const open = card.modelData.actions.find(a => a.identifier === "default");
                        if (open) open.invoke(); // closes it too
                        else card.modelData.dismiss();
                    }
                }

                Column {
                    id: content
                    anchors { top: parent.top; topMargin: 14; left: parent.left; leftMargin: 18; right: picture.visible ? picture.left : parent.right; rightMargin: 14 }
                    spacing: 5
                    Text {
                        width: parent.width
                        visible: text
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: card.modelData.appName.toUpperCase()
                        color: Theme.dust
                        font { family: Theme.font; pixelSize: 9; letterSpacing: 3; weight: Font.Medium }
                    }
                    // Plain text: apps must not be able to inject markup or remote images.
                    Text {
                        width: parent.width
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        text: card.modelData.summary
                        color: Theme.sand
                        font { family: Theme.font; pixelSize: 13; weight: Font.Medium }
                    }
                    Text {
                        width: parent.width
                        visible: text
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        text: card.modelData.body
                        color: Qt.alpha(Theme.sand, 0.8)
                        font { family: Theme.font; pixelSize: 12 }
                    }
                    Flow {
                        width: parent.width
                        spacing: 18
                        visible: buttons.count > 0
                        Repeater {
                            id: buttons
                            model: card.modelData.actions.filter(a => a.identifier !== "default")
                            Text {
                                id: button
                                required property var modelData
                                topPadding: 6
                                bottomPadding: 2
                                textFormat: Text.PlainText
                                text: modelData.text.toUpperCase()
                                color: press.containsMouse ? Theme.sand : Theme.ibad
                                font { family: Theme.font; pixelSize: 10; letterSpacing: 2; weight: Font.Medium }
                                MouseArea { id: press; anchors.fill: parent; hoverEnabled: true; onClicked: button.modelData.invoke() }
                            }
                        }
                    }
                }
                Image {
                    id: picture
                    anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: 14 }
                    visible: source.toString() !== ""
                    width: 44; height: 44
                    sourceSize { width: 88; height: 88 }
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    source: card.modelData.image
                }
            }
        }
    }
}
