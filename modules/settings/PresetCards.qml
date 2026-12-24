pragma ComponentBehavior: Bound

import QtQuick
import "../../styles"

// A wrapping grid of choice cards: options are [{ value, label, detail }].
Flow {
    id: root

    property var options: []
    property var value
    property int columns: 4
    signal picked(var value)

    readonly property int fit: Math.max(1, Math.min(root.columns,
        Math.floor((width + spacing) / (SettingsLayout.presetMinW + spacing))))

    width: parent ? parent.width : 0
    spacing: SettingsLayout.presetGap

    Repeater {
        model: root.options

        Rectangle {
            id: card
            required property var modelData
            readonly property bool active: modelData.value === root.value

            width: Math.max(0, Math.floor((root.width - (root.fit - 1) * root.spacing) / root.fit))
            height: SettingsLayout.presetH
            radius: Theme.radiusSmall
            color: mouse.containsMouse || active ? Theme.elevatedBg : "transparent"
            border.width: SettingsLayout.borderW
            border.color: active ? Theme.accent : Theme.border

            Behavior on color { ColorAnimation { duration: Motion.hoverFade } }
            Behavior on border.color { ColorAnimation { duration: Motion.hoverFade } }

            Column {
                anchors.fill: parent
                anchors.margins: SettingsLayout.presetPad
                spacing: SettingsLayout.presetGap / 2

                Text {
                    width: parent.width
                    text: card.modelData.label
                    color: Theme.fg
                    font.family: Theme.fontText
                    font.pixelSize: Theme.fontSizeSm
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: card.modelData.detail
                    color: Theme.fgMuted
                    font.family: Theme.fontText
                    font.pixelSize: Theme.fontSizeXs
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(card.modelData.value)
            }
        }
    }
}
