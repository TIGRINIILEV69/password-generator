import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control
    property string sample
    required property bool selected
    property bool boxed: false
    implicitHeight: boxed ? 46 : 36
    hoverEnabled: true
    Accessible.role: Accessible.CheckBox
    Accessible.checked: selected
    Accessible.name: text
    background: Rectangle {
        radius: 9
        color: control.hovered ? app.hover : control.boxed ? app.field : "transparent"
        border.width: control.visualFocus ? 2 : 1
        border.color: control.visualFocus ? app.accent : control.boxed ? app.line : "transparent"
    }
    contentItem: Item {
        Rectangle {
            id: tick
            x: control.boxed ? 12 : 2
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 5
            color: control.selected ? app.accent : app.surface
            border.color: control.selected ? app.accent : app.muted
            Glyph {
                visible: control.selected
                name: "check"
                width: 14
                weight: 3
                ink: "#221a16"
                anchors.centerIn: parent
            }
        }
        Text {
            anchors.left: tick.right
            anchors.leftMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            color: app.ink
            font.family: app.sans
            font.pixelSize: 14
            font.weight: Font.Medium
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: control.sample
            color: app.muted
            font.family: app.mono
            font.pixelSize: 12
        }
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
