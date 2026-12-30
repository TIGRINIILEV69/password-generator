import QtQuick
import QtQuick.Controls

Column {
    id: controls
    spacing: 15

    component RangeControl: Item {
        id: row
        required property int from
        required property int to
        required property int value
        required property string title
        signal edited(int next)
        width: controls.width
        height: 68
        Label {
            text: row.title
            color: app.ink
            font.pixelSize: 16
            font.weight: Font.DemiBold
            anchors.verticalCenter: stepper.verticalCenter
        }
        Stepper {
            id: stepper
            objectName: row.objectName
            anchors.right: parent.right
            from: row.from
            to: row.to
            label: row.title.toLowerCase()
            value: row.value
            onEdited: next => row.edited(next)
        }
        Slider {
            id: slider
            objectName: row.objectName + "Slider"
            width: parent.width
            anchors.bottom: parent.bottom
            height: 26
            padding: 1
            from: row.from
            to: row.to
            stepSize: 1
            snapMode: Slider.SnapAlways
            value: row.value
            onMoved: row.edited(Math.round(value))
            Accessible.name: row.title
            background: Rectangle {
                y: 10
                height: 6
                radius: 3
                width: parent.width
                color: app.dark ? "#48413a" : "#e4dcd1"
                Rectangle {
                    height: parent.height
                    width: slider.handle.x + slider.handle.width / 2
                    color: app.accent
                    radius: 3
                }
            }
            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: (slider.height - height) / 2
                width: 20
                height: width
                radius: 10
                color: app.accent
                border.width: 2
                border.color: slider.visualFocus ? app.ink : app.color
                scale: slider.pressed || slider.hovered ? 1.12 : 1
            }
        }
    }

    RangeControl {
        objectName: "size"
        title: "Length"
        from: 4
        to: 128
        value: prefs.length
        onEdited: next => prefs.length = next
    }
    RangeControl {
        objectName: "quantity"
        title: "Quantity"
        from: 1
        to: 50
        value: prefs.quantity
        onEdited: next => prefs.quantity = next
    }
    Grid {
        width: parent.width
        columns: 2
        spacing: 9
        Repeater {
            model: ["Uppercase", "Lowercase", "Numbers", "Symbols"]
            Choice {
                required property string modelData
                required property int index
                objectName: "group" + index
                text: modelData
                sample: ["A–Z", "a–z", "0–9", "#$%"][index]
                width: (controls.width - 9) / 2
                boxed: true
                selected: !!(prefs.groups & (1 << index))
                enabled: prefs.groups !== (1 << index)
                onClicked: prefs.groups ^= 1 << index
            }
        }
    }
}
