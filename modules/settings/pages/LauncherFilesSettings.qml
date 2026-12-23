import ".."
import "../../../components"
import "../../.." as Root

SettingsPage {
    SettingsCard {
        title: "Files"

        SettingsRow {
            settingId: "launcher-files-where"
            configKey: "launcherFilesWhere"
            title: "Where to look"
            description: "The whole home folder, or only the usual folders (Documents, Downloads, Desktop, Pictures, Videos and Music), which is faster."
            keywords: "folders home directory search path"

            MoonDropdown {
                options: [
                    { value: "home", label: "Home folder" },
                    { value: "common", label: "Usual folders" }
                ]
                value: Root.Config.launcherFilesWhere
                onPicked: value => SettingsState.set("launcherFilesWhere", value)
            }
        }

        SettingsRow {
            settingId: "launcher-files-hidden"
            configKey: "launcherFilesHidden"
            title: "Include hidden files"
            description: "Also finds files and folders whose name starts with a dot."
            keywords: "dotfiles config hidden"

            MoonToggle {
                checked: Root.Config.launcherFilesHidden
                onToggled: value => SettingsState.set("launcherFilesHidden", value)
            }
        }
    }

    SettingsCard {
        title: "Web"

        SettingsRow {
            settingId: "launcher-web-engine"
            configKey: "launcherWebEngine"
            title: "Search engine"
            description: "Which search engine the web search row uses."
            keywords: "duckduckgo google brave startpage browser"

            MoonDropdown {
                options: [
                    { value: "duckduckgo", label: "DuckDuckGo" },
                    { value: "google", label: "Google" },
                    { value: "brave", label: "Brave Search" },
                    { value: "startpage", label: "Startpage" }
                ]
                value: Root.Config.launcherWebEngine
                onPicked: value => SettingsState.set("launcherWebEngine", value)
            }
        }
    }
}