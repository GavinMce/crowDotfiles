import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../config"

PanelWindow {
    id: root

    anchors.right: true
    anchors.top: true
    anchors.bottom: true
    exclusiveZone: 0
    width: 420
    visible: false
    color: "transparent"

    property bool isOpen: false

    function toggle() {
        if (isOpen) {
            isOpen = false
            panel.x = panel.width
            closeDelay.start()
        } else {
            panel.x = panel.width
            visible = true
            refresh()
            panel.x = 0
            isOpen = true
        }
    }

    Timer {
        id: closeDelay
        interval: Theme.animSlow + 30
        onTriggered: root.visible = false
    }

    // ── Models ────────────────────────────────────────────────────────────────
    ListModel { id: sinkModel }
    ListModel { id: wifiModel }

    // ── Debounce timers ───────────────────────────────────────────────────────
    Timer {
        id: volDebounce
        interval: 80
        onTriggered: setVolProc.running = true
    }
    Timer {
        id: briDebounce
        interval: 80
        onTriggered: setBriProc.running = true
    }

    // ── Processes ─────────────────────────────────────────────────────────────
    Process {
        id: volRefresh
        command: ["pamixer", "--get-volume"]
        stdout: SplitParser {
            onRead: data => volSlider.value = parseInt(data) || 0
        }
    }
    Process {
        id: muteRefresh
        command: ["pamixer", "--get-mute"]
        stdout: SplitParser {
            onRead: data => muteIcon.muted = (data.trim() === "true")
        }
    }
    Process {
        id: muteProc
        command: ["pamixer", "-t"]
        onRunningChanged: if (!running) muteRefresh.running = true
    }
    Process {
        id: setVolProc
        command: ["pamixer", "--set-volume", Math.round(volSlider.value).toString()]
    }
    Process {
        id: sinkRefresh
        command: ["/home/arbadmin/.config/quickshell/scripts/list-sinks.sh"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length === 3)
                    sinkModel.append({ id: p[0], name: p[1], isDefault: p[2] === "true" })
            }
        }
    }
    Process {
        id: setDefaultProc
        property string sinkId: ""
        command: ["wpctl", "set-default", sinkId]
        onRunningChanged: {
            if (!running) {
                sinkModel.clear()
                sinkRefresh.running = true
            }
        }
    }
    Process {
        id: briRefresh
        command: ["bash", "-c", "v=$(brightnessctl g); m=$(brightnessctl m); echo $((v * 100 / m))"]
        stdout: SplitParser {
            onRead: data => briSlider.value = parseInt(data) || 0
        }
    }
    Process {
        id: setBriProc
        command: ["brightnessctl", "s", Math.round(briSlider.value) + "%"]
    }
    Process {
        id: activeConnRefresh
        command: ["bash", "-c", "nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | grep -Ev 'loopback|tun|bridge' | head -3 | cut -d: -f1 | tr '\\n' ' '"]
        stdout: SplitParser {
            onRead: data => activeConnLabel.text = data.trim() || "None"
        }
    }
    Process {
        id: refreshNet
        command: ["/home/arbadmin/.config/quickshell/scripts/list-wifi.sh"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length === 4)
                    wifiModel.append({ ssid: p[0], signal: parseInt(p[1]) || 0, security: p[2], inUse: p[3] === "true" })
            }
        }
    }
    Process {
        id: wifiOn
        command: ["nmcli", "radio", "wifi", "on"]
    }
    Process {
        id: wifiOff
        command: ["nmcli", "radio", "wifi", "off"]
    }
    Process {
        id: wifiConnect
        property string ssidName: ""
        command: ["nmcli", "device", "wifi", "connect", ssidName]
        onRunningChanged: {
            if (!running) {
                wifiModel.clear()
                refreshNet.running = true
                activeConnRefresh.running = true
            }
        }
    }
    Process {
        id: wifiDisconnect
        property string ssidName: ""
        command: ["nmcli", "connection", "down", ssidName]
        onRunningChanged: {
            if (!running) {
                wifiModel.clear()
                refreshNet.running = true
                activeConnRefresh.running = true
            }
        }
    }
    Process {
        id: lockProc
        command: ["qs", "ipc", "call", "lock", "handle"]
    }
    Process {
        id: suspendProc
        command: ["systemctl", "suspend"]
    }
    Process {
        id: rebootProc
        command: ["systemctl", "reboot"]
    }
    Process {
        id: shutdownProc
        command: ["systemctl", "poweroff"]
    }

    function refresh() {
        volRefresh.running = true
        muteRefresh.running = true
        briRefresh.running = true
        sinkModel.clear()
        sinkRefresh.running = true
        wifiModel.clear()
        refreshNet.running = true
        activeConnRefresh.running = true
    }

    // ── Inline components ─────────────────────────────────────────────────────

    component WSlider: Item {
        id: sl
        property real  value:     50
        property real  from:      0
        property real  to:        100
        property color fillColor: Theme.accent
        implicitHeight: 22

        readonly property real _ratio: Math.max(0, Math.min(1, (value - from) / Math.max(1, to - from)))

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Theme.overlay
            Rectangle {
                width: sl._ratio * parent.width
                height: parent.height
                radius: parent.radius
                color: sl.fillColor
            }
        }

        Rectangle {
            x: sl._ratio * (sl.width - width)
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 9
            color: sl.fillColor
            Rectangle {
                anchors.centerIn: parent
                width: 7
                height: 7
                radius: 4
                color: Theme.bg
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed:         sl._setFromX(mouseX)
            onPositionChanged: if (pressed) sl._setFromX(mouseX)
        }

        function _setFromX(mx) {
            value = from + Math.max(0, Math.min(1, mx / width)) * (to - from)
        }
    }

    component SLabel: Text {
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: Theme.fontSizeS
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.0
    }

    component Btn: Rectangle {
        id: bt
        property string label:  ""
        property bool   danger: false
        signal clicked()
        implicitWidth:  btTxt.implicitWidth + 20
        implicitHeight: 32
        radius: Theme.radius
        color: {
            if (danger)
                return btMa.containsMouse ? Theme.red : Qt.rgba(Theme.red.r, Theme.red.g, Theme.red.b, 0.22)
            return btMa.containsMouse ? Theme.overlay : Theme.surface
        }
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
        Text {
            id: btTxt
            anchors.centerIn: parent
            text: bt.label
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeS
        }
        MouseArea {
            id: btMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape:  Qt.PointingHandCursor
            onClicked:    bt.clicked()
        }
    }

    // ── Main panel ────────────────────────────────────────────────────────────
    Rectangle {
        id: panel
        property int tab: 0
        width:  root.width
        height: root.height
        color:  Theme.bg
        Behavior on x {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.padding
            spacing: 0

            // Header
            RowLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: 14

                Text {
                    text: "Settings"
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSizeL
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: closeMa.containsMouse ? Theme.overlay : Theme.surface
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSizeM
                    }
                    MouseArea {
                        id: closeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape:  Qt.PointingHandCursor
                        onClicked:    root.toggle()
                    }
                }
            }

            // Tab bar
            RowLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: 14
                spacing: 4

                Repeater {
                    model: ["󰕾  Audio", "󰃟  Display", "󰤨  Network", "󰐥  Power"]
                    delegate: Rectangle {
                        implicitWidth:  tabTxt.implicitWidth + 18
                        implicitHeight: 30
                        radius: 8
                        color: panel.tab === index ? Theme.accent
                             : (tabMa.containsMouse ? Theme.surface : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            id: tabTxt
                            anchors.centerIn: parent
                            text: modelData
                            color: panel.tab === index ? Theme.bg : Theme.text
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeS
                        }
                        MouseArea {
                            id: tabMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape:  Qt.PointingHandCursor
                            onClicked:    panel.tab = index
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.overlay
                Layout.bottomMargin: 16
            }

            // Tab pages
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: panel.tab

                // ── Audio ─────────────────────────────────────────────────
                ColumnLayout {
                    spacing: 14

                    SLabel { text: "Volume" }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            id: muteIcon
                            property bool muted: false
                            text:  muted ? "󰝟" : (volSlider.value < 30 ? "󰕿" : "󰕾")
                            color: muted ? Theme.overlay : Theme.accent
                            font.family: Theme.font
                            font.pixelSize: 18
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape:  Qt.PointingHandCursor
                                onClicked:    muteProc.running = true
                            }
                        }

                        WSlider {
                            id: volSlider
                            Layout.fillWidth: true
                            fillColor: Theme.accent
                            onValueChanged: volDebounce.restart()
                        }

                        Text {
                            text: Math.round(volSlider.value) + "%"
                            color: Theme.subtext
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeS
                            width: 32
                        }
                    }

                    SLabel { text: "Output Device" }

                    ListView {
                        id: sinkList
                        Layout.fillWidth: true
                        height: Math.min(contentHeight, 220)
                        model: sinkModel
                        clip: true
                        spacing: 4

                        delegate: Rectangle {
                            width: sinkList.width
                            height: 40
                            radius: Theme.radius
                            color: model.isDefault
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                                : (sinkMa.containsMouse ? Theme.surface : "transparent")
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8
                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: model.isDefault ? Theme.accent : Theme.overlay
                                }
                                Text {
                                    text: model.name
                                    color: model.isDefault ? Theme.accent : Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSizeS
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: sinkMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape:  Qt.PointingHandCursor
                                onClicked: {
                                    setDefaultProc.sinkId = model.id
                                    setDefaultProc.running = true
                                    for (let i = 0; i < sinkModel.count; i++)
                                        sinkModel.setProperty(i, "isDefault", i === index)
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // ── Display ───────────────────────────────────────────────
                ColumnLayout {
                    spacing: 14

                    SLabel { text: "Brightness" }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            text: "󰃟"
                            color: Theme.yellow
                            font.family: Theme.font
                            font.pixelSize: 18
                        }

                        WSlider {
                            id: briSlider
                            Layout.fillWidth: true
                            value: 80
                            fillColor: Theme.yellow
                            onValueChanged: briDebounce.restart()
                        }

                        Text {
                            text: Math.round(briSlider.value) + "%"
                            color: Theme.subtext
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeS
                            width: 32
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // ── Network ───────────────────────────────────────────────
                ColumnLayout {
                    spacing: 14

                    SLabel { text: "Active Connection" }

                    Text {
                        id: activeConnLabel
                        text: "..."
                        color: Theme.green
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSizeM
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        SLabel { text: "WiFi" }
                        Item { Layout.fillWidth: true }
                        RowLayout {
                            spacing: 6
                            Btn {
                                label: "On"
                                onClicked: wifiOn.running = true
                            }
                            Btn {
                                label: "Off"
                                onClicked: wifiOff.running = true
                            }
                            Btn {
                                label: "󰑐  Scan"
                                onClicked: {
                                    wifiModel.clear()
                                    refreshNet.running = true
                                }
                            }
                        }
                    }

                    ListView {
                        id: netList
                        Layout.fillWidth: true
                        height: Math.min(contentHeight, 310)
                        model: wifiModel
                        clip: true
                        spacing: 4

                        delegate: Rectangle {
                            width: netList.width
                            height: 46
                            radius: Theme.radius
                            color: model.inUse
                                ? Qt.rgba(Theme.green.r, Theme.green.g, Theme.green.b, 0.10)
                                : (netMa.containsMouse ? Theme.surface : "transparent")
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Text {
                                    text: {
                                        const s = model.signal
                                        return s >= 75 ? "󰤨" : s >= 50 ? "󰤥" : s >= 25 ? "󰤢" : "󰤟"
                                    }
                                    color: model.inUse ? Theme.green : Theme.subtext
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSizeM
                                }

                                Text {
                                    text: model.ssid
                                    color: model.inUse ? Theme.green : Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSizeM
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                Rectangle {
                                    visible: model.security !== "Open"
                                    color: Theme.overlay
                                    radius: 4
                                    implicitWidth: 22
                                    implicitHeight: 18
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰌾"
                                        color: Theme.subtext
                                        font.family: Theme.font
                                        font.pixelSize: Theme.fontSizeS
                                    }
                                }

                                Btn {
                                    label: model.inUse ? "Disconnect" : "Connect"
                                    danger: model.inUse
                                    onClicked: {
                                        if (model.inUse) {
                                            wifiDisconnect.ssidName = model.ssid
                                            wifiDisconnect.running = true
                                        } else {
                                            wifiConnect.ssidName = model.ssid
                                            wifiConnect.running = true
                                        }
                                    }
                                }
                            }

                            MouseArea {
                                id: netMa
                                anchors.fill: parent
                                hoverEnabled: true
                                z: -1
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // ── Power ─────────────────────────────────────────────────
                ColumnLayout {
                    spacing: 12

                    SLabel { text: "Session" }

                    GridLayout {
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8
                        Layout.fillWidth: true

                        Btn {
                            label: "󰌾  Lock"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            onClicked: lockProc.running = true
                        }
                        Btn {
                            label: "󰤄  Suspend"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            onClicked: suspendProc.running = true
                        }
                        Btn {
                            label: "󰑓  Reboot"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            onClicked: rebootProc.running = true
                        }
                        Btn {
                            label: "󰐥  Shutdown"
                            danger: true
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            onClicked: shutdownProc.running = true
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }
}
