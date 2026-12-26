import QtQuick

Row {
    id: root
    required property string label
    required property string value
    property bool high: false
    spacing: 6

    Text {
        anchors.baseline: number.baseline
        text: root.label
        color: Theme.dust
        font { family: Theme.font; pixelSize: 9; letterSpacing: 2; weight: Font.Medium }
    }
    // Fixed width, so the bar does not twitch when 9% becomes 10%.
    Text {
        id: number
        width: 38
        text: root.value
        color: root.high ? Theme.danger : Theme.sand
        font { family: Theme.font; pixelSize: 11; letterSpacing: 1; weight: Font.Medium }
    }
}
