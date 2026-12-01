import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import Quickshell.Widgets
import qs.Commons
import qs.Modules.Animations
import qs.Modules.Effects
import qs.Services

RowLayout {
    id: root

    // Configuration
    readonly property int iconSize: 15
    readonly property int padding: 12
    readonly property int roundness: 12
    readonly property int topGap: 6
    readonly property int menuWidth: 260

    // Popup & anchor layout state
    property Item activeCapsule: null
    property bool popupMapped: false
    property bool popupVisible: false
    property bool pendingOpen: false
    property real anchorCenterX: 8

    readonly property bool isBottomBar: {
        const win = root.QsWindow.window;
        if (!win) return false;
        return (win.anchors?.bottom ?? false) && !(win.anchors?.top ?? true);
    }

    readonly property real barLeftX: {
        const win = root.QsWindow.window;
        if (!win) return 0;
        const screenW = win.screen?.width ?? 1920;
        if (win.anchors?.left ?? false) return win.margins?.left ?? 0;
        if (win.anchors?.right ?? false) return screenW - win.width - (win.margins?.right ?? 0);
        return Math.round((screenW - win.width) / 2);
    }

    readonly property real barClearance: {
        const win = root.QsWindow.window;
        if (!win) return 0;
        return root.isBottomBar ? ((win.margins?.bottom ?? 0) + win.height) : ((win.margins?.top ?? 0) + win.height);
    }

    function findCapsule(item) {
        if (!item) return null;
        for (let i = 0; i < trayRepeater.count; i++) {
            const delegateItem = trayRepeater.itemAt(i);
            if (delegateItem && delegateItem.modelData === item) {
                return delegateItem;
            }
        }
        return null;
    }

    function updateAnchorX(capsuleItem) {
        if (!capsuleItem) return;
        const pos = capsuleItem.mapToItem(null, capsuleItem.width / 2, 0);
        root.anchorCenterX = root.barLeftX + pos.x;
    }

    function showPopupNow() {
        if (!root.activeCapsule) return;
        root.updateAnchorX(root.activeCapsule);
        root.popupVisible = true;
        root.popupMapped = true;
        popupAnim.playOpen();
    }

    Connections {
        target: SystemTrayService

        function onOpenRequested(item) {
            const capsuleItem = root.findCapsule(item);
            if (!capsuleItem) return;

            const wasClosing = popupAnim.closeAnim.running;
            popupAnim.stop();

            const isInitialOpen = !root.popupMapped || !root.popupVisible || wasClosing;

            root.activeCapsule = capsuleItem;
            root.updateAnchorX(capsuleItem);

            if (isInitialOpen) {
                if (wasClosing) {
                    root.showPopupNow();
                } else {
                    root.pendingOpen = true;
                    openSyncTimer.restart();
                }
            }
        }

        function onCloseRequested() {
            openSyncTimer.stop();
            root.pendingOpen = false;

            if (!root.popupMapped && !root.activeCapsule && !SystemTrayService.activeItem) return;

            root.popupVisible = false;

            if (root.popupMapped) {
                popupAnim.playClose();
            } else {
                popupAnim.stop();
                root.activeCapsule = null;
                SystemTrayService.resetMenu();
            }
        }
    }

    Connections {
        target: root.QsWindow.window
        ignoreUnknownSignals: true
        function onWidthChanged() {
            if (root.activeCapsule) root.updateAnchorX(root.activeCapsule);
        }
    }

    Timer {
        id: openSyncTimer
        interval: 24
        repeat: false
        onTriggered: {
            if (root.pendingOpen) {
                root.pendingOpen = false;
                root.showPopupNow();
            }
        }
    }

    implicitWidth: trayRepeater.implicitWidth + (root.padding * 2)
    Layout.fillHeight: true

    spacing: 0
    visible: trayRepeater.count > 0

    Repeater {
        id: trayRepeater
        model: SystemTrayService.items

        delegate: Rectangle {
            id: trayItem

            required property SystemTrayItem modelData
            readonly property bool active: (root.popupVisible || root.pendingOpen) && SystemTrayService.activeItem === trayItem.modelData

            implicitWidth: 32
            Layout.fillHeight: true

            radius: root.roundness
            scale: capsuleMouse.pressed ? 0.95 : 1.0
            color: (trayItem.active || capsuleMouse.containsMouse) ? Qt.alpha(Theme.mOnSurface, 0.11) : Qt.alpha(Theme.mOnSurface, 0.0)

            Component.onDestruction: {
                if (SystemTrayService.activeItem === trayItem.modelData) {
                    SystemTrayService.closeMenu();
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 110
                    easing.type: Easing.OutCubic
                }
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: root.iconSize
                source: trayItem.modelData.icon
            }

            MouseArea {
                id: capsuleMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onPressed: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        SystemTrayService.handleLeftClick(trayItem.modelData);
                    } else if (mouse.button === Qt.MiddleButton) {
                        SystemTrayService.handleMiddleClick(trayItem.modelData);
                    } else if (mouse.button === Qt.RightButton) {
                        SystemTrayService.handleRightClick(trayItem.modelData);
                    }
                }
            }
        }
    }

    PanelWindow {
        id: backdrop

        screen: root.QsWindow.window?.screen ?? null
        visible: root.popupVisible
        color: "transparent"

        WlrLayershell.namespace: "candella-tray-backdrop"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        margins {
            top: root.isBottomBar ? 0 : root.barClearance
            bottom: root.isBottomBar ? root.barClearance : 0
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: SystemTrayService.closeMenu()
        }
    }

    PanelWindow {
        id: menuPopup

        screen: root.QsWindow.window?.screen ?? null
        visible: root.popupMapped
        color: "transparent"

        WlrLayershell.namespace: "candella-tray-panel"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        readonly property real screenW: menuPopup.screen?.width ?? (backdrop.width > 0 ? backdrop.width : 1920)

        anchors {
            top: !root.isBottomBar
            bottom: root.isBottomBar
            left: true
        }

        margins {
            left: Math.max(8, Math.min(Math.round(root.anchorCenterX - (root.menuWidth / 2)), menuPopup.screenW - root.menuWidth - 8))
            top: root.isBottomBar ? 0 : root.barClearance
            bottom: root.isBottomBar ? root.barClearance : 0
        }

        implicitWidth: root.menuWidth
        implicitHeight: popupCard.height + root.topGap

        PopupAnimation {
            id: popupAnim
            target: popupCard
            isBottomBar: root.isBottomBar
            topGap: root.topGap
            initialScale: 0.95

            onCloseFinished: {
                if (!root.popupVisible) {
                    root.popupMapped = false;
                    root.activeCapsule = null;
                    SystemTrayService.resetMenu();
                }
            }
        }

        FocusScope {
            anchors.fill: parent
            focus: menuPopup.visible
            Keys.onEscapePressed: SystemTrayService.closeMenu()

            Rectangle {
                id: popupCard

                x: 0
                y: root.isBottomBar ? 0 : root.topGap
                width: root.menuWidth
                height: contentColumn.height + 16

                opacity: 0.0
                scale: 0.95
                transformOrigin: root.isBottomBar ? Item.Bottom : Item.Top

                radius: 12
                color: Qt.alpha(Theme.mSurface, 0.6)

                border {
                    width: 1
                    color: Qt.alpha(Theme.mSurface, 0.6)
                }

                SpecularBorder {
                    radius: 12
                    borderWidth: 1.8
                    topLeftAlpha: 0.3
                    bottomRightAlpha: 0.3
                    minRimAlpha: 0.15
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                Column {
                    id: contentColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 4

                    Rectangle {
                        id: headerRow
                        readonly property bool inSubmenu: SystemTrayService.inSubmenu

                        visible: inSubmenu
                        width: parent.width
                        height: visible ? 28 : 0
                        radius: 8
                        color: headerHover.hovered ? Qt.alpha(Theme.mOnSurface, 0.12) : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: 90
                                easing.type: Easing.OutCubic
                            }
                        }

                        Text {
                            id: backChevron
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: "‹"
                            color: Theme.mOnSurface

                            font {
                                family: Settings.fontMain
                                pixelSize: Settings.fontSize
                                weight: Font.Bold
                            }
                        }

                        Text {
                            anchors.left: backChevron.right
                            anchors.leftMargin: 6
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Back"
                            color: Theme.mOnSurface
                            elide: Text.ElideRight

                            font {
                                family: Settings.fontMain
                                pixelSize: Settings.fontSize
                                weight: Settings.fontWeight
                            }
                        }

                        HoverHandler {
                            id: headerHover
                            enabled: headerRow.inSubmenu
                            cursorShape: Qt.PointingHandCursor
                        }

                        TapHandler {
                            enabled: headerRow.inSubmenu
                            acceptedButtons: Qt.LeftButton
                            onTapped: SystemTrayService.goBack()
                        }
                    }

                    Rectangle {
                        visible: headerRow.visible
                        width: parent.width - 12
                        x: 6
                        height: 1
                        color: Qt.alpha(Theme.mOnSurface, 0.1)
                    }

                    Repeater {
                        id: menuRepeater
                        model: SystemTrayService.menuChildren

                        onCountChanged: {
                            if (root.pendingOpen && count > 0) {
                                openSyncTimer.stop();
                                root.pendingOpen = false;
                                root.showPopupNow();
                            }
                        }

                        delegate: Item {
                            id: menuEntry

                            required property QsMenuEntry modelData
                            readonly property bool entryVisible: modelData.visible ?? true
                            readonly property bool isSeparator: modelData.isSeparator
                            readonly property bool isDisabled: !isSeparator && !modelData.enabled

                            visible: entryVisible
                            width: contentColumn.width
                            height: !entryVisible ? 0 : (isSeparator ? 9 : 30)

                            Rectangle {
                                visible: menuEntry.isSeparator
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                height: 1
                                color: Qt.alpha(Theme.mOnSurface, 0.1)
                            }

                            Rectangle {
                                id: menuRow
                                visible: !menuEntry.isSeparator
                                anchors.fill: parent
                                radius: 8
                                color: (!menuEntry.isDisabled && rowHover.hovered) ? Qt.alpha(Theme.mOnSurface, 0.12) : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 90
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                IconImage {
                                    id: entryIcon
                                    visible: (menuEntry.modelData.icon ?? "") !== ""
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 14
                                    source: menuEntry.modelData.icon
                                    opacity: menuEntry.isDisabled ? 0.35 : 1.0
                                }

                                Text {
                                    id: trailingBadge
                                    readonly property bool showCheck: menuEntry.modelData.checkState === Qt.Checked
                                    readonly property bool showArrow: menuEntry.modelData.hasChildren

                                    visible: showCheck || showArrow
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: showArrow ? "›" : "✓"
                                    color: menuEntry.isDisabled ? Qt.alpha(Theme.mOnSurface, 0.25) : (showArrow ? Qt.alpha(Theme.mOnSurface, 0.45) : Theme.mOnSurface)

                                    font {
                                        family: Settings.fontMain
                                        pixelSize: Settings.fontSize
                                    }
                                }

                                Text {
                                    anchors.left: entryIcon.visible ? entryIcon.right : parent.left
                                    anchors.leftMargin: entryIcon.visible ? 10 : 8
                                    anchors.right: trailingBadge.visible ? trailingBadge.left : parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter

                                    text: (menuEntry.modelData.text ?? "").replace(/&/g, "")
                                    color: menuEntry.isDisabled ? Qt.alpha(Theme.mOnSurface, 0.35) : Theme.mOnSurface
                                    elide: Text.ElideRight

                                    font {
                                        family: Settings.fontMain
                                        pixelSize: Settings.fontSize
                                        weight: Settings.fontWeight
                                    }
                                }

                                HoverHandler {
                                    id: rowHover
                                    enabled: !menuEntry.isDisabled
                                    cursorShape: menuEntry.isDisabled ? Qt.ArrowCursor : Qt.PointingHandCursor
                                }

                                TapHandler {
                                    enabled: !menuEntry.isDisabled
                                    acceptedButtons: Qt.LeftButton
                                    onTapped: SystemTrayService.triggerEntry(menuEntry.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
