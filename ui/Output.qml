import QtQuick
import QtQuick.Controls
import Vanguard

Rectangle {
    id: card
    height: Math.max(226, Math.min(436, app.height - 380))
    readonly property bool multiple: app.passwords.length > 1
    color: "#25221f"
    border.color: "#3b3631"
    radius: 16
    readonly property var levels: [
        { bits: 0,   name: "Critical",    color: "#ff8878" },
        { bits: 20,  name: "Poor",        color: "#ffa179" },
        { bits: 36,  name: "Weak",        color: "#ffb76d" },
        { bits: 48,  name: "Fair",        color: "#ffcd76" },
        { bits: 60,  name: "Moderate",    color: "#f7de8d" },
        { bits: 70,  name: "Adequate",    color: "#dce592" },
        { bits: 80,  name: "Good",        color: "#b7e29e" },
        { bits: 96,  name: "Strong",      color: "#8de1ae" },
        { bits: 110, name: "Excellent",   color: "#8ddbb9" },
        { bits: 128, name: "Exceptional", color: "#82ebcf" }
    ]
    readonly property int rating: {
        for (let i = levels.length - 1; i > 0; --i)
            if (app.result.bits >= levels[i].bits)
                return i
        return 0
    }

    function scientific(count) {
        const [mantissa, exponent] = count.toExponential(2).split("e+")
        return mantissa + " × 10" + exponent.replace(/[0-9]/g, digit => "⁰¹²³⁴⁵⁶⁷⁸⁹"[digit])
    }

    property int copiedRow: -1
    property string feedback: ""

    function reset() {
        feedback = ""
        copiedRow = -1
        feedbackTimer.stop()
    }
    function copy(index = -1) {
        const value = index < 0 ? app.passwords.join("\n") : app.passwords[index]
        if (!value)
            return
        const ok = Desktop.copy(value, app.clearSeconds)
        copiedRow = ok ? index : -1
        feedback = !ok ? "Copy failed" : index < 0 ? "Copied" : ""
        feedbackTimer.restart()
    }
    function styled(value) {
        if (app.result.error)
            return app.result.error
        if (app.masking)
            return "•".repeat(value.length)
        let result = ""
        for (const c of value) {
            let code = c === "<" ? "&lt;" : c === ">" ? "&gt;" : c === "&" ? "&amp;" : c
            if (prefs.colorCode && /[0-9]/.test(c))
                code = '<font color="#ffd18c">' + code + '</font>'
            else if (prefs.colorCode && !/[a-zA-Z ]/.test(c))
                code = '<font color="#ff865b">' + code + '</font>'
            result += code
        }
        return result
    }
    Timer { id: feedbackTimer; interval: 1800; onTriggered: card.reset() }
    Item {
        id: summary
        x: 16
        y: 27 - height / 2
        width: actions.x - x - 3
        height: strength.height + (stacked ? combinations.height + 2 : 0)
        readonly property bool stacked: strength.width + 16 + combinations.width > width
        visible: !app.result.error
        Row {
            id: strength
            spacing: 5
            Row {
                spacing: 1
                height: 15
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: card.levels.length
                    Rectangle {
                        required property int index
                        width: 2
                        height: 4 + Math.round(11 * index / (card.levels.length - 1))
                        anchors.bottom: parent.bottom
                        radius: 1
                        color: index <= card.rating ? card.levels[card.rating].color : "#675e57"
                    }
                }
            }
            Label {
                objectName: "strengthLabel"
                text: card.levels[card.rating].name
                color: card.levels[card.rating].color
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Label {
                text: "·  " + app.result.bits + " bits"
                color: "#ccc3bb"
                font.pixelSize: 13
            }
        }
        Label {
            x: strength.width + 6
            visible: !summary.stacked
            text: "·"
            color: "#ccc3bb"
            font.pixelSize: 13
        }
        Label {
            id: combinations
            objectName: "combinations"
            x: summary.stacked ? 0 : strength.width + 16
            y: summary.stacked ? strength.height + 2 : 0
            text: '<font color="#75e8ee">' + card.scientific(app.result.combinations) + '</font> combinations'
            textFormat: Text.StyledText
            color: "#ccc3bb"
            font.pixelSize: 13
        }
        HoverHandler { id: tip }
        ToolTip.visible: tip.hovered
        ToolTip.delay: 350
        ToolTip.text: "Possible passwords with the selected length and character groups"
    }
    Row {
        id: actions
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 9
        spacing: 3
        ActionButton {
            objectName: "visibility"
            glyph: app.masking ? "hidden" : "eye"
            hint: (app.masking ? "Show " : "Hide ") + (card.multiple ? "passwords" : "password") + " (" + prefs.maskKey + ")"
            onClicked: app.masking = !app.masking
            ink: "#f5eee2"
            hoverFill: "#46403b"
        }
        ActionButton {
            objectName: "refresh"
            glyph: "refresh"
            hint: "Regenerate (" + prefs.regenerateKey + ")"
            onClicked: app.refresh()
            ink: "#f5eee2"
            hoverFill: "#46403b"
        }
    }
    Item {
        anchors.fill: parent
        anchors.margins: 16
        anchors.topMargin: 51
        anchors.bottomMargin: 75
        Text {
            objectName: "output"
            visible: !card.multiple
            anchors.centerIn: parent
            width: parent.width - 6
            text: card.multiple ? "" : card.styled(app.passwords[0] || "")
            textFormat: Text.StyledText
            wrapMode: Text.WrapAnywhere
            horizontalAlignment: Text.AlignHCenter
            color: app.result.error ? "#ffae91" : "#fff9ee"
            font.family: app.result.error ? app.sans : app.mono
            font.pixelSize: app.result.error ? 16 : prefs.length > 80 ? 16 :
                prefs.length > 23 ? 19 : Math.min(26, Math.floor(width / 14))
            font.weight: app.result.error ? Font.Medium : Font.Bold
        }
        ListView {
            id: list
            objectName: "passwordList"
            visible: card.multiple
            anchors.fill: parent
            clip: true
            layer.enabled: GraphicsInfo.api === GraphicsInfo.Software
            boundsBehavior: Flickable.StopAtBounds
            model: card.multiple ? app.passwords : []
            ScrollBar.vertical: ScrollBar {
                policy: list.contentHeight > list.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                contentItem: Rectangle { implicitWidth: 4; radius: 2; color: "#928981" }
            }
            delegate: Item {
                required property string modelData
                required property int index
                width: list.width - 10
                height: Math.max(34, passwordText.implicitHeight + 12)
                Label {
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(index + 1).padStart(2, "0")
                    color: "#b0a599"
                    font.family: app.mono
                    font.pixelSize: 12
                }
                Text {
                    id: passwordText
                    objectName: "password" + index
                    x: 33
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 74
                    text: card.styled(modelData)
                    textFormat: Text.StyledText
                    wrapMode: Text.WrapAnywhere
                    color: "#fff9ee"
                    font.family: app.mono
                    font.pixelSize: prefs.length > 32 ? 15 : 17
                }
                ActionButton {
                    objectName: "copyRow" + index
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: 32
                    iconSize: 17
                    glyph: card.copiedRow === index ? "check" : "copy"
                    ink: card.copiedRow === index ? "#8de1ae" : "#e0d9ce"
                    hoverFill: "#46403b"
                    hint: "Copy password " + (index + 1)
                    onClicked: card.copy(index)
                }
            }
        }
    }
    ActionButton {
        objectName: "copy"
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 32
        height: 47
        rounding: 10
        typeSize: 16
        glyph: card.feedback === "Copied" ? "check" : "copy"
        text: card.feedback || (card.multiple ? "Copy all " + app.passwords.length + " passwords" : "Copy password")
        hint: "Ctrl+C"
        ink: "#231b17"
        fill: card.feedback === "Copied" ? "#8de1ae" : app.accent
        hoverFill: Qt.lighter(fill, 1.09)
        enabled: app.passwords.length > 0
        onClicked: card.copy()
    }
}
