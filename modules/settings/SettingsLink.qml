import QtQuick
import "../../styles"

// A row that opens a sub-page: icon, title, what is inside, and a chevron.
// Usage inside a SettingsCard: SettingsLink { page: "island-music" }
Item {
    id: root

    // The id of the sub-page in SettingsRegistry.pages
    required property string page

    readonly property var entry: SettingsRegistry.pages.find(p => p.id === root.page)

    width: parent ? parent.width : 0
    height: Math.max(SettingsLayout.rowH, texts.implicitHeight + 2 * SettingsLayout.rowPadY)

    // The line above the row (not on the first row of a card)
    Rectangle {
        width: parent.width
        height: SettingsLayout.borderW
        color: Theme.border
        opacity: root.y > 0 ? 1 : 0
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSmall
        color: Theme.elevatedBg
        opacity: mouse.containsMouse ? SettingsLayout.hoverOpacity : 0
        Behavior on opacity {
            NumberAnimation { duration: Motion.hoverFade; easing.type: Easing.OutCubic }
        }
    }

    Text {
        id: icon
        x: SettingsLayout.rowPadX
        width: Theme.fontSizeLg
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: root.entry.icon
        color: Theme.fgMuted
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeLg
    }

    Column {
        id: texts
        anchors.left: icon.right
        anchors.leftMargin: SettingsLayout.iconGap
        anchors.right: chevron.left
        anchors.rightMargin: SettingsLayout.iconGap
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: parent.width
            text: root.entry.title
            color: Theme.fg
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeSm
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: root.entry.subtitle
            color: Theme.fgMuted
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeXs
            wrapMode: Text.Wrap
        }
    }

    Text {
        id: chevron
        anchors.right: parent.right
        anchors.rightMargin: SettingsLayout.rowPadX
        anchors.verticalCenter: parent.verticalCenter
        text: "chevron_right"
        color: Theme.fgMuted
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeLg
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: SettingsNav.goTo(root.page)
    }
}