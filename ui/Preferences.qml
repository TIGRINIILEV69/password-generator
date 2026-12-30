import QtQuick
import QtQuick.Controls
import Vanguard

Column {
    id: settingsPage
    property string recording: ""
    property string problem: ""
    spacing: 10
    function record(event) {
        event.accepted = true
        if (event.key === Qt.Key_Escape) {
            recording = ""
            return
        }
        if ([Qt.Key_Control, Qt.Key_Shift].includes(event.key))
            return
        const shifted = !!(event.modifiers & Qt.ShiftModifier)
        const letter = String.fromCharCode(event.key)
        if (!(event.modifiers & Qt.ControlModifier) ||
                (event.modifiers & (Qt.AltModifier | Qt.MetaModifier)) ||
                event.key < Qt.Key_A || event.key > Qt.Key_Z || "ACVXYZQ".includes(letter)) {
            problem = "Use Ctrl and a letter. Editing and quit keys are reserved."
            return
        }
        const sequence = (shifted ? "Ctrl+Shift+" : "Ctrl+") + letter
        if (sequence !== prefs[recording] &&
                [prefs.regenerateKey, prefs.maskKey].includes(sequence)) {
            problem = "That shortcut is already in use."
            return
        }
        prefs[recording] = sequence
        recording = ""
    }
    component Heading: Label {
        topPadding: 5
        font.pixelSize: 15
        font.weight: Font.DemiBold
        color: app.ink
    }
    Heading { text: "Appearance" }
    Segments {
        width: parent.width
        objectName: "theme"
        items: ["Light", "Dark", "System"]
        current: prefs.theme
        onChosen: index => prefs.theme = index
    }
    Heading { text: "Clear copied items after" }
    Segments {
        width: parent.width
        objectName: "clear"
        items: ["Never", "15 s", "30 s", "1 min", "2 min"]
        current: prefs.clearIndex
        onChosen: index => prefs.clearIndex = index
    }
    Label {
        width: parent.width
        text: "Applies to new copies. Clipboard managers may keep their own history."
        wrapMode: Text.Wrap
        color: app.muted
        font.pixelSize: 13
    }
    Column {
        width: parent.width
        Choice {
            width: parent.width
            text: "Color numbers and symbols"
            selected: prefs.colorCode
            onClicked: prefs.colorCode = !prefs.colorCode
        }
        Choice {
            width: parent.width
            text: "Hide generated text on startup"
            selected: prefs.startHidden
            onClicked: prefs.startHidden = !prefs.startHidden
        }
        Choice {
            visible: Desktop.trayAvailable
            width: parent.width
            text: "Keep running in the tray when closed"
            selected: prefs.closeToTray
            onClicked: {
                prefs.closeToTray = !prefs.closeToTray
                Desktop.enableTray(prefs.closeToTray)
            }
        }
    }
    Rectangle { width: parent.width; height: 1; color: app.line }
    Heading { text: "Keyboard shortcuts" }
    Label {
        width: parent.width
        text: !settingsPage.recording ? "Select a shortcut to change it." :
              settingsPage.problem || "Press Ctrl and a letter, optionally with Shift. Esc cancels."
        color: settingsPage.recording && settingsPage.problem ? app.ink : app.muted
        font.pixelSize: 13
        wrapMode: Text.Wrap
    }
    Repeater {
        model: [["Regenerate", "regenerateKey"], ["Show or hide", "maskKey"]]
        Item {
            required property var modelData
            width: parent.width
            height: 31
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: parent.modelData[0]
                color: app.ink
            }
            ActionButton {
                readonly property string bindingKey: parent.modelData[1]
                readonly property bool listening: settingsPage.recording === bindingKey
                objectName: bindingKey
                anchors.right: parent.right
                width: 128
                height: 31
                fill: app.field
                outline: listening ? app.accent : app.line
                text: listening ? "Press keys…" : prefs[bindingKey]
                onClicked: {
                    forceActiveFocus()
                    settingsPage.problem = ""
                    settingsPage.recording = listening ? "" : bindingKey
                }
                onActiveFocusChanged: if (!activeFocus && listening) settingsPage.recording = ""
                Keys.onPressed: event => {
                    if (listening)
                        settingsPage.record(event)
                }
            }
        }
    }
    ActionButton {
        text: "Reset shortcuts"
        typeSize: 13
        height: 35
        ink: app.muted
        onClicked: {
            prefs.regenerateKey = "Ctrl+R"
            prefs.maskKey = "Ctrl+H"
        }
    }
    Label {
        width: parent.width
        text: "Copy  Ctrl+C     Settings  Ctrl+,     Back  Esc     Quit  Ctrl+Q"
        wrapMode: Text.WordWrap
        font.pixelSize: 13
        color: app.muted
    }
    Rectangle { width: parent.width; height: 1; color: app.line }
    Label {
        width: parent.width
        text: "Vanguard " + Qt.application.version + "   ·   Generated locally. No password history."
        wrapMode: Text.WordWrap
        color: app.muted
        font.pixelSize: 12
    }
}
