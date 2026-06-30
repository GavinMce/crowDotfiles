import QtQuick
import Quickshell.Hyprland
import "../../config"

// Active workspace = wide accent pill; inactive = small grey dot
Item {
    id: root
    required property var workspace

    implicitWidth:  pill.width
    implicitHeight: Theme.barHeight

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter

        width:  workspace.focused ? 28 : 8
        height: 8
        radius: 4
        color:  workspace.focused ? Theme.accent : Theme.overlay

        Behavior on width { NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation  { duration: Theme.animFast } }
    }

    MouseArea {
        anchors.fill:    parent
        // Expand hit area beyond the small dot
        anchors.margins: -6
        hoverEnabled:    true
        cursorShape:     Qt.PointingHandCursor
        onClicked:       workspace.activate()

        // Brighten dot on hover for inactive workspaces
        onEntered: if (!workspace.focused) pill.color = Theme.subtext
        onExited:  if (!workspace.focused) pill.color = Theme.overlay
    }
}
