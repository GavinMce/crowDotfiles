import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"

// Centered bottom-of-screen OSD for volume and brightness.
// Triggered via: qs ipc call osd handle "volume:75"
PanelWindow {
    id: root
    visible: false

    anchors { bottom: true; left: true; right: true }
    exclusiveZone: 0
    height: 80
    color: "transparent"

    IpcHandler {
        target: "osd"
        function handle(msg: string): void {
            const parts = msg.split(":")
            if (parts.length < 2) return
            root.show(parts[0], parseFloat(parts[1]))
        }
    }

    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: root.visible = false
    }

    function show(type: string, value: real) {
        osdLabel.text  = type === "volume" ? "Volume" : "Brightness"
        osdValue.value = Math.min(Math.max(value, 0), 100) / 100
        root.visible   = true
        hideTimer.restart()
    }

    // Card centered horizontally in the panel
    Rectangle {
        anchors.centerIn: parent
        width:  200
        height: 64
        radius: Theme.radius
        color:  Theme.surface
        border.color: Theme.overlay
        border.width: 1

        ColumnLayout {
            anchors { fill: parent; margins: 10 }
            spacing: 6

            Text {
                id:               osdLabel
                Layout.alignment: Qt.AlignHCenter
                color:            Theme.subtext
                font.family:      Theme.font
                font.pixelSize:   Theme.fontSizeS
            }

            Rectangle {
                Layout.fillWidth: true
                height:           6
                radius:           3
                color:            Theme.overlay

                Rectangle {
                    id:     osdValue
                    property real value: 0
                    width:  parent.width * value
                    height: parent.height
                    radius: parent.radius
                    color:  Theme.accent

                    Behavior on width { NumberAnimation { duration: 120 } }
                }
            }
        }
    }
}
