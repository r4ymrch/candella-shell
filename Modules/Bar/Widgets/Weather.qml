import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services

Rectangle {
    id: root

    // Configuration
    readonly property int iconSize: 22
    readonly property int padding: 12
    readonly property int roundness: 12

    implicitWidth: content.implicitWidth + (root.padding * 2)
    Layout.fillHeight: true

    radius: root.roundness
    scale: tapHandler.pressed ? 0.95 : 1.0

    color: {
        if (hoverHandler.hovered) return Qt.alpha(Theme.mOnSurface, 0.085);
        return "transparent";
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

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 6
        opacity: WeatherService.isLoading ? 0.5 : 1.0

        Behavior on opacity {
            NumberAnimation { 
                duration: 200 
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: WeatherService.currentIcon
            color: Theme.mOnSurface

            font {
                family: Settings.fontIcon
                pixelSize: root.iconSize
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: WeatherService.temperatureText + "F"
            color: Theme.mOnSurface

            font {
                family: Settings.fontMain
                pixelSize: Settings.fontSize
                weight: Settings.fontWeight
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.ReleaseWithinBounds
    }
}
