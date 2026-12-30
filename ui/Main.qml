import QtQuick
import QtQuick.Controls
import QtCore
import Vanguard

ApplicationWindow {
    id: app
    width: 496
    height: 610
    minimumWidth: 414
    minimumHeight: 601
    visible: true
    title: "Vanguard"
    color: dark ? "#1b1918" : "#faf7f1"
    font.family: sans
    font.pixelSize: 14
    readonly property string sans: Qt.platform.os === "windows" ? "Segoe UI" : "Adwaita Sans"
    readonly property string mono: Qt.platform.os === "windows" ? "Consolas" :
        Qt.fontFamilies().includes("Hack") ? "Hack" : "monospace"
    readonly property bool dark: prefs.theme === 1 || (prefs.theme === 2 && Qt.styleHints.colorScheme === Qt.Dark)
    readonly property color ink: dark ? "#f5eee2" : "#25221f"
    readonly property color muted: dark ? "#bcb5ac" : "#6e675e"
    readonly property color surface: dark ? "#484440" : "#fffdfa"
    readonly property color field: dark ? "#252320" : "#fffdf9"
    readonly property color line: dark ? "#47423d" : "#e2dcd2"
    readonly property color track: dark ? "#2d2a27" : "#ede8df"
    readonly property color hover: dark ? "#39332e" : "#f1e7db"
    readonly property color accent: "#ff622e"
    property bool settingsOpen: false
    property bool masking: false
    property bool pinned: false
    property bool initialized: false
    property var result: ({ values: [], bits: 0, combinations: 0, error: "" })
    readonly property var passwords: Array.from(result.values)
    readonly property bool editing: !!activeFocusItem && activeFocusItem.selectedText !== undefined

    Settings {
        id: prefs
        category: "Preferences"
        property int length: 20
        property int quantity: 1
        property int groups: 15
        onLengthChanged: if (app.initialized) app.refresh()
        onGroupsChanged: if (app.initialized) app.refresh()
        onQuantityChanged: if (app.initialized) app.resizeBatch()
        property int theme: 0
        property int clearIndex: 2
        property bool startHidden: false
        property bool closeToTray: false
        property bool colorCode: true
        property string regenerateKey: "Ctrl+R"
        property string maskKey: "Ctrl+H"
    }
    readonly property int clearSeconds: [0, 15, 30, 60, 120][prefs.clearIndex]

    function refresh() {
        output.reset()
        result = Desktop.create(prefs.length, prefs.groups, prefs.quantity)
    }

    // Keep existing passwords when the user asks for a few more.
    function resizeBatch() {
        const extra = prefs.quantity - passwords.length
        output.reset()
        if (extra <= 0) {
            result = Object.assign({}, result, { values: passwords.slice(0, prefs.quantity) })
        } else {
            const added = Desktop.create(prefs.length, prefs.groups, extra)
            result = added.error ? added : Object.assign({}, added, { values: passwords.concat(Array.from(added.values)) })
        }
    }

    function showSettings(open) {
        preferences.recording = ""
        headerFocus.forceActiveFocus()
        settingsOpen = open
        scroll.contentY = 0
    }

    Component.onCompleted: {
        masking = prefs.startHidden
        initialized = true
        refresh()
        Desktop.enableTray(prefs.closeToTray)
    }
    onClosing: (event) => {
        if (Desktop.trayAvailable && prefs.closeToTray) {
            event.accepted = false
            showSettings(false)
            masking = true
            hide()
        }
    }
    flags: Qt.Window | (pinned ? Qt.WindowStaysOnTopHint : 0)
    Shortcut { sequence: prefs.regenerateKey; enabled: !app.settingsOpen; onActivated: app.refresh() }
    Shortcut { sequence: "Ctrl+C"; enabled: !app.editing && !app.settingsOpen; onActivated: output.copy() }
    Shortcut { sequence: prefs.maskKey; enabled: !app.settingsOpen; onActivated: app.masking = !app.masking }
    Shortcut { sequence: "Ctrl+,"; enabled: !preferences.recording; onActivated: app.showSettings(!app.settingsOpen) }
    Shortcut { sequence: "Escape"; enabled: !preferences.recording; onActivated: app.showSettings(false) }
    Shortcut { sequence: "Ctrl+Q"; enabled: !preferences.recording; onActivated: Qt.quit() }

    Item {
        id: headerFocus
        z: 1
        width: scroll.width - 2 * scroll.margin
        x: scroll.margin
        y: 17
        height: 40
        Row {
            spacing: 9
            visible: !app.settingsOpen
            anchors.verticalCenter: parent.verticalCenter
            Item {
                width: 34
                height: 28
                anchors.verticalCenter: parent.verticalCenter
                Canvas {
                    anchors.fill: parent
                    property color logoColor: app.ink
                    onLogoColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        ctx.fillStyle = logoColor
                        ctx.beginPath()
                        ctx.moveTo(0, 1); ctx.lineTo(10, 1)
                        ctx.lineTo(21.7, 27); ctx.lineTo(12.3, 27)
                        ctx.fill()
                        ctx.fillStyle = app.accent
                        ctx.beginPath()
                        ctx.moveTo(12.3, 27); ctx.lineTo(24, 1)
                        ctx.lineTo(34, 1); ctx.lineTo(21.7, 27)
                        ctx.fill()
                    }
                }
            }
            Label {
                text: "Vanguard"
                color: app.ink
                font.pixelSize: 25
                font.weight: Font.Bold
                font.letterSpacing: -0.75
            }
        }
        Row {
            visible: app.settingsOpen
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7
            ActionButton {
                objectName: "back"
                glyph: "back"
                hint: "Back (Esc)"
                onClicked: app.showSettings(false)
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Settings"
                color: app.ink
                font.pixelSize: 22
                font.weight: Font.Bold
                font.letterSpacing: -0.5
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            ActionButton {
                visible: !app.settingsOpen && Desktop.canPin
                glyph: "pin"
                hint: app.pinned ? "Unpin window" : "Keep on top"
                ink: app.pinned ? app.accent : app.muted
                onClicked: app.pinned = !app.pinned
            }
            ActionButton {
                objectName: "settings"
                visible: !app.settingsOpen
                glyph: "settings"
                hint: "Settings (Ctrl+,)"
                iconSize: 21
                onClicked: app.showSettings(true)
            }
        }
    }

    Flickable {
        id: scroll
        readonly property real margin: Math.max(18, (width - 584) / 2, width < 460 ? 18 : 24)
        readonly property int bottomPadding: 16
        anchors.fill: parent
        anchors.topMargin: 74
        clip: true
        contentHeight: pages.height + bottomPadding
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        Column {
            id: pages
            x: scroll.margin
            width: parent.width - 2 * scroll.margin
            spacing: 16
            Output {
                id: output
                visible: !app.settingsOpen
                width: parent.width
                height: Math.max(implicitHeight, scroll.height - options.implicitHeight
                                 - pages.spacing - scroll.bottomPadding)
            }
            Controls {
                id: options
                objectName: "options"
                visible: !app.settingsOpen
                width: parent.width
            }
            Preferences {
                id: preferences
                visible: app.settingsOpen
                width: parent.width
            }
        }
    }
}
