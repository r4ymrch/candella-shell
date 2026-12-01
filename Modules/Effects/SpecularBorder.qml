import QtQuick

Item {
    id: root
    anchors.fill: parent

    property real radius: 12
    property real borderWidth: 1.5
    property real topLeftAlpha: 0.35
    property real bottomRightAlpha: 0.35
    property real minRimAlpha: 0.05
    property color rimColor: "#ffffff"

    ShaderEffect {
        property size cardSize: Qt.size(root.width, root.height)
        property real radius: root.radius
        property real borderWidth: root.borderWidth
        property real topLeftAlpha: root.topLeftAlpha
        property real bottomRightAlpha: root.bottomRightAlpha
        property real minRimAlpha: root.minRimAlpha
        property color rimColor: root.rimColor
        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("../../Shaders/qsb/specular_border.frag.qsb")
    }
}
