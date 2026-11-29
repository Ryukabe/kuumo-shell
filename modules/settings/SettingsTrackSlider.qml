// SettingsTrackSlider.qml — a full-width slider with a track bar and a draggable handle,
// inspired by the Obsidian / Minimal-Island-Shell slider style: label and value readout
// on top, then a track with a filled portion and a round handle below.
//
// It reads the current value from Config.qml (like SettingsSlider) but draws its own
// track instead of wrapping MoonSlider. It is self-contained: it registers with the
// search index the same way SettingsRow does.
//
// Usage:
//   SettingsTrackSlider {
//       settingId: "zoom-level"
//       title: "Zoom level"
//       description: "Controls the overall zoom."
//       settingKey: "zoomLevel"
//       from: 50; to: 200; stepSize: 5; unit: "%"
//   }
import QtQuick
import "../../styles"
import "../.." as Root

Item {
    id: root

    // Search & launcher integration (same as SettingsRow)
    property string settingId: ""
    property string title: ""
    property string description: ""
    property string keywords: ""
    property bool inLauncher: true

    // The Config.qml property this slider changes (must be in SettingsState.keys)
    required property string settingKey
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string unit: ""
    // Shown value = real value * displayScale (e.g. 100 turns 0.5 into 50)
    property real displayScale: 1
    // Optional icon before the value readout (Material Symbols name)
    property string icon: ""

    // Computed from Config
    readonly property real current: Root.Config[root.settingKey]
    readonly property real _span: root.to - root.from
    readonly property real _ratio: root._span > 0
        ? Math.max(0, Math.min(1, (root.current - root.from) / root._span)) : 0
    readonly property string _displayValue:
        Math.round(root.current * root.displayScale * 100) / 100 + (root.unit !== "" ? " " + root.unit : "")

    // Search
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

    // Launcher integration
    function controlInfo() {
        if (!root.inLauncher) return null
        return {
            key: root.settingKey, kind: "number",
            from: root.from, to: root.to,
            step: root.stepSize,
            unit: root.unit,
            scale: root.displayScale
        }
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
    height: root.description !== "" ? 86 : 72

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

    // ── Snap value from mouse X on the track ──
    function _setFromX(mouseX) {
        const usable = trackArea.width - handle.width
        if (usable <= 0) return
        const r = Math.max(0, Math.min(1, (mouseX - handle.width / 2) / usable))
        let v = root.from + r * root._span
        if (root.stepSize > 0) {
            v = root.from + Math.round((v - root.from) / root.stepSize) * root.stepSize
        }
        v = Math.max(root.from, Math.min(root.to, v))
        v = Math.round(v * 1000) / 1000
        if (v !== root.current) SettingsState.set(root.settingKey, v)
    }

    // ── Keyboard control ──
    Keys.onLeftPressed: root._nudge(-1)
    Keys.onRightPressed: root._nudge(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_PageDown) { root._nudge(-5); event.accepted = true }
        else if (event.key === Qt.Key_PageUp) { root._nudge(5); event.accepted = true }
    }

    function _nudge(steps) {
        const v = Math.max(root.from, Math.min(root.to, root.current + steps * root.stepSize))
        const snapped = Math.round(v * 1000) / 1000
        if (snapped !== root.current) SettingsState.set(root.settingKey, snapped)
    }

    // ── Layout ──
    Column {
        anchors.fill: parent
        anchors.leftMargin: SettingsLayout.rowPadX
        anchors.rightMargin: SettingsLayout.rowPadX
        anchors.topMargin: 10
        anchors.bottomMargin: 10
        spacing: Theme.spacingSm

        // Top row: title + description on the left, value readout on the right
        Row {
            width: parent.width
            spacing: Theme.spacingSm

            Column {
                width: parent.width - valueReadout.width - parent.spacing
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

            Row {
                id: valueReadout
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    visible: root.icon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.icon
                    color: Theme.fgMuted
                    font.family: Theme.fontIcon
                    font.pixelSize: Theme.fontSizeMd
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root._displayValue
                    color: Theme.fgMuted
                    font.family: Theme.fontText
                    font.pixelSize: Theme.fontSizeSm
                }
            }
        }

        // The track
        Item {
            id: trackArea
            width: parent.width
            height: 20

            // Background track
            Rectangle {
                id: track
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 6
                radius: 3
                color: Theme.elevatedBg
                border.color: Theme.border
                border.width: 1
            }

            // Filled portion
            Rectangle {
                anchors.left: track.left
                anchors.verticalCenter: track.verticalCenter
                height: track.height
                radius: track.radius
                width: handle.x + handle.width / 2
                color: Theme.accent
            }

            // The handle
            Rectangle {
                id: handle
                width: 16
                height: 16
                radius: 8
                anchors.verticalCenter: parent.verticalCenter
                x: root._ratio * (trackArea.width - width)
                color: Theme.fg
                border.color: Theme.accent
                border.width: 2
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                onPressed: mouse => {
                    root.forceActiveFocus()
                    root._setFromX(mouse.x)
                }
                onPositionChanged: mouse => { if (pressed) root._setFromX(mouse.x) }
            }
        }
    }
}
