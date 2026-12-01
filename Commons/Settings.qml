pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property FontLoader _mainFontLoader: FontLoader {
        source: Qt.resolvedUrl("../Assets/Fonts/OpenRunde-Regular.otf")
    }
    readonly property FontLoader _iconFontLoader: FontLoader {
        source: Qt.resolvedUrl("../Assets/Symbols/SymbolsNerdFont-Regular.ttf")
    }

    // Shell
    readonly property string fontMain: _mainFontLoader.name
    readonly property string fontIcon: _iconFontLoader.name
    readonly property int fontSize: 14
    readonly property int fontWeight: 600

    // Animation
    readonly property int animBaseMs: 350
    readonly property real animScale: 1.0
    
    function animDuration() {
        const clamped = Math.max(0.0, Math.min(2.0, root.animScale));
        return Math.round(root.animBaseMs * clamped);
    }
}
