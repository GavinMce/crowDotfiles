import QtQuick
import QtQuick.Layouts
import "../config"

// A small icon+label pill used in the bar status area.
Rectangle {
    id: root
    property string icon:        ""
    property string label:       ""
    property bool   dim:         false
    property color  accentColor: Theme.accent
    signal clicked()

    implicitWidth:  row.implicitWidth + 14
    implicitHeight: Theme.barHeight
    radius:         Theme.barRadius
    color:          area.containsMouse ? Theme.surface : "transparent"

    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Text {
            visible:        root.icon.length > 0
            text:           root.icon
            color:          root.dim ? Theme.subtext : Theme.text
            font.family:    Theme.font
            font.pixelSize: Theme.fontSizeM

            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }

        Text {
            visible:        root.label.length > 0
            text:           root.label
            color:          root.dim ? Theme.subtext : Theme.text
            font.family:    Theme.font
            font.pixelSize: Theme.fontSizeS

            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }
    }

    MouseArea {
        id:           area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onClicked:    root.clicked()
    }
}
