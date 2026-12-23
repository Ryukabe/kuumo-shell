# Kuumo startup warning fixes

## Source fixes included

1. `modules/control/PhoneIcon.qml` imports `../phone`, making the `KdeConnectService` singleton visible. This resolves the undefined-type reference and the invalid `onPulsed` signal-handler warnings.
2. `core/ipc/AppThemeIpc.qml` moves the `switches` lookup object inside `set()`. `IpcHandler` exposes properties through IPC, and the JavaScript object was being treated as an unsupported `QVariant` IPC property.

## Warnings that require action on the host

### Quickshell / Qt build mismatch

The installed Quickshell binary was built against Qt 6.12.0, while the runtime libraries are Qt 6.12.1. Rebuild/reinstall the *same Quickshell package variant* against the currently installed Qt libraries. On Arch-based systems, first identify the installed package with:

```sh
pacman -Q | grep -i quickshell
```

Then rebuild that exact package using the package manager/AUR helper that installed it. Do not mix `quickshell`, `quickshell-git`, and locally built variants. Restart the shell after rebuilding.

### Notification server already registered

Only one notification daemon/server can own the freedesktop notification service. Check for another running daemon or another Quickshell instance:

```sh
pgrep -a -f 'quickshell|(^|/)qs($| )|mako|dunst|swaync'
 busctl --user status org.freedesktop.Notifications
```

Keep the notification implementation you intend to use and stop/disable the duplicate. If Kuumo is intended to own notifications, disable the competing daemon. Do not kill unrelated processes blindly.

### Polkit agent already registered

Only one polkit authentication agent should register for the session. Check which agents are running:

```sh
pgrep -a -f 'polkit|polkit-kde|hyprpolkitagent|lxqt-policykit|mate-polkit|polkit-gnome'
```

Choose either Kuumo's `PolkitAgent` or the existing desktop agent. If keeping Kuumo's agent, disable the other agent's autostart; if keeping the desktop agent, disable Kuumo's `PolkitService` startup. Do not run two agents.

### Portal application-ID conflict

The portal warning can occur when another shell instance or another process has already associated the D-Bus connection with an application ID. First ensure only one Kuumo/Quickshell instance is running, then log out and back in if the association remains stale. The screenshot alone does not identify which process owns it, so this should not be “fixed” by suppressing the warning.

## Validation

The two source changes were inspected and the archive contents verified. A live Quickshell launch and Qt runtime test are not possible in this build environment; confirm with `qs` on the target Hyprland session.
