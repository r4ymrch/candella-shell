import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.Commons
import qs.Services

Rectangle {
    id: root

    // Configuration
    readonly property int discSize: 18
    readonly property int padding: 12
    readonly property int roundness: 12
    readonly property int maxCapsuleWidth: 260

    visible: MediaService.hasPlayer

    implicitWidth: Math.min(content.implicitWidth + (root.padding * 2), root.maxCapsuleWidth)
    Layout.fillHeight: true

    radius: root.roundness
    scale: tapHandler.pressed ? 0.9 : 1.0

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
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        spacing: 8

        Item {
            id: discContainer
            Layout.preferredWidth: root.discSize
            Layout.preferredHeight: root.discSize
            Layout.alignment: Qt.AlignVCenter

            NumberAnimation on rotation {
                from: 0
                to: 360
                duration: 9000
                loops: Animation.Infinite
                running: true
                paused: !MediaService.isPlaying
            }

            // Placeholder cover art
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Qt.alpha(Theme.mOnSurface, 0.12)
                visible: albumArt.status !== Image.Ready

                Text {
                    anchors.centerIn: parent
                    text: "♫"
                    color: Theme.mOnSurface
                    font.pixelSize: 11
                }
            }

            Rectangle {
                id: circleMask
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }

            Image {
                id: albumArt
                anchors.fill: parent
                source: MediaService.trackArtUrl
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: circleMask
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Theme.mOnSurface, 0.2)
            }
        }

        Text {
            id: titleText
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: MediaService.trackTitle
            color: Theme.mOnSurface
            font.pixelSize: 12
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: (eventPoint, button) => {
            if (button === Qt.LeftButton || button === Qt.RightButton) {
                MediaService.togglePlaying();
            }
        }
    }

    WheelHandler {
        onWheel: (event) => {
            if (event.angleDelta.y < 0) {
                MediaService.next();
            } else if (event.angleDelta.y > 0) {
                MediaService.previous();
            }
        }
    }
}
