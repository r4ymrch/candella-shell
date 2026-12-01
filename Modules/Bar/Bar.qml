import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Modules.Bar.Widgets

PanelWindow {
    id: root

    // Configuration
    readonly property int barHeight: 34
    readonly property int barPadding: 6
    readonly property int itemSpacing: 2
    readonly property real barOpacity: 0.0

    property bool showBar: false

    WlrLayershell.namespace: "candella-bar"
    WlrLayershell.layer: WlrLayer.Top

    exclusiveZone: root.barHeight
    implicitHeight: root.barHeight

    anchors {
        top: true
        left: true
        right: true
    }

    visible: root.showBar
    color: "transparent"

    Rectangle {
        id: container
        anchors.fill: parent
        
        transform: Translate {
            y: root.showBar ? 0 : -root.barHeight

            Behavior on y {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }
        }

        color: {
            if (root.barOpacity <= 0.0) return "transparent"
            return Qt.alpha(Theme.mSurface, root.barOpacity)
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: root.barPadding
            spacing: root.itemSpacing

            Menu {}

            Item {
                Layout.fillWidth: true
            }

            SystemTray {}
            Weather {}
            Battery {}
            Network {}
            Spotlight {}
            MediaPlayer {}
            ControlCenter {}
            Clock {}
        }
    }

    Component.onCompleted: {
        root.showBar = true
    }
}
