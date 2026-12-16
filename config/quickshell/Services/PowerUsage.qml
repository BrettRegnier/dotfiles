import Quickshell
import Quickshell.Io
import QtQuick

Rectangle {
    id: root
    required property var battery
    implicitHeight: parent.height
    width: label.implicitWidth + 20
    radius: 5
    color: "#0dffffff"

    property real hardwareWatts: -1
    property real platformWatts: -1
    property bool platformRestricted: false
    property var previousEnergy: null
    readonly property real watts: platformWatts >= 0 ? platformWatts
        : battery.externalPowerConnected ? -1
        : hardwareWatts > 0 ? hardwareWatts
        : battery.hasMeasuredRate ? Math.abs(battery.measuredRate)
        : Math.abs(battery.netRate) > 0 ? Math.abs(battery.netRate)
        : hardwareWatts

    Process {
        id: platformCheck
        // PSYS measures the platform, unlike CPU-package-only RAPL counters.
        command: ["sh", "-c", "restricted=0; for zone in /sys/class/powercap/*; do [ -r \"$zone/name\" ] || continue; IFS= read -r name < \"$zone/name\"; [ \"$name\" = psys ] || continue; if [ ! -r \"$zone/energy_uj\" ]; then restricted=1; continue; fi; IFS= read -r energy < \"$zone/energy_uj\" || continue; IFS= read -r maximum < \"$zone/max_energy_range_uj\" || continue; printf '%s %s %s\\n' \"$zone\" \"$energy\" \"$maximum\"; exit; done; if [ \"$restricted\" = 1 ]; then printf restricted; else printf unavailable; fi"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split(/\s+/)
                root.platformRestricted = fields[0] === "restricted"
                if (fields.length !== 3 || !isFinite(Number(fields[1])) || !isFinite(Number(fields[2]))) {
                    root.platformWatts = -1
                    root.previousEnergy = null
                    return
                }
                const sample = { zone: fields[0], energy: Number(fields[1]), time: Date.now() }
                const previous = root.previousEnergy
                if (previous && previous.zone === sample.zone && sample.time > previous.time) {
                    let delta = sample.energy - previous.energy
                    if (delta < 0) delta += Number(fields[2])
                    root.platformWatts = delta >= 0 ? delta / (sample.time - previous.time) / 1000 : -1
                }
                root.previousEnergy = sample
            }
        }
    }

    Process {
        id: powerCheck
        // power_now is in microwatts; current_now/voltage_now use microamps/microvolts.
        // Read every present system battery, including multi-battery laptops.
        command: ["sh", "-c", "for supply in /sys/class/power_supply/*; do [ -r \"$supply/type\" ] || continue; IFS= read -r type < \"$supply/type\"; [ \"$type\" = Battery ] || continue; if [ -r \"$supply/scope\" ]; then IFS= read -r scope < \"$supply/scope\"; [ \"$scope\" = Device ] && continue; fi; if [ -r \"$supply/present\" ]; then IFS= read -r present < \"$supply/present\"; [ \"$present\" = 0 ] && continue; fi; if [ -r \"$supply/power_now\" ]; then IFS= read -r power < \"$supply/power_now\"; printf 'power %s\\n' \"$power\"; elif [ -r \"$supply/current_now\" ] && [ -r \"$supply/voltage_now\" ]; then IFS= read -r current < \"$supply/current_now\"; IFS= read -r voltage < \"$supply/voltage_now\"; printf 'current %s %s\\n' \"$current\" \"$voltage\"; else printf 'unknown\\n'; fi; done"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let total = 0
                let valid = false
                for (const line of text.trim().split("\n")) {
                    const fields = line.trim().split(/\s+/)
                    let watts = NaN
                    if (fields[0] === "power" && fields.length === 2)
                        watts = Math.abs(Number(fields[1])) / 1000000
                    else if (fields[0] === "current" && fields.length === 3)
                        watts = Math.abs(Number(fields[1]) * Number(fields[2])) / 1000000000000
                    if (!isFinite(watts)) {
                        root.hardwareWatts = -1
                        return
                    }
                    total += watts
                    valid = true
                }
                root.hardwareWatts = valid ? total : -1
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            if (!powerCheck.running) powerCheck.running = true
            if (!platformCheck.running) platformCheck.running = true
        }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: "\uf0e7 \u202f" + (root.watts >= 0 ? root.watts.toFixed(1) + " W" : "— W")
        color: "#f9e2af"
        font.family: "JetBrainsMono Nerd Font"
    }

    HoverHandler {
        id: hover
    }

    PopupWindow {
        anchor.item: root
        anchor.rect.y: root.height + 10
        anchor.rect.x: (root.width - width) / 2
        visible: root.visible && hover.hovered
        implicitWidth: description.implicitWidth + 32
        implicitHeight: description.implicitHeight + 24
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: "#EB12121C"
            border.color: "#45475a"

            Text {
                id: description
                anchors.centerIn: parent
                text: root.platformWatts >= 0 ? "System power · platform sensor (PSYS)"
                    : root.watts >= 0 ? "System power · estimated from battery draw"
                    : root.platformRestricted ? "System power sensor requires read permission"
                    : "System power unavailable\nNo readable platform-wide sensor"
                font.family: label.font.family
                font.pixelSize: 12
                color: "#cdd6f4"
                lineHeight: 1.4
            }
        }
    }
}
