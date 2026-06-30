import Quickshell
import Quickshell.Io
import "modules/bar"
import "modules/launcher"
import "modules/notifications"
import "modules/osd"
import "modules/lockscreen"
import "modules/settings"

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Launcher  { id: launcher  }
    NotificationDaemon {}
    OSD       { id: osd       }
    Lockscreen{ id: lockscreen }
    Settings  { id: settings  }

    IpcHandler {
        target: "launcher"
        function handle(): void { launcher.visible = !launcher.visible }
    }

    IpcHandler {
        target: "lock"
        function handle(): void { lockscreen.activate() }
    }

    IpcHandler {
        target: "settings"
        function handle(): void { settings.toggle() }
    }
}
