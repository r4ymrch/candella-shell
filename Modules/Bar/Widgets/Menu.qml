import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Modules.Animations
import qs.Modules.Effects
import "../Data/MenuData.js" as MenuData

RowLayout {
    id: root

    // Configuration
    readonly property int padding: 10
    readonly property int roundness: 12
    readonly property int topGap: 6

    property string defaultAppName: "Finder"
    property string activeMenu: ""
    property Item activeCapsule: null
    property bool popupMapped: false
    property bool popupVisible: false
    property string lockedAppName: ""
    property bool lockedHasWindow: false
    readonly property list<string> menuItems: ["File", "Edit", "View", "Go", "Window", "Help"]

    readonly property var activeWindow: ToplevelManager.activeToplevel
    readonly property string liveAppName: resolveAppName(root.activeWindow)
    readonly property string appName: (root.popupMapped || root.activeMenu !== "") ? (root.lockedAppName || root.liveAppName) : root.liveAppName
    readonly property bool hasActiveWindow: (root.popupMapped || root.activeMenu !== "") ? root.lockedHasWindow : (root.activeWindow !== null)

    readonly property bool isBottomBar: {
        const win = root.QsWindow.window;
        if (!win) return false;
        return (win.anchors?.bottom ?? false) && !(win.anchors?.top ?? true);
    }

    readonly property real barLeftX: {
        const win = root.QsWindow.window;
        if (!win) return 0;

        const screenW = win.screen?.width ?? (backdrop.width > 0 ? backdrop.width : 1920);
        const anchoredLeft = win.anchors?.left ?? false;
        const anchoredRight = win.anchors?.right ?? false;

        if (anchoredLeft) return win.margins?.left ?? 0;
        if (anchoredRight) return screenW - win.width - (win.margins?.right ?? 0);
        return Math.round((screenW - win.width) / 2);
    }

    readonly property real barClearance: {
        const win = root.QsWindow.window;
        if (!win) return 0;
        return root.isBottomBar ? ((win.margins?.bottom ?? 0) + win.height) : ((win.margins?.top ?? 0) + win.height);
    }

    readonly property real activeCapsuleLeftX: {
        if (!root.activeCapsule) return 8;

        void(root.x);
        void(root.width);
        void(root.activeCapsule.x);
        void(root.activeCapsule.width);

        const pos = root.activeCapsule.mapToItem(null, 0, 0);
        return root.barLeftX + pos.x;
    }

    onActiveWindowChanged: {
        if (root.activeWindow !== null) {
            root.lockedAppName = root.liveAppName;
            root.lockedHasWindow = true;
        } else if (!root.popupMapped && root.activeMenu === "") {
            root.lockedHasWindow = false;
        }
    }

    onLiveAppNameChanged: {
        if (root.activeWindow !== null) {
            root.lockedAppName = root.liveAppName;
        }
    }

    signal menuActionTriggered(string menu, string action)

    function run(cmd) {
        if (Array.isArray(cmd) && cmd.length > 0) {
            Quickshell.execDetached(cmd);
        } else if (typeof cmd === "string" && cmd.trim() !== "") {
            Quickshell.execDetached(["sh", "-c", cmd]);
        }
    }

    function openMenu(key, capsuleItem) {
        const wasClosing = popupAnim.closeAnim.running;
        popupAnim.stop();

        if (!root.popupMapped) {
            root.lockedAppName = root.liveAppName;
            root.lockedHasWindow = root.activeWindow !== null;
        }

        const isInitialOpen = !root.popupMapped || !root.popupVisible || wasClosing;

        root.activeCapsule = capsuleItem;
        root.activeMenu = key;
        root.popupVisible = true;
        root.popupMapped = true;

        if (isInitialOpen) {
            popupAnim.playOpen();
        }
    }

    function closeMenu() {
        if (!root.popupMapped && root.activeMenu === "") return;
        root.popupVisible = false;
        popupAnim.playClose();
    }

    function toggleMenu(key, capsuleItem) {
        if (root.popupVisible && root.activeMenu === key) {
            root.closeMenu();
        } else {
            root.openMenu(key, capsuleItem);
        }
    }

    function resolveAppName(toplevel) {
        if (!toplevel) return root.defaultAppName;

        const rawId = (toplevel.appId ?? "").trim();
        if (!rawId) return toplevel.title || root.defaultAppName;

        const normalizedId = rawId.replace(/\.desktop$/i, "");
        const entry = DesktopEntries.heuristicLookup(normalizedId);
        if (entry && entry.name) return entry.name;

        const parts = normalizedId.split(".");
        let fallback = parts.pop() || normalizedId;
        if ((fallback.toLowerCase() === "desktop" || fallback.toLowerCase() === "bin") && parts.length > 0) {
            fallback = parts.pop();
        }

        return fallback.replace(/[-_]+/g, " ").replace(/\b\w/g, c => c.toUpperCase());
    }

    IpcHandler {
        target: "menu"
        function toggle(): void {
            root.toggleMenu("system", systemCapsule)
        }
    }

    spacing: 6

    component Capsule: Rectangle {
        id: capsule

        property bool isText: true
        property bool isBold: false
        property string menuKey: ""
        property string label: ""
        property int iconSize: 14
        property int padding: root.padding

        readonly property bool active: root.popupVisible && root.activeMenu === capsule.menuKey

        implicitWidth: labelText.implicitWidth + (capsule.padding * 2)
        implicitHeight: labelText.implicitHeight + 6
        Layout.fillHeight: true

        radius: root.roundness
        scale: capsuleMouse.pressed ? 0.95 : 1.0
        color: (capsule.active || capsuleMouse.containsMouse) ? Qt.alpha(Theme.mOnSurface, 0.11) : Qt.alpha(Theme.mOnSurface, 0.0)

        Behavior on color {
            ColorAnimation {
                duration: root.popupVisible ? 0 : 160
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 120
                easing.type: Easing.OutCubic
            }
        }

        Text {
            id: labelText
            anchors.centerIn: parent
            text: capsule.label
            color: Theme.mOnSurface

            font {
                family: capsule.isText ? Settings.fontMain : Settings.fontIcon
                pixelSize: capsule.isText ? Settings.fontSize : capsule.iconSize
                weight: capsule.isBold ? Font.Bold : Settings.fontWeight
            }
        }

        MouseArea {
            id: capsuleMouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor

            onEntered: {
                if (root.popupVisible && root.activeMenu !== capsule.menuKey) {
                    root.openMenu(capsule.menuKey, capsule);
                }
            }

            onPositionChanged: {
                if (root.popupVisible && root.activeMenu !== capsule.menuKey) {
                    root.openMenu(capsule.menuKey, capsule);
                }
            }

            onPressed: root.toggleMenu(capsule.menuKey, capsule)
        }
    }

    Capsule {
        id: systemCapsule
        isText: false
        menuKey: "system"
        label: ""
        iconSize: 16
        padding: 12
    }

    Capsule {
        menuKey: "app"
        label: root.appName
        isBold: true
    }

    Repeater {
        model: root.menuItems

        Capsule {
            required property string modelData
            menuKey: modelData
            label: modelData
        }
    }

    PanelWindow {
        id: backdrop

        screen: root.QsWindow.window?.screen ?? null
        visible: root.popupVisible
        color: "transparent"

        WlrLayershell.namespace: "candella-backdrop"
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
            onPressed: root.closeMenu()
        }
    }

    PanelWindow {
        id: menuPopup

        screen: root.QsWindow.window?.screen ?? null
        visible: root.popupMapped
        color: "transparent"

        WlrLayershell.namespace: "candella-menu-panel"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: !root.isBottomBar
            bottom: root.isBottomBar
            left: true
        }

        margins {
            left: {
                const screenW = menuPopup.screen?.width ?? (backdrop.width > 0 ? backdrop.width : 1920);
                return Math.max(8, Math.min(root.activeCapsuleLeftX, screenW - menuPopup.implicitWidth - 8));
            }
            top: root.isBottomBar ? 0 : root.barClearance
            bottom: root.isBottomBar ? root.barClearance : 0
        }

        implicitWidth: popupCard.implicitWidth
        implicitHeight: popupCard.implicitHeight + root.topGap

        readonly property var currentData: MenuData.getMenuData(root.activeMenu)

        PopupAnimation {
            id: popupAnim
            target: popupCard
            isBottomBar: root.isBottomBar
            topGap: root.topGap
            initialScale: 0.94

            onCloseFinished: {
                if (!root.popupVisible) {
                    root.popupMapped = false;
                    root.activeMenu = "";
                    root.activeCapsule = null;
                    root.lockedAppName = "";
                    root.lockedHasWindow = false;
                }
            }
        }

        FocusScope {
            anchors.fill: parent
            focus: menuPopup.visible
            Keys.onEscapePressed: root.closeMenu()

            Rectangle {
                id: popupCard

                x: 0
                y: root.isBottomBar ? 0 : root.topGap
                opacity: 0.0
                scale: 0.94
                transformOrigin: root.isBottomBar ? Item.BottomLeft : Item.TopLeft

                layer.enabled: popupAnim.running
                layer.smooth: true

                implicitWidth: Math.max(280, contentColumn.implicitWidth + 16)
                implicitHeight: contentColumn.implicitHeight + 16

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

                ColumnLayout {
                    id: contentColumn
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    Repeater {
                        model: menuPopup.currentData.items

                        Item {
                            id: menuEntry
                            required property var modelData
                            readonly property bool isSeparator: modelData.type === "separator"
                            readonly property bool needsWindow: modelData.needWindow ?? false
                            readonly property bool isDisabled: !isSeparator && needsWindow && !root.hasActiveWindow

                            Layout.fillWidth: true
                            implicitWidth: isSeparator ? 0 : menuRow.implicitWidth
                            implicitHeight: isSeparator ? 9 : menuRow.implicitHeight

                            Rectangle {
                                visible: menuEntry.isSeparator
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                height: 1
                                color: Qt.alpha(Theme.mOnSurface, 0.1)
                            }

                            Rectangle {
                                id: menuRow
                                visible: !menuEntry.isSeparator
                                anchors.fill: parent

                                implicitWidth: rowLayout.implicitWidth + 16
                                implicitHeight: rowLayout.implicitHeight + 10

                                radius: 8
                                color: (!menuEntry.isDisabled && rowHover.hovered) ? Qt.alpha(Theme.mOnSurface, 0.12) : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 350
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                RowLayout {
                                    id: rowLayout
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 18

                                    Text {
                                        Layout.fillWidth: true
                                        text: menuEntry.modelData.label ?? ""
                                        color: menuEntry.isDisabled ? Qt.alpha(Theme.mOnSurface, 0.35) : (menuEntry.modelData.destructive ? Theme.mError : Theme.mOnSurface)

                                        font {
                                            family: Settings.fontMain
                                            pixelSize: Settings.fontSize
                                            weight: Settings.fontWeight
                                        }
                                    }

                                    Text {
                                        visible: (menuEntry.modelData.shortcut ?? "") !== ""
                                        text: menuEntry.modelData.shortcut ?? ""
                                        color: menuEntry.isDisabled ? Qt.alpha(Theme.mOnSurface, 0.22) : Qt.alpha(Theme.mOnSurface, 0.45)

                                        font {
                                            family: Settings.fontMain
                                            pixelSize: Math.max(10, Settings.fontSize - 1)
                                        }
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
                                    onTapped: {
                                        const itemAction = menuEntry.modelData.action;
                                        if (typeof itemAction === "function") {
                                            itemAction();
                                        } else if (Array.isArray(itemAction) || typeof itemAction === "string") {
                                            root.run(itemAction);
                                        }
                                        root.menuActionTriggered(root.activeMenu, menuEntry.modelData.label);
                                        root.closeMenu();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
