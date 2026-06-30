import QtQuick
import "../config"

Rectangle {
    id: root
    property string label:      ""
    property bool   active:     false
    property color  activeColor: Theme.accent
    signal clicked()

    implicitWidth:  lbl.width + 16
    implicitHeight: 28
    radius: Theme.radius
    color: active
        ? activeColor
        : (area.containsMouse ? Theme.surface : "transparent")

    Behavior on color { ColorAnimation { duration: 100 } }

    Text {
        id: lbl
        anchors.centerIn: parent
        text:             root.label
        color:            root.active ? Theme.bg : Theme.text
        font.family:      Theme.font
        font.pixelSize:   Theme.fontSizeM
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onClicked:    root.clicked()
    }
}
