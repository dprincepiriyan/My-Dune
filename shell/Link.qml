import QtQuick

// Bar entry: click opens its settings, right click switches it on or off.
Row {
    id: root
    required property string label
    required property string value
    property int maxWidth: 120
    signal clicked
    signal toggled
    anchors.verticalCenter: parent.verticalCenter
    spacing: 6

    Text {
        anchors.baseline: name.baseline
        text: root.label
        color: Theme.dust
        font { family: Theme.font; pixelSize: 9; letterSpacing: 2; weight: Font.Medium }
    }
    Text {
        id: name
        width: Math.min(implicitWidth, root.maxWidth)
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: root.value
        color: press.hovered ? Theme.spice : Theme.sand
        font { family: Theme.font; pixelSize: 11; weight: Font.Medium }
    }
    HoverHandler { id: press }
    TapHandler { onTapped: root.clicked() }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.toggled() }
}
