import QtQuick
import Quickshell.Io
import "../../styles"
import "../hyprland"

// Click, then press the shortcut. While it listens, Hyprland is in its "capture" submap, so
// keys that are already bound reach this box instead of running. Esc leaves.
Rectangle {
    id: root

    property string combo: ""
    property string held: ""
    property bool armed: false
    signal cancelled()

    implicitWidth: 220
    implicitHeight: 32
    radius: height / 2
    color: Theme.elevatedBg
    border.width: SettingsLayout.borderW
    border.color: armed ? Theme.accent : Theme.border

    function start() {
        combo = ""; held = ""; armed = true
        forceActiveFocus()
        HyprKeybindService.capture(true)
    }
    function stop() {
        if (!armed) return
        armed = false
        HyprKeybindService.capture(false)
    }

    onActiveFocusChanged: if (!activeFocus) stop()
    onVisibleChanged: if (!visible) stop()
    Component.onDestruction: stop()

    function mods(m) {
        return [[Qt.MetaModifier, "SUPER"], [Qt.ControlModifier, "CTRL"], [Qt.ShiftModifier, "SHIFT"], [Qt.AltModifier, "ALT"]]
            .filter(p => m & p[0]).map(p => p[1])
    }
    function keyName(e) {
        const named = {}
        const list = { Left: "left", Right: "right", Up: "up", Down: "down", Return: "RETURN", Enter: "RETURN", Space: "SPACE",
            Tab: "TAB", Backspace: "BACKSPACE", Delete: "DELETE", Print: "Print", Comma: "COMMA", Period: "PERIOD",
            Semicolon: "SEMICOLON", Slash: "SLASH", Minus: "MINUS", Equal: "EQUAL" }
        for (const k in list) named[Qt["Key_" + k]] = list[k]
        const media = { VolumeMute: "XF86AudioMute", VolumeDown: "XF86AudioLowerVolume", VolumeUp: "XF86AudioRaiseVolume",
            MicMute: "XF86AudioMicMute", MonBrightnessDown: "XF86MonBrightnessDown", MonBrightnessUp: "XF86MonBrightnessUp",
            MediaPrevious: "XF86AudioPrev", MediaPlay: "XF86AudioPlay", MediaTogglePlayPause: "XF86AudioPlay", MediaNext: "XF86AudioNext" }
        for (const k in media) named[Qt["Key_" + k]] = media[k]
        if (named[e.key]) return named[e.key]
        if (e.key >= Qt.Key_F1 && e.key <= Qt.Key_F35) return "F" + (e.key - Qt.Key_F1 + 1)
        // Letters and digits by key code, so SHIFT + 1 is not read as "!"
        if ((e.key >= Qt.Key_A && e.key <= Qt.Key_Z) || (e.key >= Qt.Key_0 && e.key <= Qt.Key_9))
            return String.fromCharCode(e.key)
        return ""
    }

    Keys.onPressed: e => {
        if (!armed) return
        e.accepted = true
        if (e.key === Qt.Key_Escape) { stop(); cancelled(); return }
        const name = keyName(e)
        const now = mods(e.modifiers)
        if (name === "") { held = now.join(" + "); return }
        combo = now.concat(name).join(" + ")
    }

    Text {
        anchors.centerIn: parent
        text: HyprKeybindService.shown(root.combo) || (root.held ? root.held + " + …" : root.armed ? "Press keys…" : "Click to set keys")
        color: root.combo ? Theme.accent : Theme.fgMuted
        font.family: Theme.fontText
        font.pixelSize: Theme.fontSizeXs
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.start()
    }
}
