import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Components
import qs.Modules.Animations

PanelWindow {
    id: root

    property int panelWidth: 320
    property int panelHeight: 360
    property int topMargin: 34
    property int rightMargin: 10
    property bool isBottomBar: false
    property bool shown: false

    visible: false
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "candella-calendar-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors { top: true; bottom: true; left: true; right: true }

    PopupAnimation {
        id: popupAnim
        target: calendarCard
        isBottomBar: root.isBottomBar
        topGap: 6
        onCloseFinished: if (!root.shown) root.visible = false
    }

    IpcHandler {
        target: "calendar"
        function open(): void { root.open() }
        function close(): void { root.close() }
        function toggle(): void { root.shown ? root.close() : root.open() }
    }

    function open(): void {
        calendarCard.resetToToday();
        visible = true;
        shown = true;
        keyHandler.forceActiveFocus();
        popupAnim.playOpen();
    }

    function close(): void {
        if (!shown) return;
        shown = false;
        popupAnim.playClose();
    }

    FocusScope {
        id: keyHandler
        anchors.fill: parent
        focus: root.shown
        Keys.onEscapePressed: root.close()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: root.close()
        }

        Item {
            width: root.panelWidth
            height: root.panelHeight + popupAnim.topGap
            anchors {
                top: parent.top
                right: parent.right
                topMargin: root.topMargin
                rightMargin: root.rightMargin
            }

            CalendarView {
                id: calendarCard
                width: root.panelWidth
                height: root.panelHeight
                opacity: 0.0
                transformOrigin: Item.TopRight

                MouseArea {
                    anchors.fill: parent
                    z: -1
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                }
            }
        }
    }
}
