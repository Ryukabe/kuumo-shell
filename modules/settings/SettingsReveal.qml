// SettingsReveal.qml — wraps rows that only show under a condition. Slides open and fades in
// when `shown` turns true, and slides shut when it turns false. Put any SettingsRow or
// SettingsCard children inside it:
//   SettingsReveal { shown: Config.islandNotchMode; SettingsRow { ... } }
import QtQuick
import "../../styles"

Item {
    id: root

    default property alias content: column.data
    property bool shown: true

    width: parent ? parent.width : 0
    // Animate to the natural height when shown, collapse to 0 when hidden
    height: root.shown ? column.implicitHeight : 0
    clip: true
    opacity: root.shown ? 1 : 0
    property real revealOffset: root.shown ? 0 : Motion.contentOffset
    transform: Translate { y: root.revealOffset }
    enabled: root.shown
    // Stay visible during the closing animation until height reaches 0
    visible: root.shown || root.height > 0.5

    Behavior on height {
        NumberAnimation {
            duration: root.shown ? Motion.contentFadeIn : Motion.contentFadeOut
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: root.shown ? Motion.contentFadeIn : Motion.contentFadeOut
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }

    Behavior on revealOffset {
        NumberAnimation {
            duration: root.shown ? Motion.contentFadeIn : Motion.contentFadeOut
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }

    Column {
        id: column
        width: parent.width
        spacing: 0
    }
}
