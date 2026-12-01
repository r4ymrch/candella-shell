import QtQuick
import QtQuick.Layouts
import qs.Commons

Rectangle {
    id: root

    // Configuration
    readonly property int iconSize: 15
    readonly property int padding: 12
    readonly property int roundness: 12

    implicitWidth: content.implicitWidth + (root.padding * 2)
    Layout.fillHeight: true

    radius: root.roundness
    scale: tapHandler.pressed ? 0.9 : 1.0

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

        Text {
            text: ""
            color: Theme.mOnSurface

            font {
                family: Settings.fontIcon
                pixelSize: root.iconSize
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        acceptedButtons: Qt.AllButtons
        gesturePolicy: TapHandler.ReleaseWithinBounds
    }
}
