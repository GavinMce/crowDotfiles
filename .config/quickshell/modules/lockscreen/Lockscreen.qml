import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../../config"

Scope {
    id: root

    function activate() {
        lock.locked = true
    }

    WlSessionLock {
        id: lock
        locked: false

        // surface is instantiated once per screen automatically
        surface: Component {
            WlSessionLockSurface {
                Rectangle {
                    anchors.fill: parent
                    color:        Theme.bg

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing:          20

                        // Clock
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            color:            Theme.text
                            font.family:      Theme.font
                            font.pixelSize:   72
                            font.bold:        true

                            SystemClock {
                                id: lockClock
                                precision: SystemClock.Seconds
                            }

                            text: {
                                const h = lockClock.hours.toString().padStart(2, '0')
                                const m = lockClock.minutes.toString().padStart(2, '0')
                                return h + ":" + m
                            }
                        }

                        // Date
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            color:            Theme.subtext
                            font.family:      Theme.font
                            font.pixelSize:   Theme.fontSizeL
                            text:             new Date().toLocaleDateString(Qt.locale(), "dddd, MMMM d")

                            Timer {
                                interval: 60000; running: true; repeat: true
                                onTriggered: parent.text = new Date().toLocaleDateString(Qt.locale(), "dddd, MMMM d")
                            }
                        }

                        // Password field
                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: 12
                            width:  260
                            height: 42
                            color:  Theme.surface
                            radius: Theme.radius
                            border.color: pwField.activeFocus ? Theme.accent : Theme.overlay
                            border.width: 1

                            Behavior on border.color { ColorAnimation { duration: 100 } }

                            TextInput {
                                id:               pwField
                                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                verticalAlignment: TextInput.AlignVCenter
                                color:             Theme.text
                                font.family:       Theme.font
                                font.pixelSize:    Theme.fontSizeM
                                echoMode:          TextInput.Password
                                focus:             true

                                Text {
                                    anchors.fill:      parent
                                    verticalAlignment: Text.AlignVCenter
                                    text:              "Password"
                                    color:             Theme.subtext
                                    font:              parent.font
                                    visible:           parent.text.length === 0
                                    enabled:           false
                                }

                                Keys.onReturnPressed: {
                                    authStatus.text = ""
                                    pamAuth.start()
                                }
                            }
                        }

                        Text {
                            id:               authStatus
                            Layout.alignment: Qt.AlignHCenter
                            color:            Theme.red
                            font.family:      Theme.font
                            font.pixelSize:   Theme.fontSizeS
                            visible:          text.length > 0
                        }
                    }

                    PamContext {
                        id: pamAuth
                        config: "login"

                        onResponseRequiredChanged: {
                            if (responseRequired)
                                pamAuth.respond(pwField.text)
                        }

                        onCompleted: result => {
                            if (result === PamResult.Success) {
                                lock.locked     = false
                                pwField.text    = ""
                                authStatus.text = ""
                            } else {
                                authStatus.text = "Incorrect password"
                                pwField.text    = ""
                                wrongTimer.start()
                            }
                        }
                    }

                    Timer {
                        id:       wrongTimer
                        interval: 2500
                        onTriggered: authStatus.text = ""
                    }
                }
            }
        }
    }
}
