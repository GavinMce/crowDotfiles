import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../../config"

Scope {
    id: root

    NotificationServer {
        id: server
        keepOnReload: true
    }

    // Single panel anchored to top-right, hidden when empty
    PanelWindow {
        visible:       server.trackedNotifications.length > 0
        anchors { top: true; right: true }
        exclusiveZone: 0
        width:         360
        height:        notifColumn.implicitHeight + 16
        color:         "transparent"

        Column {
            id:            notifColumn
            anchors {
                top:         parent.top
                right:       parent.right
                topMargin:   8
                rightMargin: 8
            }
            spacing: 8

            Repeater {
                model: server.trackedNotifications

                delegate: Rectangle {
                    required property var modelData
                    width:  340
                    height: cardCol.implicitHeight + 20
                    radius: Theme.radius
                    color:  Theme.surface
                    border.color: Theme.overlay
                    border.width: 1

                    Column {
                        id: cardCol
                        anchors { fill: parent; margins: 10 }
                        spacing: 4

                        Text {
                            text:           modelData.appName
                            color:          Theme.subtext
                            font.family:    Theme.font
                            font.pixelSize: Theme.fontSizeS
                            visible:        modelData.appName.length > 0
                        }
                        Text {
                            text:           modelData.summary
                            color:          Theme.text
                            font.family:    Theme.font
                            font.pixelSize: Theme.fontSizeM
                            font.bold:      true
                            wrapMode:       Text.WordWrap
                            width:          parent.width
                        }
                        Text {
                            visible:        modelData.body.length > 0
                            text:           modelData.body
                            color:          Theme.subtext
                            font.family:    Theme.font
                            font.pixelSize: Theme.fontSizeS
                            wrapMode:       Text.WordWrap
                            width:          parent.width
                            maximumLineCount: 3
                            elide:          Text.ElideRight
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked:    modelData.dismiss()
                    }
                }
            }
        }
    }
}
