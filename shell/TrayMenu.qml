pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

// The menu of a tray app, hanging from the bar. A click outside closes it.
PopupWindow {
    id: root
    property var path: [] // the open menu, last, below the ones that led to it
    onVisibleChanged: if (!visible) path = []
    function show(menu, x) {
        path = [menu];
        anchor.rect.x = x;
        visible = true;
    }
    anchor.rect.y: 40
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    implicitWidth: 240
    implicitHeight: Math.max(1, column.height + 16)
    color: Qt.alpha(Theme.ground, 0.96)
    grabFocus: true

    // Every level stays open: letting go of a menu also destroys its submenus.
    Instantiator {
        id: levels
        model: ScriptModel { values: root.path }
        QsMenuOpener { required property var modelData; menu: modelData }
    }

    component Entry: Item {
        id: entry
        property string text
        property string mark
        signal picked
        width: column.width
        height: 30
        Text {
            anchors { left: parent.left; leftMargin: 18; right: mark.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: entry.text
            color: !entry.enabled ? Theme.edge : hover.containsMouse ? Theme.sand : Theme.dust
            font { family: Theme.font; pixelSize: 12; weight: Font.Medium }
        }
        Text {
            id: mark
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            text: entry.mark
            color: Theme.ibad
            font { family: Theme.font; pixelSize: 12 }
        }
        Rectangle { visible: hover.containsMouse; width: 2; height: 16; anchors.verticalCenter: parent.verticalCenter; color: Theme.ibad }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: entry.picked() }
    }

    Rectangle { anchors.fill: parent; color: "transparent"; border { width: 1; color: Theme.edge } }
    Column {
        id: column
        y: 8
        width: parent.width
        Entry { visible: root.path.length > 1; text: "Back"; mark: "‹"; onPicked: root.path = root.path.slice(0, -1) }
        Repeater {
            model: root.visible && levels.count > 0 ? levels.objectAt(levels.count - 1).children : null
            Item {
                id: row
                required property var modelData
                width: column.width
                height: modelData.isSeparator ? 13 : 30
                Rectangle { visible: row.modelData.isSeparator; anchors.centerIn: parent; width: parent.width - 36; height: 1; color: Theme.edge }
                Entry {
                    visible: !row.modelData.isSeparator
                    enabled: row.modelData.enabled
                    text: row.modelData.text
                    mark: row.modelData.hasChildren ? "›" : row.modelData.checkState === Qt.Checked ? "•" : ""
                    onPicked: {
                        if (row.modelData.hasChildren) {
                            root.path = [...root.path, row.modelData];
                        } else {
                            row.modelData.triggered();
                            root.visible = false;
                        }
                    }
                }
            }
        }
    }
}
