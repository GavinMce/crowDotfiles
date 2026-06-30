import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"
import "../../components"

RowLayout {
    spacing: 4

    // ── Network ──────────────────────────────────────────────────────────────
    StatusChip {
        id: netChip
        property string ssid: "..."
        icon:  "󰤨"
        label: ssid
        dim:   ssid === "offline"

        Timer {
            interval: 15000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: netProc.running = true
        }
        Process {
            id: netProc
            command: ["bash", "-c", "nmcli -t -f NAME connection show --active 2>/dev/null | head -1"]
            stdout: SplitParser {
                onRead: data => netChip.ssid = data.trim() || "offline"
            }
        }
    }

    // ── Volume ───────────────────────────────────────────────────────────────
    StatusChip {
        id: volChip
        property int  vol:   0
        property bool muted: false
        icon:  muted ? "󰝟" : (vol < 30 ? "󰕿" : "󰕾")
        label: muted ? "mute" : vol + "%"
        dim:   muted

        Timer {
            interval: 3000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                volProc.running = true
                muteProc.running = true
            }
        }
        Process {
            id: volProc
            command: ["pamixer", "--get-volume"]
            stdout: SplitParser {
                onRead: data => {
                    const v = parseInt(data.trim())
                    if (!isNaN(v)) volChip.vol = v
                }
            }
        }
        Process {
            id: muteProc
            command: ["pamixer", "--get-mute"]
            stdout: SplitParser {
                onRead: data => volChip.muted = data.trim() === "true"
            }
        }

        onClicked: muteToggle.running = true
        Process {
            id: muteToggle
            command: ["pamixer", "-t"]
            onRunningChanged: {
                if (!running) muteProc.running = true
            }
        }
    }

    // ── Battery ───────────────────────────────────────────────────────────────
    StatusChip {
        id: batChip
        property int    pct:   -1
        property string state: "unknown"

        visible: pct >= 0

        icon: {
            if (state === "charging")      return "󰂄"
            if (pct > 80)                  return "󰁹"
            if (pct > 60)                  return "󰁾"
            if (pct > 40)                  return "󰁽"
            if (pct > 20)                  return "󰁼"
            return "󰁺"
        }
        label: pct >= 0 ? pct + "%" : ""
        dim:   pct >= 0 && pct < 20 && state === "discharging"

        Timer {
            interval: 60000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                batPctProc.running = true
                batStateProc.running = true
            }
        }
        Process {
            id: batPctProc
            command: ["bash", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1"]
            stdout: SplitParser {
                onRead: data => {
                    const v = parseInt(data.trim())
                    if (!isNaN(v) && v >= 0) batChip.pct = v
                }
            }
        }
        Process {
            id: batStateProc
            command: ["bash", "-c", "cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1"]
            stdout: SplitParser {
                onRead: data => batChip.state = data.trim().toLowerCase()
            }
        }
    }

    // ── Clock ────────────────────────────────────────────────────────────────
    Item {
        implicitWidth:  clockText.implicitWidth + 16
        implicitHeight: Theme.barHeight

        SystemClock {
            id: clock
            precision: SystemClock.Seconds
        }

        Text {
            id: clockText
            anchors.centerIn: parent
            text: {
                const h = clock.hours.toString().padStart(2, '0')
                const m = clock.minutes.toString().padStart(2, '0')
                return h + ":" + m
            }
            color:          Theme.text
            font.family:    Theme.font
            font.pixelSize: Theme.fontSizeM
            font.bold:      true
        }
    }

    // ── Settings toggle ──────────────────────────────────────────────────────
    StatusChip {
        icon:  "󰒓"
        label: ""
        onClicked: settingsIpc.running = true
        Process {
            id: settingsIpc
            command: ["qs", "ipc", "call", "settings", "handle"]
        }
    }
}
