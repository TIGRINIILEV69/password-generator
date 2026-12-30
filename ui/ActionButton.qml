import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control
    property string glyph: ""
    property string hint: ""
    property real iconSize: 19
    property int typeSize: 14
    property color ink: app.ink
    property color fill: "transparent"
    property color hoverFill: app.hover
    property color outline: "transparent"
    property int rounding: 9
    implicitWidth: text ? contents.width + 24 : 36
    implicitHeight: text ? 42 : 36
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45
    Accessible.name: text || hint
    ToolTip.visible: hovered && hint && !pressed
    ToolTip.text: hint
    ToolTip.delay: 500
    background: Rectangle {
        color: control.down ? Qt.darker(control.hoverFill, 1.1) : control.hovered ? control.hoverFill : control.fill
        radius: control.rounding
        border.color: control.visualFocus ? app.accent : control.outline
        border.width: control.visualFocus ? 2 : 1
        Behavior on color { ColorAnimation { duration: 85 } }
    }
    contentItem: Item {
        Row {
            id: contents
            anchors.centerIn: parent
            spacing: 8
            Glyph {
                visible: !!control.glyph
                anchors.verticalCenter: parent.verticalCenter
                name: control.glyph
                ink: control.ink
                width: control.iconSize
            }
            Text {
                visible: !!control.text
                text: control.text
                textFormat: Text.PlainText
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: control.typeSize
                font.family: app.sans
                font.weight: Font.DemiBold
                color: control.ink
            }
        }
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
