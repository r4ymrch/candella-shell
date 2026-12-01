function getMenuData(key) {
    const run = root.run;
    const home = Quickshell.env("HOME");

    const catalog = {
        "system": {
            title: "System Menu",
            items: [
                { label: "About This Linux" },
                { type: "separator" },
                { label: "System Preferences", shortcut: "  I" },
                { label: "App Launcher", shortcut: "  R" },
                { type: "separator" },
                { label: "Close Active Window", shortcut: "  Q", needWindow: true, action: () => run(["umbriel", "msg", "window-close"]) },
                { type: "separator" },
                { label: "Lock Screen", shortcut: "  L" },
                { label: "Log Out" },
                { type: "separator" },
                { label: "Sleep" },
                { label: "Restart..." },
                { label: "Shut Down...", destructive: true }
            ]
        },
        "app": {
            title: root.appName,
            items: [
                { label: "About " + root.appName },
                { type: "separator" },
                { label: "Preferences..." },
                { type: "separator" },
                { label: "Minimize", shortcut: " ↓", needWindow: true, action: () => run(["umbriel", "msg", "window-minimize"]) },
                { label: "Maximize", shortcut: "  F", needWindow: true, action: () => run(["umbriel", "msg", "window-toggle-maximize"]) },
                { type: "separator" },
                { label: "Show All" },
                { type: "separator" },
                { label: "Quit " + root.appName, shortcut: "  Q", needWindow: true, action: () => run(["umbriel", "msg", "window-close"]) }
            ]
        },
        "File": {
            title: "File",
            items: [
                { label: "New Files Window", shortcut: "  E", action: () => run(["thunar", home]) },
                { label: "New Terminal", shortcut: "  ⏎", action: () => run(["foot"]) },
                { type: "separator" },
                { label: "Save", needWindow: true },
                { label: "Save As...", needWindow: true },
                { type: "separator" },
                { label: "Close Window", shortcut: "  Q", needWindow: true, action: () => run(["umbriel", "msg", "window-close"]) }
            ]
        },
        "Edit": {
            title: "Edit",
            items: [
                { label: "Undo", shortcut: "  Z", needWindow: true },
                { label: "Redo", shortcut: "⇧   Z", needWindow: true },
                { type: "separator" },
                { label: "Cut", shortcut: "  X", needWindow: true },
                { label: "Copy", shortcut: "  C", needWindow: true },
                { label: "Paste", shortcut: "  V", needWindow: true },
                { label: "Select All", shortcut: "  A", needWindow: true }
            ]
        },
        "View": {
            title: "View",
            items: [
                { label: "Toggle Fullscreen", shortcut: "  ⇧ F", needWindow: true, action: () => run(["umbriel", "msg", "window-toggle-fullscreen"]) },
                { label: "Toggle Maximize", shortcut: "  F", needWindow: true, action: () => run(["umbriel", "msg", "window-toggle-maximize"]) },
                { type: "separator" },
                { label: "Zoom In", shortcut: "Ctrl +", needWindow: true },
                { label: "Zoom Out", shortcut: "Ctrl -", needWindow: true }
            ]
        },
        "Go": {
            title: "Go",
            items: [
                { label: "Home", action: () => run(["thunar", home]) },
                { label: "Desktop", action: () => run(["thunar", home + "/Desktop"]) },
                { label: "Documents", action: () => run(["thunar", home + "/Documents"]) },
                { label: "Downloads", action: () => run(["thunar", home + "/Downloads"]) },
                { label: "Music", action: () => run(["thunar", home + "/Music"]) },
                { label: "Pictures", action: () => run(["thunar", home + "/Pictures"]) },
                { label: "Projects", action: () => run(["thunar", home + "/Projects"]) },
                { label: "Video", action: () => run(["thunar", home + "/Videos"]) },
                { type: "separator" },
                { label: "Config", action: () => run(["thunar", home + "/.config"]) },
                { label: "Local", action: () => run(["thunar", home + "/.local"]) },
                { type: "separator" },
                { label: "Open Terminal", shortcut: "  ⏎", action: () => run(["foot"]) }
            ]
        },
        "Window": {
            title: "Window",
            items: [
                { label: "Minimize", shortcut: " ↓", needWindow: true, action: () => run(["umbriel", "msg", "window-minimize"]) },
                { label: "Maximize", shortcut: "  F", needWindow: true, action: () => run(["umbriel", "msg", "window-toggle-maximize"]) },
                { type: "separator" },
                { label: "Zoom", needWindow: true },
                { type: "separator" },
                { label: "Close", shortcut: "  Q", needWindow: true, action: () => run(["umbriel", "msg", "window-close"]) }
            ]
        },
        "Help": {
            title: "Help",
            items: [
                { label: "Void Linux Handbook", action: () => run(["xdg-open", "https://docs.voidlinux.org"]) },
                { label: "About Quickshell", action: () => run(["xdg-open", "https://quickshell.org"]) }
            ]
        }
    };

    return catalog[key] ?? {
        title: key || "Menu",
        items: [
            { label: "Action Alpha (" + key + ")", shortcut: "⌘1" },
            { label: "Action Beta (" + key + ")", shortcut: "⌘2" }
        ]
    };
}
