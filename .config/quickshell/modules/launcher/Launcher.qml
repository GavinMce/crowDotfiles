import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"

PanelWindow {
    id: root
    visible: false

    // Full-screen overlay — doesn't reserve bar space
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: -1
    color: "transparent"

    onVisibleChanged: {
        if (visible) {
            searchField.text = ""
            appModel.clear()
            appLoader.running = true
            searchField.forceActiveFocus()
        }
    }

    // Dismiss on click outside the card
    MouseArea {
        anchors.fill: parent
        onClicked: root.visible = false

        // Dim background
        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.5
        }

        // Centered search card
        Rectangle {
            anchors.centerIn: parent
            width:  520
            height: 440
            color:  Theme.surface
            radius: Theme.radius
            border.color: Theme.overlay
            border.width: 1

            // Prevent background click from closing when clicking the card
            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            ColumnLayout {
                anchors { fill: parent; margins: 12 }
                spacing: 8

                // Search input
                Rectangle {
                    Layout.fillWidth: true
                    height: 38
                    color:  Theme.bg
                    radius: Theme.radius

                    TextInput {
                        id: searchField
                        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                        verticalAlignment: TextInput.AlignVCenter
                        color:             Theme.text
                        font.family:       Theme.font
                        font.pixelSize:    Theme.fontSizeM
                        selectByMouse:     true

                        Text {
                            anchors.fill:      parent
                            verticalAlignment: Text.AlignVCenter
                            text:              "Search applications..."
                            color:             Theme.subtext
                            font:              parent.font
                            visible:           parent.text.length === 0
                            enabled:           false
                        }

                        Keys.onEscapePressed: root.visible = false
                        Keys.onReturnPressed: {
                            if (appList.currentIndex >= 0)
                                launchApp(filteredModel.get(appList.currentIndex).exec)
                        }
                        Keys.onDownPressed: appList.incrementCurrentIndex()
                        Keys.onUpPressed:   appList.decrementCurrentIndex()
                    }
                }

                // Results
                ListView {
                    id: appList
                    Layout.fillWidth:  true
                    Layout.fillHeight: true
                    clip:         true
                    model:        filteredModel
                    currentIndex: 0
                    spacing:      2

                    delegate: Rectangle {
                        width:  appList.width
                        height: 40
                        radius: 6
                        color:  ListView.isCurrentItem
                            ? Theme.accent
                            : (hoverArea.containsMouse ? Theme.overlay : "transparent")

                        Behavior on color { ColorAnimation { duration: 80 } }

                        Text {
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            text:           model.name
                            color:          ListView.isCurrentItem ? Theme.bg : Theme.text
                            font.family:    Theme.font
                            font.pixelSize: Theme.fontSizeM
                            elide:          Text.ElideRight
                            width:          parent.width - 24
                        }

                        MouseArea {
                            id:           hoverArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked:    launchApp(model.exec)
                            onEntered:    appList.currentIndex = index
                        }
                    }
                }
            }
        }
    }

    ListModel { id: appModel }
    ListModel {
        id: filteredModel
        function rebuild(query) {
            clear()
            const q = query.toLowerCase()
            for (let i = 0; i < appModel.count; i++) {
                const item = appModel.get(i)
                if (!q || item.name.toLowerCase().includes(q))
                    append({ name: item.name, exec: item.exec })
            }
        }
    }

    Connections {
        target: searchField
        function onTextChanged() {
            filteredModel.rebuild(searchField.text)
            appList.currentIndex = 0
        }
    }

    Process {
        id: appLoader
        command: ["python3", Qt.resolvedUrl("../../scripts/list-apps.py").replace("file://", "")]
        stdout: SplitParser {
            onRead: data => {
                const parts = data.split("||")
                if (parts.length >= 2)
                    appModel.append({ name: parts[0], exec: parts[1] })
            }
        }
        onRunningChanged: {
            if (!running) filteredModel.rebuild(searchField.text)
        }
    }

    Process {
        id: launcher
        property string cmd: ""
        command: ["bash", "-c", cmd]
    }

    function launchApp(exec) {
        const clean = exec.replace(/%[fFuUdDnNickvm]/g, "").trim()
        launcher.cmd = clean
        launcher.running = true
        root.visible = false
    }
}
