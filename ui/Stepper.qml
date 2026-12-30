import QtQuick
import QtQuick.Controls

Rectangle {
    id: stepper
    required property int from
    required property int to
    required property int value
    required property string label
    signal edited(int next)
    implicitWidth: 112
    implicitHeight: 35
    radius: 9
    color: app.field
    border.color: input.activeFocus ? app.accent : app.line

    function update(n) {
        const next = Number.isFinite(n) ? Math.min(to, Math.max(from, n)) : value
        input.text = String(next)
        if (value !== next)
            edited(next)
    }
    onValueChanged: input.text = String(value)
    ActionButton {
        objectName: stepper.objectName + "Minus"
        width: 34
        height: parent.height
        enabled: stepper.value > stepper.from
        hint: "Decrease " + stepper.label
        glyph: "minus"
        iconSize: 16
        autoRepeat: true
        onClicked: stepper.update(stepper.value - 1)
    }
    TextInput {
        id: input
        objectName: stepper.objectName + "Input"
        anchors.centerIn: parent
        width: 42
        text: String(stepper.value)
        color: app.ink
        font.family: app.mono
        font.pixelSize: 15
        font.weight: Font.DemiBold
        horizontalAlignment: TextInput.AlignHCenter
        Accessible.name: stepper.label
        selectByMouse: true
        validator: RegularExpressionValidator { regularExpression: /[0-9]{0,3}/ }
        onAccepted: focus = false
        onEditingFinished: stepper.update(parseInt(text, 10))
        Keys.onUpPressed: stepper.update(stepper.value + 1)
        Keys.onDownPressed: stepper.update(stepper.value - 1)
    }
    ActionButton {
        objectName: stepper.objectName + "Plus"
        anchors.right: parent.right
        width: 34
        height: parent.height
        enabled: stepper.value < stepper.to
        hint: "Increase " + stepper.label
        glyph: "plus"
        iconSize: 16
        autoRepeat: true
        onClicked: stepper.update(stepper.value + 1)
    }
}
