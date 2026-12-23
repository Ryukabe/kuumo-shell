import QtQuick
import "../../components"
import "../../styles"

// The base of every settings page: its content, scrolling when it is taller than the
// window. The title is in SettingsHeader. A page file is just `SettingsPage { ...cards... }`.
Item {
    id: root

    default property alias content: body.data

    // Set once, so a page on its way out never saves under the next page's id
    property string pageId: ""
    property real restoreTarget: 0
    property int restoreCount: 0

    Component.onCompleted: {
        // SettingsIndex builds pages off screen; those keep no scroll position
        if (SettingsIndex.scanning) return
        root.pageId = SettingsNav.page
        if (!SettingsNav.returning) return
        root.restoreTarget = SettingsNav.scrollMemory[root.pageId] ?? 0
        if (root.restoreTarget > 0) restore.start()
    }

    MoonFlickable {
        id: scroller
        anchors.fill: parent
        contentHeight: body.y + body.height + SettingsLayout.pagePad

        Column {
            id: body
            x: SettingsLayout.pagePad
            y: SettingsLayout.sectionGap
            width: root.width - 2 * SettingsLayout.pagePad
            spacing: SettingsLayout.sectionGap
        }
    }

    Connections {
        target: scroller.flickable
        function onContentYChanged() {
            if (root.pageId !== "")
                SettingsNav.scrollMemory[root.pageId] = scroller.flickable.contentY
        }
    }

    // The content gets its height a moment after the page loads, so try until it fits
    Timer {
        id: restore
        interval: SettingsLayout.restoreMs
        repeat: true
        onTriggered: {
            const flick = scroller.flickable
            const maxY = Math.max(0, flick.contentHeight - flick.height)
            root.restoreCount++
            if (maxY >= root.restoreTarget || root.restoreCount >= SettingsLayout.restoreTries) {
                restore.stop()
                flick.contentY = Math.min(root.restoreTarget, maxY)
            }
        }
    }
}