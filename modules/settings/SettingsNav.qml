pragma Singleton

import QtQuick
import Quickshell

// What the Settings window is showing: whether it is open, and which page.
Singleton {
    id: root

    property bool open: false
    property string page: "home"

    // The id of a setting to point out after search opened its page
    property string highlight: ""

    // True after back(): the page returned to restores its scroll position
    property bool returning: false

    // Scroll position by page id, kept while the shell runs
    property var scrollMemory: ({})

    readonly property string pagesDir: "pages/"
    readonly property var pages: SettingsRegistry.pages

    readonly property var current: root.pages.find(p => p.id === root.page) ?? root.pages[0]
    // The page above the current one, or null
    readonly property var parentPage: root.pages.find(p => p.id === root.current.parent) ?? null
    readonly property bool canGoBack: root.parentPage !== null
    // The sidebar entry to light up
    readonly property string sidebarPage: root.parentPage ? root.parentPage.id : root.current.id

    // Switch page (an unknown id is ignored)
    function goTo(id) {
        if (!root.pages.some(p => p.id === id)) return
        root.returning = false
        root.highlight = ""
        root.page = id
    }

    function back() {
        if (!root.parentPage) return
        const up = root.parentPage.id
        root.highlight = ""
        root.returning = true
        root.page = up
    }

    // Open the page of a search result, and point out the setting if the result is one
    function openEntry(entry) {
        root.goTo(entry.page)
        root.highlight = entry.id !== entry.page ? entry.id : ""
    }

    // Open the window, on a page if one is given
    function show(id) {
        if (id) root.goTo(id)
        root.open = true
    }

    function hide() { root.open = false }
    function toggle() { root.open = !root.open }
}