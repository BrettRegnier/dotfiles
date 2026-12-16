import QtQuick
import qs.Services

Rectangle {
    color: "#00000000"

    readonly property var margin: 10
    SysTray {
        id: sys_tray
        anchors.right: parent.right
    }

    Battery {
        id: battery_widget
        anchors.right: sys_tray.left 
        anchors.rightMargin: margin
    }

    PowerUsage {
        id: power_usage
        battery: battery_widget
        anchors.right: battery_widget.visible ? battery_widget.left : sys_tray.left
        anchors.rightMargin: margin
    }

    Network {
        id: network
        anchors.right: power_usage.left
        anchors.rightMargin: margin
    }

    Sound {
        id: sound
        anchors.right: network.left 
        anchors.rightMargin: margin
    }
}
