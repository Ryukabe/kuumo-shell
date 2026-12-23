import QtQuick
import Quickshell.Io
import "../../modules/apptheme"
import "../../modules/settings"

// qs ipc call apptheme <function>
IpcHandler {
    target: "apptheme"

    // Start the app-theme service when the IPC handler is created.
    // QtQuick is imported above so Component.onCompleted is available.
    Component.onCompleted: {
        const serviceStarted = AppThemeService.started
    }

    // Recolor every enabled app now, without waiting for a theme change.
    function apply(): void { AppThemeService.applyNow() }

    // Switch one app on or off, e.g. `qs ipc call apptheme set kitty true`.
    function set(app: string, on: bool): void {
        const switches = {
            kitty: "appThemeKitty",
            btop: "appThemeBtop",
            gtk3: "appThemeGtk3",
            helium: "appThemeHelium",
            zen: "appThemeZen",
            vscode: "appThemeVscode"
        }
        const key = switches[app]
        if (key === undefined) {
            console.warn("apptheme: unknown app '" + app + "' (kitty, btop, gtk3, helium, zen or vscode)")
            return
        }
        SettingsState.set(key, on)
    }
}
