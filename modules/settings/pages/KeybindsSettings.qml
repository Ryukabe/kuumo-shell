import QtQuick
import ".."
import "../../../styles"
import "../../hyprland"

SettingsPage {
    id: page

    component Field: Rectangle {
        property alias text: input.text
        property string hint
        signal accepted()

        height: 34
        radius: Theme.radiusSmall
        color: Theme.elevatedBg
        border.width: SettingsLayout.borderW
        border.color: input.activeFocus ? Theme.accent : Theme.border

        TextInput {
            id: input
            anchors.fill: parent
            anchors.margins: 9
            clip: true
            color: Theme.fg
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeSm
            onAccepted: parent.accepted()
        }
        Text {
            anchors.fill: input
            visible: input.text === ""
            text: parent.hint
            color: Theme.fgMuted
            font: input.font
            elide: Text.ElideRight
        }
    }

    component Button: Rectangle {
        property alias text: label.text
        property bool primary: false
        signal clicked()

        width: label.implicitWidth + 28
        height: 30
        radius: height / 2
        color: primary ? Theme.accent : area.containsMouse ? Theme.subBg : Theme.elevatedBg
        border.width: primary ? 0 : SettingsLayout.borderW
        border.color: Theme.border
        opacity: primary && area.containsMouse ? 0.85 : 1

        Text {
            id: label
            anchors.centerIn: parent
            color: parent.primary ? Theme.bg : Theme.fg
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeXs
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component Label: Text {
        color: Theme.fgMuted
        font.family: Theme.fontText
        font.pixelSize: Theme.fontSizeXs
        elide: Text.ElideRight
    }

    component Chips: Flow {
        property var model: []
        property string current
        signal picked(string label)
        spacing: 6
        Repeater {
            model: parent.model
            Button {
                required property var modelData
                text: modelData
                primary: parent.current === modelData
                onClicked: parent.picked(modelData)
            }
        }
    }

    property string category: "Kuumo"

    SettingsCard {
        title: "Main key"

        SettingsRow {
            settingId: "keybinds-mainmod"
            title: "Main modifier"
            description: "The key most of your shortcuts start with."
            keywords: "super mod key"
            stacked: true

            Chips {
                width: parent.width
                model: ["SUPER", "CTRL", "ALT"]
                current: HyprKeybindService.mainMod
                onPicked: label => HyprKeybindService.setMainMod(label)
            }
        }
    }

    SettingsCard {
        title: "New shortcut"

        SettingsRow {
            settingId: "keybinds-add"
            title: "Add a shortcut"
            description: "Run a command or an action from a key combination."
            keywords: "keybind hotkey custom command app website folder window"
            stacked: true

            Column {
                id: form
                width: parent.width
                spacing: 8

                property bool open: false
                property string group: "Run"
                property var entry: HyprKeybindService.catalog.Run[0]
                readonly property string action: entry.input ? HyprKeybindService.typed(entry, value.text) : entry.action
                readonly property string problem: keys.combo ? HyprKeybindService.risk(keys.combo) : ""

                function close() {
                    keys.stop(); keys.combo = ""; value.text = ""; title.text = ""
                    open = false
                }

                Button {
                    text: form.open ? "Close" : "New shortcut"
                    primary: !form.open
                    onClicked: form.open ? form.close() : form.open = true
                }

                Column {
                    width: parent.width
                    spacing: 8
                    visible: form.open

                    Label { text: "Shortcut" }
                    KeyCapture { id: keys; width: parent.width }
                    Label {
                        width: parent.width
                        visible: text !== ""
                        text: form.problem || HyprKeybindService.error
                        color: Theme.accent
                        wrapMode: Text.Wrap
                    }

                    Label { text: "Does what" }
                    Chips {
                        width: parent.width
                        model: Object.keys(HyprKeybindService.catalog)
                        current: form.group
                        onPicked: label => { form.group = label; form.entry = HyprKeybindService.catalog[label][0] }
                    }
                    Chips {
                        width: parent.width
                        model: HyprKeybindService.catalog[form.group].map(e => e.label)
                        current: form.entry.label
                        onPicked: label => form.entry = HyprKeybindService.catalog[form.group].find(e => e.label === label)
                    }
                    Field { id: value; width: parent.width; visible: !!form.entry.input; hint: form.entry.input ?? "" }
                    Field { id: title; width: parent.width; hint: "Name (optional)" }

                    Button {
                        text: "Add"
                        primary: true
                        opacity: keys.combo && form.action && !form.problem ? 1 : 0.4
                        onClicked: {
                            if (!keys.combo || !form.action || form.problem) return
                            const name = title.text || (form.entry.input ? "" : form.entry.label)
                            if (HyprKeybindService.add(name, keys.combo, form.action)) form.close()
                        }
                    }
                }
            }
        }
    }

    SettingsCard {
        title: "Shortcuts"

        SettingsRow {
            settingId: "keybinds-list"
            title: "All shortcuts"
            description: "Click a name to rename it, or click the keys to change them."
            keywords: "keybind hotkey list rename edit"
            stacked: true

            Column {
                width: parent.width
                spacing: 6

                Chips {
                    width: parent.width
                    model: HyprKeybindService.categories
                    current: page.category
                    onPicked: label => page.category = label
                }
                Field { id: filter; width: parent.width; hint: "Search all shortcuts" }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: HyprKeybindService.error
                    color: Theme.accent
                    wrapMode: Text.Wrap
                }

                Repeater {
                    model: HyprKeybindService.binds.filter(b => filter.text === "" ? b.category === page.category
                        : (b.name + " " + b.combo + " " + HyprKeybindService.shown(b.combo) + " " + b.action).toLowerCase().includes(filter.text.toLowerCase()))

                    Item {
                        id: row
                        required property var modelData
                        property string mode: ""     // "", "name" or "keys"

                        width: parent.width
                        height: content.height + 14

                        Column {
                            id: content
                            y: 7
                            width: parent.width
                            spacing: 6

                            Item {
                                width: parent.width
                                height: 34

                                Column {
                                    width: parent.width - side.width - 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    Label {
                                        width: parent.width
                                        text: row.modelData.name + (nameArea.containsMouse ? "  ✎" : "")
                                        color: Theme.fg
                                        font.pixelSize: Theme.fontSizeSm
                                    }
                                    Label {
                                        width: parent.width
                                        visible: row.modelData.showAction
                                        text: row.modelData.action
                                    }
                                }
                                MouseArea {
                                    id: nameArea
                                    width: parent.width - side.width - 12
                                    height: parent.height
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { keyBox.stop(); row.mode = row.mode === "name" ? "" : "name" }
                                }

                                Row {
                                    id: side
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6

                                    Button {
                                        visible: row.mode !== "keys"
                                        text: HyprKeybindService.shown(row.modelData.combo)
                                        onClicked: if (!row.modelData.loop) { row.mode = "keys"; keyBox.start() }
                                    }
                                    KeyCapture {
                                        id: keyBox
                                        visible: row.mode === "keys"
                                        onCancelled: row.mode = ""
                                    }
                                    Button {
                                        visible: row.mode === "keys"
                                        text: "Save"
                                        primary: true
                                        onClicked: {
                                            keyBox.stop()
                                            if (keyBox.combo && HyprKeybindService.rebind(row.modelData, keyBox.combo))
                                                row.mode = ""
                                        }
                                    }
                                    Button {
                                        visible: row.mode === "keys"
                                        text: "Cancel"
                                        onClicked: { keyBox.stop(); row.mode = "" }
                                    }
                                    Button {
                                        visible: row.mode === "" && row.modelData.file !== "binds.lua"
                                        text: "Remove"
                                        onClicked: HyprKeybindService.remove(row.modelData)
                                    }
                                }
                            }

                            Loader {
                                width: parent.width
                                active: row.mode === "name"
                                visible: active
                                sourceComponent: Column {
                                    spacing: 6
                                    Field { id: newName; width: parent.width; text: row.modelData.name; hint: "Name" }
                                    Row {
                                        spacing: 6
                                        Button {
                                            text: "Save"
                                            primary: true
                                            onClicked: if (HyprKeybindService.rename(row.modelData, newName.text))
                                                row.mode = ""
                                        }
                                        Button { text: "Cancel"; onClicked: row.mode = "" }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: if (!SettingsIndex.scanning) HyprKeybindService.refresh()
}
