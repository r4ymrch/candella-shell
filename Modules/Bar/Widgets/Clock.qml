import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons

Rectangle {
    id: root

    // Configuration
    readonly property int padding: 8
    readonly property int roundness: 12
    readonly property int gap: 10

    implicitWidth: content.implicitWidth + (root.padding * 2)
    Layout.fillHeight: true

    radius: root.roundness
    scale: tapHandler.pressed ? 0.95 : 1.0

    color: {
        if (hoverHandler.hovered) return Qt.alpha(Theme.mOnSurface, 0.085)
        return "transparent"
    }

    Behavior on color {
        ColorAnimation {
            duration: 350
            easing.type: Easing.OutCubic
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: root.gap

        Text {
            text: Qt.formatDateTime(clock.date, "ddd MMM dd")
            color: Theme.mOnSurface

            font {
                family: Settings.fontMain
                pixelSize: Settings.fontSize
                weight: Settings.fontWeight
            }
        }

        Text {
            text: Qt.formatDateTime(clock.date, "hh:mm AP")
            color: Theme.mOnSurface

            font {
                family: Settings.fontMain
                pixelSize: Settings.fontSize
                weight: Settings.fontWeight
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        acceptedButtons: Qt.AllButtons
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: Quickshell.execDetached(["qs", "ipc", "call", "calendar", "toggle"])
    }
}
