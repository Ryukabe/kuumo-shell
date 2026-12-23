import Quickshell.Io
import "../../modules/apptheme"
import "../../modules/settings"

// qs ipc call apptheme <function>
IpcHandler {
    target: "apptheme"

    // A singleton only exists once something uses it; reading this starts the service with the shell
    readonly property bool started: AppThemeService.started

    // The Config key of each app's switch
    readonly property var switches: ({
        kitty: "appThemeKitty",
        btop: "appThemeBtop",
        gtk3: "appThemeGtk3",
        helium: "appThemeHelium",
        zen: "appThemeZen",
        vscode: "appThemeVscode"
    })

    // Recolor every enabled app now, without waiting for a theme change
    function apply(): void { AppThemeService.applyNow() }

    // Switch one app on or off, e.g. `qs ipc call apptheme set kitty true`
    function set(app: string, on: bool): void {
        const key = switches[app]
        if (key === undefined) {
            console.warn("apptheme: unknown app '" + app + "' (kitty, btop, gtk3, helium or zen)")
            return
        }
        SettingsState.set(key, on)
    }
}