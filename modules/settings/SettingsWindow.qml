pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../styles"
import "../../components"

// The Settings window: a floating window with the grouped sidebar on the left and the open
// page on the right. Esc goes back, then closes. Ctrl+F searches.
FloatingWindow {
    id: root

    // A Hyprland window rule can match this title
    title: "kuumo-settings"
    color: Theme.bg
    visible: SettingsNav.open
    implicitWidth: SettingsLayout.windowW
    implicitHeight: SettingsLayout.windowH
    minimumSize: Qt.size(SettingsLayout.minW, SettingsLayout.minH)

    onVisibleChanged: {
        // Never keep the search field active from last time
        keyRoot.forceActiveFocus()
        if (visible) SettingsIndex.scan()
        else SettingsNav.open = false
    }

    // Apply the saved settings now, so they hold even if this window is never opened
    Component.onCompleted: SettingsState.start()

    Item {
        id: keyRoot
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F) {
                search.focusField()
                event.accepted = true
            } else if ((event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Left) {
                SettingsNav.back()
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                if (SettingsNav.canGoBack) SettingsNav.back()
                else SettingsNav.hide()
                event.accepted = true
            }
        }

        // The mouse's back button
        TapHandler {
            acceptedButtons: Qt.BackButton
            onTapped: SettingsNav.back()
        }

        // ── The sidebar ──
        Rectangle {
            id: sidebar
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: SettingsLayout.sidebarW
            color: Theme.bg

            Text {
                id: sidebarTitle
                x: SettingsLayout.sidebarPad + SettingsLayout.itemPad
                y: SettingsLayout.sidebarPad
                height: SettingsLayout.itemH
                verticalAlignment: Text.AlignVCenter
                text: "Settings"
                color: Theme.fg
                font.family: Theme.fontText
                font.pixelSize: Theme.fontSizeLg
                font.weight: Font.DemiBold
            }

            SearchField {
                id: search
                anchors.top: sidebarTitle.bottom
                anchors.topMargin: SettingsLayout.itemGap
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: SettingsLayout.sidebarPad
                anchors.rightMargin: SettingsLayout.sidebarPad

                onMoveDown: results.next()
                onMoveUp: results.previous()
                onAccepted: results.openCurrent()
            }

            // The pages by group, while nothing is typed
            MoonFlickable {
                id: pagesFlick
                anchors.top: search.bottom
                anchors.topMargin: SettingsLayout.sidebarPad
                anchors.bottom: parent.bottom
                anchors.bottomMargin: SettingsLayout.sidebarPad
                anchors.left: parent.left
                anchors.leftMargin: SettingsLayout.sidebarPad
                anchors.right: parent.right
                visible: search.text === ""
                contentHeight: groupsColumn.height

                Column {
                    id: groupsColumn
                    // Leaves the right gutter free for the scrollbar
                    width: pagesFlick.width - SettingsLayout.sidebarPad
                    spacing: SettingsLayout.groupGap

                    Repeater {
                        model: SettingsRegistry.groups

                        delegate: Column {
                            id: group
                            required property var modelData

                            width: groupsColumn.width
                            spacing: SettingsLayout.itemGap

                            Text {
                                visible: group.modelData.title !== ""
                                x: SettingsLayout.itemPad
                                height: SettingsLayout.groupLabelH
                                verticalAlignment: Text.AlignVCenter
                                text: group.modelData.title
                                color: Theme.fgMuted
                                font.family: Theme.fontText
                                font.pixelSize: Theme.fontSizeXs
                                font.weight: Font.Medium
                            }

                            Repeater {
                                model: SettingsRegistry.pages.filter(
                                    p => p.group === group.modelData.id && !p.parent)

                                delegate: SidebarItem {
                                    required property var modelData
                                    entry: modelData
                                    onClicked: SettingsNav.goTo(entry.id)
                                }
                            }
                        }
                    }
                }
            }

            // The results, once something is typed
            SearchResults {
                id: results
                anchors.top: search.bottom
                anchors.topMargin: SettingsLayout.sidebarPad
                anchors.bottom: parent.bottom
                anchors.bottomMargin: SettingsLayout.sidebarPad
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: SettingsLayout.sidebarPad
                anchors.rightMargin: SettingsLayout.sidebarPad
                visible: search.text !== ""
                query: search.text

                onOpened: search.clear()
            }
        }

        // ── The open page ──
        SettingsHeader {
            id: header
            anchors.left: sidebar.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: SettingsLayout.pagePad
            anchors.rightMargin: SettingsLayout.pagePad
            anchors.topMargin: SettingsLayout.headerTop
        }

        Loader {
            id: pageLoader
            anchors.left: sidebar.right
            anchors.right: parent.right
            anchors.top: header.bottom
            anchors.bottom: parent.bottom
            source: SettingsNav.pagesDir + SettingsNav.current.file
            onLoaded: fade.restart()
        }

        NumberAnimation {
            id: fade
            target: pageLoader
            property: "opacity"
            from: 0
            to: 1
            duration: Motion.hoverFade
            easing.type: Easing.OutCubic
        }

        // Lies over everything and only watches presses, so clicks still reach what is
        // underneath. A press outside the search box deactivates it.
        Item {
            id: pressWatcher
            anchors.fill: parent
            z: 100

            PointHandler {
                onActiveChanged: {
                    if (!active) return
                    const p = search.mapFromItem(pressWatcher, point.position.x, point.position.y)
                    if (!search.contains(p)) keyRoot.forceActiveFocus()
                }
            }
        }
    }
}