import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.Commons

Rectangle {
    id: root

    // Configuration
    readonly property int iconSize: 24
    readonly property int padding: 8
    readonly property int roundness: 12
    readonly property int gap: 10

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
        
        Image {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.iconSize
            Layout.preferredHeight: root.iconSize

            source: Qt.resolvedUrl("../../../Assets/Icons/toggle_switch.svg")
            sourceSize: Qt.size(root.iconSize, root.iconSize)

            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: Theme.mOnSurface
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
