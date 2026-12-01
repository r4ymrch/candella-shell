pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Singleton {
    id: root

    readonly property var items: SystemTray.items

    property SystemTrayItem activeItem: null
    property var menuStack: []
    readonly property bool inSubmenu: root.menuStack.length > 0

    readonly property QsMenuOpener menuOpener: QsMenuOpener {}
    readonly property var menuChildren: root.menuOpener.children

    signal openRequested(var item)
    signal closeRequested()

    function openMenu(item) {
        if (!item || !item.hasMenu) return;
        root.activeItem = item;
        root.menuStack = [];
        root.menuOpener.menu = item.menu;
        root.openRequested(item);
    }

    function closeMenu() {
        root.closeRequested();
    }

    function resetMenu() {
        root.activeItem = null;
        root.menuStack = [];
        root.menuOpener.menu = null;
    }

    function toggleMenu(item) {
        if (root.activeItem === item) {
            root.closeMenu();
        } else {
            root.openMenu(item);
        }
    }

    function openSubmenu(menuEntry) {
        if (!menuEntry || !menuEntry.hasChildren) return;
        root.menuStack = root.menuStack.concat([root.menuOpener.menu]);
        root.menuOpener.menu = menuEntry;
    }

    function goBack() {
        if (root.menuStack.length === 0) return;
        const prev = root.menuStack[root.menuStack.length - 1];
        root.menuStack = root.menuStack.slice(0, -1);
        root.menuOpener.menu = prev;
    }

    function triggerEntry(menuEntry) {
        if (!menuEntry || !menuEntry.enabled) return;
        if (menuEntry.hasChildren) {
            root.openSubmenu(menuEntry);
        } else {
            menuEntry.triggered();
            root.closeMenu();
        }
    }

    function handleLeftClick(item) {
        if (!item) return;
        if (item.onlyMenu) {
            root.toggleMenu(item);
        } else {
            root.closeMenu();
            item.activate();
        }
    }

    function handleMiddleClick(item) {
        if (!item) return;
        root.closeMenu();
        item.secondaryActivate();
    }

    function handleRightClick(item) {
        if (!item || !item.hasMenu) return;
        root.toggleMenu(item);
    }
}
