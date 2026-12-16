import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

Rectangle {
    id: root
    implicitHeight: parent.height
    width: inside_text.width + 20
    radius: 5
    color: "#0dffffff"
    visible: {
        const bat = UPower.displayDevice
        return bat && bat.isLaptopBattery
    }

    function formatDuration(seconds) {
        const minutes = Math.max(1, Math.ceil(seconds / 60))
        const hours = Math.floor(minutes / 60)
        return hours > 0 ? hours + "h " + (minutes % 60) + "m" : minutes + "m"
    }

    // UPower's onBattery flag can be true even with a charger connected.
    // Check the kernel's external power supplies independently.
    property bool externalPowerConnected: !UPower.onBattery
    property var energySamples: []
    property real measuredRate: 0
    property bool hasMeasuredRate: false

    // Some firmware reports "charging" and 0 W even while energy falls.
    // Use a rolling minute of energy readings to establish the actual trend.
    function sampleEnergy() {
        const bat = UPower.displayDevice
        if (!bat.ready || !bat.isLaptopBattery)
            return
        const now = Date.now()
        const samples = energySamples.filter(sample => now - sample.time <= 60000)
        samples.push({ time: now, energy: bat.energy })
        energySamples = samples
        const elapsed = now - samples[0].time
        hasMeasuredRate = elapsed >= 20000
        measuredRate = hasMeasuredRate
            ? (bat.energy - samples[0].energy) * 3600000 / elapsed : 0
    }

    onExternalPowerConnectedChanged: {
        energySamples = []
        hasMeasuredRate = false
        measuredRate = 0
    }

    readonly property real netRate: hasMeasuredRate ? measuredRate : UPower.displayDevice.changeRate

    Process {
        id: chargerCheck
        command: ["sh", "-c", "found=0; for supply in /sys/class/power_supply/*; do [ -r \"$supply/online\" ] || continue; IFS= read -r type < \"$supply/type\"; [ \"$type\" = Battery ] && continue; found=1; IFS= read -r online < \"$supply/online\"; if [ \"$online\" = 1 ]; then printf connected; exit; fi; done; if [ \"$found\" = 1 ]; then printf disconnected; else printf unknown; fi"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.externalPowerConnected = text === "connected"
                    || (text !== "disconnected" && !UPower.onBattery)
            }
        }
    }

    Timer {
        interval: 5000
        running: root.visible
        repeat: true
        onTriggered: {
            if (!chargerCheck.running) chargerCheck.running = true
            root.sampleEnergy()
        }
    }

    readonly property string tooltipText: {
        const bat = UPower.displayDevice
        if (!bat || !bat.isLaptopBattery)
            return "No battery"
        if (pluggedInDischarging)
            return "Plugged in — battery draining"
                + (netRate < -0.1 ? "\nNet drain: " + (-netRate).toFixed(1) + " W" : "")
                + (bat.timeToEmpty > 0 ? "\n" + formatDuration(bat.timeToEmpty) + " remaining"
                    : netRate < -0.1 ? "\nAbout " + formatDuration(bat.energy / -netRate * 3600) + " remaining" : "")
        if (bat.state === UPowerDeviceState.Charging) {
            if (bat.timeToFull > 0)
                return "Full in " + formatDuration(bat.timeToFull)
            if (hasMeasuredRate && measuredRate > 0.1)
                return "Full in about " + formatDuration((bat.energyCapacity - bat.energy) / measuredRate * 3600)
            if (hasMeasuredRate)
                return "Plugged in — no net charge gain"
            return "Plugged in — measuring charge rate…"
        }
        if (bat.state === UPowerDeviceState.Discharging)
            return "Discharging"
                + (bat.timeToEmpty > 0 ? "\n" + formatDuration(bat.timeToEmpty) + " remaining" : "")
        if (bat.state === UPowerDeviceState.FullyCharged)
            return "Fully charged"
        return externalPowerConnected ? "Plugged in — not charging" : "On battery"
    }

    readonly property bool pluggedInDischarging: externalPowerConnected
        && (UPower.displayDevice.state === UPowerDeviceState.Discharging
            || netRate < -0.1)
    readonly property color statusColor: pluggedInDischarging ? "#f9e2af" : "#a6e3a1"

    HoverHandler {
        id: hover
    }

    PopupWindow {
        anchor.item: root
        anchor.rect.y: root.height + 10
        anchor.rect.x: (root.width - width) / 2
        visible: root.visible && hover.hovered
        implicitWidth: Math.max(260, tooltipLabel.implicitWidth + 40)
        implicitHeight: tooltipContent.implicitHeight + 36
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: "#EB12121C"
            border.color: "#45475a"

            Column {
                id: tooltipContent
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    margins: 20
                }
                spacing: 14

                Item {
                    width: parent.width
                    height: 36

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 10
                        color: Qt.rgba(root.statusColor.r, root.statusColor.g, root.statusColor.b, 0.12)

                        Text {
                            anchors.centerIn: parent
                            text: UPower.displayDevice.state === UPowerDeviceState.Charging ? "\uf0e7" : "\uf241"
                            font.family: inside_text.font.family
                            font.pixelSize: 18
                            color: root.statusColor
                        }
                    }

                    Text {
                        x: 48
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Battery"
                        font.family: inside_text.font.family
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: "#cdd6f4"
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: Math.round(UPower.displayDevice.percentage * 100) + "%"
                        font.family: inside_text.font.family
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                        color: root.statusColor
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 5
                    radius: 3
                    color: "#313244"

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, UPower.displayDevice.percentage))
                        height: parent.height
                        radius: parent.radius
                        color: root.statusColor
                    }
                }

                Text {
                    id: tooltipLabel
                    text: root.tooltipText
                    color: root.pluggedInDischarging ? root.statusColor : "#a6adc8"
                    font.family: inside_text.font.family
                    font.pixelSize: 12
                    lineHeight: 1.4
                }
            }
        }
    }

    Text {
        id: inside_text
        anchors.centerIn: parent
        color: root.statusColor
        font: "JetBrainsMono Nerd Font" 

        text: {
            const bat = UPower.displayDevice
            if (!bat || !bat.isLaptopBattery)
                return "No battery"
            return "\uf241 \u202F" + Math.round(bat.percentage * 100) + "%"
                + (root.pluggedInDischarging ? " (draining)"
                    : bat.state === UPowerDeviceState.Charging ? " (charging)" : "")
        }
    }
}
