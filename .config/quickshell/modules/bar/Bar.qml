import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../../config"

PanelWindow {
    id: root
    required property var modelData
    screen: modelData

    // Extra height for the gap above/below the pill
    height: Theme.barHeight + Theme.barGap * 2
    exclusiveZone: height
    color: "transparent"

    anchors { top: true; left: true; right: true }

    // ── Floating pill ────────────────────────────────────────────────────────
    Rectangle {
        anchors {
            fill:        parent
            topMargin:   Theme.barGap
            bottomMargin: Theme.barGap
            leftMargin:  Theme.barGap
            rightMargin: Theme.barGap
        }
        radius: Theme.barRadius
        color:  Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, Theme.panelOpacity)

        RowLayout {
            anchors {
                fill:        parent
                leftMargin:  Theme.padding
                rightMargin: Theme.padding
            }
            spacing: 0

            // Left: workspace dots
            RowLayout {
                spacing: 5
                Repeater {
                    model: Hyprland.workspaces
                    delegate: WorkspaceButton {
                        required property var modelData
                        workspace: modelData
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Center: active window title
            Text {
                text:                Hyprland.activeToplevel?.title ?? ""
                color:               Theme.subtext
                font.family:         Theme.font
                font.pixelSize:      Theme.fontSizeM
                elide:               Text.ElideRight
                Layout.maximumWidth: 380
                Layout.alignment:    Qt.AlignHCenter
            }

            Item { Layout.fillWidth: true }

            // Right: status + settings
            StatusArea {}
        }
    }
}
