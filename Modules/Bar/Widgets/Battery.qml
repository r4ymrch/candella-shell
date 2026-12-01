import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services

Rectangle {
    id: root

    // Configuration
    readonly property int padding: 12
    readonly property int roundness: 12

    readonly property color statusColor: {
        if (BatteryService.isCharging || BatteryService.isFull) return "#30d158"
        if (BatteryService.isCritical) return Theme.mError
        if (BatteryService.isLow) return "#ffd60a"
        return Theme.mOnSurface
    }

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

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: BatteryService.percentText
            color: Theme.mOnSurface

            font {
                family: Settings.fontMain
                pixelSize: Settings.fontSize
                weight: Settings.fontWeight
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            Rectangle {
                width: 24
                height: 14
                radius: 4
                color: Qt.alpha(Theme.mOnSurface, 0.125)

                border {
                    width: 1
                    color: Qt.alpha(Theme.mOnSurface, 0.6)
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                        margins: 2
                    }

                    radius: 3
                    width: BatteryService.percent > 0 ? Math.max(2, 20 * BatteryService.percent) : 0
                    color: root.statusColor

                    Behavior on color {
                        ColorAnimation {
                            duration: 350
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: BatteryService.isCharging
                    text: "󱐋"
                    color: Theme.mOnSurface

                    font {
                        family: Settings.fontIcon
                        pixelSize: 11
                    }
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                width: 2
                height: 6
                radius: 1
                color: Qt.alpha(Theme.mOnSurface, 0.6)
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
