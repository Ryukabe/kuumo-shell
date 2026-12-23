import QtQuick
import "../../styles"

// The card above a page: an icon badge and the title. On a sub-page the badge is a back
// button and the parent's title comes first, clickable.
Rectangle {
    id: root

    height: SettingsLayout.headerH
    radius: Theme.radiusSmall
    color: Theme.subBg

    Rectangle {
        id: badge
        x: SettingsLayout.headerPad
        anchors.verticalCenter: parent.verticalCenter
        width: SettingsLayout.badgeSize
        height: width
        radius: width / 2
        color: Theme.elevatedBg
        opacity: !SettingsNav.canGoBack || backMouse.containsMouse ? 1 : SettingsLayout.hoverOpacity
        Behavior on opacity {
            NumberAnimation { duration: Motion.hoverFade; easing.type: Easing.OutCubic }
        }

        Text {
            anchors.centerIn: parent
            text: SettingsNav.canGoBack ? "arrow_back" : SettingsNav.current.icon
            color: Theme.fg
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeLg
        }

        MouseArea {
            id: backMouse
            anchors.fill: parent
            enabled: SettingsNav.canGoBack
            hoverEnabled: true
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: SettingsNav.back()
        }
    }

    Row {
        anchors.left: badge.right
        anchors.leftMargin: SettingsLayout.iconGap
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingSm

        Text {
            visible: SettingsNav.canGoBack
            anchors.verticalCenter: parent.verticalCenter
            text: SettingsNav.parentPage ? SettingsNav.parentPage.title : ""
            color: crumbMouse.containsMouse ? Theme.fg : Theme.fgMuted
            Behavior on color { ColorAnimation { duration: Motion.hoverFade } }
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeLg

            MouseArea {
                id: crumbMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: SettingsNav.back()
            }
        }

        Text {
            visible: SettingsNav.canGoBack
            anchors.verticalCenter: parent.verticalCenter
            text: "chevron_right"
            color: Theme.fgMuted
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeLg
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: SettingsNav.current.title
            color: Theme.fg
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSizeLg
            font.weight: Font.DemiBold
        }
    }
}