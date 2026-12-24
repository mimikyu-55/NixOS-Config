//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

ShellRoot {
    // Show on the right monitor (see hosts/<host>/monitors/monitors.lua);
    // fall back to the first screen if it isn't connected.
    // Variants recreates the windows when the output comes back (e.g. monitor powered off/on).
    property var targetScreens: {
        const s = Quickshell.screens.find(s => s.name === "DP-2") ?? Quickshell.screens[0];
        return s ? [s] : [];
    }

    // Lives outside the per-screen window so the daemon survives the output disappearing
    NotificationServer {
        id: notificationServer
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true

        onNotification: n => n.tracked = true
    }

    Variants {
        model: targetScreens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: targetScreens

        Notifications {
            required property var modelData
            screen: modelData
            server: notificationServer
        }
    }

    Launcher {}

    // Some apps (Apploggd, ProtonVPN) don't re-register when the tray watcher
    // changes owner (e.g. qs restart), so re-register any existing items on startup
    Process {
        running: true
        command: ["sh", "-c", `
            busctl --user list --no-legend --acquired \
            | awk '$1 ~ /^org\\.(kde|freedesktop)\\.StatusNotifierItem-/ {print $1}' \
            | xargs -r -n1 busctl --user call org.kde.StatusNotifierWatcher \
                /StatusNotifierWatcher org.kde.StatusNotifierWatcher \
                RegisterStatusNotifierItem s`]
    }
}
