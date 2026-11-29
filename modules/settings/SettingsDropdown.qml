// SettingsDropdown.qml — an inline dropdown that unfolds its options inside the settings
// layout (no popup). Click the pill to open it; the options slide out below the header.
// Long lists scroll: at most `maxVisibleOptions` rows are shown at once.
// Works alongside MoonDropdown (the popup version): this one is for when the dropdown
// should stay inside the page flow, like Obsidian's "Window frame style" picker.
//
// Usage inside a SettingsCard:
//   SettingsDropdown {
//       settingId: "my-dropdown"
//       title: "Transition"
//       description: "How the wallpaper changes."
//       options: [{ value: "fade", label: "Fade" }, ...]
//       value: Config.wallpaperTransition
//       onPicked: value => SettingsState.set("wallpaperTransition", value)
//   }
import QtQuick
import "../../styles"

Item {
    id: root

    property string settingId: ""
    property string title: ""
    property string description: ""
    property string keywords: ""
    property string configKey: ""
    property bool inLauncher: true
    // [{ value: "x", label: "X" }, ...]
    property var options: []
    property var value
    property int maxVisibleOptions: 8
    property bool open: false
    signal picked(var value)

    readonly property var current: root.options.find(o => o.value === root.value)
    readonly property int _optionH: 34
    readonly property int _optionGap: 2

    // Searchable
    readonly property bool highlighted: root.settingId !== "" && SettingsNav.highlight === root.settingId
    onHighlightedChanged: if (highlighted) flash.restart()

    function cardTitle() {
        let item = root.parent
        while (item) {
            if (item.isCard) return item.title
            item = item.parent
        }
        return ""
    }

    function controlInfo() {
        if (!root.inLauncher || root.configKey === "" || root.options.length === 0) return null
        SettingsState.captureDefaults()
        if (SettingsState.defaults[root.configKey] === undefined) return null
        return { key: root.configKey, kind: "choice", options: root.options }
    }

    Component.onCompleted: {
        if (SettingsIndex.scanning && root.settingId !== "") {
            SettingsIndex.register({
                id: root.settingId,
                title: root.title,
                description: root.description,
                section: root.cardTitle(),
                keywords: root.keywords,
                control: root.controlInfo()
            })
        }
        if (highlighted) flash.restart()
    }

    width: parent ? parent.width : 0
    height: header.height + (root.open ? optionFlick.height + Theme.spacingSm : 0)
    clip: true

    Behavior on height {
        NumberAnimation { duration: Motion.fadeIn; easing.type: Easing.OutCubic }
    }

    // The line above the row (not on the first row of a card)
    Rectangle {
        width: parent.width
        height: SettingsLayout.borderW
        color: Theme.border
        opacity: root.y > 0 ? 1 : 0
    }

    // Flash layer for search highlight
    Rectangle {
        id: flashLayer
        anchors.fill: parent
        radius: Theme.radiusSmall
        color: Theme.elevatedBg
        opacity: 0
    }

    SequentialAnimation {
        id: flash
        NumberAnimation {
            target: flashLayer; property: "opacity"; to: 1
            duration: Motion.hoverFade; easing.type: Easing.OutCubic
        }
        PauseAnimation { duration: SettingsLayout.flashHoldMs }
        NumberAnimation {
            target: flashLayer; property: "opacity"; to: 0
            duration: SettingsLayout.flashFadeMs; easing.type: Easing.OutCubic
        }
    }

    // ── Header ──
    Item {
        id: header
        width: parent.width
        height: Math.max(SettingsLayout.rowH, headerTexts.implicitHeight + 2 * SettingsLayout.rowPadY)

        Row {
            anchors.fill: parent
            anchors.leftMargin: SettingsLayout.rowPadX
            anchors.rightMargin: SettingsLayout.rowPadX
            spacing: Theme.spacingMd

            Column {
                id: headerTexts
                width: parent.width - pill.width - parent.spacing
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    width: parent.width
                    text: root.title
                    color: Theme.fg
                    font.family: Theme.fontText
                    font.pixelSize: Theme.fontSizeSm
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    visible: root.description !== ""
                    text: root.description
                    color: Theme.fgMuted
                    font.family: Theme.fontText
                    font.pixelSize: Theme.fontSizeXs
                    wrapMode: Text.Wrap
                }
            }

            // The pill showing the current choice
            Rectangle {
                id: pill
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 34
                implicitWidth: pillLabel.implicitWidth + pillChevron.implicitWidth + Theme.spacingMd + 2 * 12
                radius: height / 2
                color: pillMouse.containsMouse || root.open ? Theme.elevatedBg : Theme.subBg

                Behavior on color {
                    ColorAnimation { duration: Motion.hoverFade }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: Theme.spacingSm

                    Text {
                        id: pillLabel
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.current ? root.current.label : ""
                        color: Theme.fg
                        font.family: Theme.fontText
                        font.pixelSize: Theme.fontSizeSm
                    }

                    Text {
                        id: pillChevron
                        anchors.verticalCenter: parent.verticalCenter
                        text: "expand_more"
                        color: Theme.fgMuted
                        font.family: Theme.fontIcon
                        font.pixelSize: Theme.fontSizeLg
                        rotation: root.open ? 180 : 0

                        Behavior on rotation {
                            NumberAnimation { duration: Motion.fadeIn; easing.type: Easing.OutCubic }
                        }
                    }
                }

                MouseArea {
                    id: pillMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.open = !root.open
                }
            }
        }
    }

    // ── Options list ──
    Flickable {
        id: optionFlick
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.leftMargin: SettingsLayout.rowPadX
        anchors.rightMargin: SettingsLayout.rowPadX
        height: Math.min(optionCol.implicitHeight,
                         root.maxVisibleOptions * (root._optionH + root._optionGap))
        contentWidth: width
        contentHeight: optionCol.implicitHeight
        interactive: contentHeight > height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        visible: root.open || root.height > header.height

        Column {
            id: optionCol
            width: optionFlick.width
            spacing: root._optionGap

            Repeater {
                model: root.options

                delegate: Rectangle {
                    id: opt
                    required property var modelData
                    readonly property bool active: root.value === opt.modelData.value

                    width: optionCol.width
                    height: root._optionH
                    radius: Theme.radiusSmall
                    color: opt.active ? Theme.fg : (optMouse.containsMouse ? Theme.elevatedBg : "transparent")

                    Behavior on color {
                        ColorAnimation { duration: Motion.hoverFade }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        text: opt.modelData.label
                        color: opt.active ? Theme.subBg : Theme.fg
                        font.family: Theme.fontText
                        font.pixelSize: Theme.fontSizeSm
                        font.weight: opt.active ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: optMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.open = false
                            root.picked(opt.modelData.value)
                        }
                    }
                }
            }
        }
    }
}
