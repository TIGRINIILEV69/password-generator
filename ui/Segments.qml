import QtQuick
import QtQuick.Controls

Rectangle {
    id: bar
    required property var items
    required property int current
    property var symbols: []
    signal chosen(int index)
    implicitHeight: 44
    radius: 12
    color: app.track
    Row {
        anchors.fill: parent
        anchors.margins: 4
        spacing: 3
        Repeater {
            model: bar.items
            ActionButton {
                required property int index
                required property string modelData
                objectName: bar.objectName + index
                width: (bar.width - 8 - (bar.items.length - 1) * 3) / bar.items.length
                height: bar.height - 8
                text: modelData
                typeSize: app.width < 460 ? 13 : 14
                glyph: bar.symbols[index] || ""
                iconSize: 16
                rounding: 9
                readonly property bool selected: bar.current === index
                Accessible.role: Accessible.RadioButton
                Accessible.checked: selected
                fill: selected ? app.surface : "transparent"
                outline: selected ? app.line : "transparent"
                hoverFill: selected ? fill : app.hover
                ink: selected ? app.ink : app.muted
                onClicked: bar.chosen(index)
            }
        }
    }
}
