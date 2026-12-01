pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property color mPrimary: "#0a84ff"
    readonly property color mOnPrimary: "#ffffff"
    readonly property color mPrimaryContainer: "#003266"
    readonly property color mOnPrimaryContainer: "#d4e7ff"

    readonly property color mSecondary: "#64d2ff"
    readonly property color mOnSecondary: "#003549"
    readonly property color mSecondaryContainer: "#004d68"
    readonly property color mOnSecondaryContainer: "#bce9ff"

    readonly property color mTertiary: "#bf5af2"
    readonly property color mOnTertiary: "#3b005a"
    readonly property color mTertiaryContainer: "#560a7e"
    readonly property color mOnTertiaryContainer: "#f4d9ff"

    readonly property color mError: "#ff453a"
    readonly property color mOnError: "#ffffff"
    readonly property color mErrorContainer: "#690005"
    readonly property color mOnErrorContainer: "#ffdad6"

    readonly property color mBackground: "#121214"
    readonly property color mOnBackground: "#f5f5f7"
    readonly property color mSurface: "#161618"
    readonly property color mOnSurface: "#f5f5f7"

    readonly property color mSurfaceVariant: "#262629"
    readonly property color mOnSurfaceVariant: "#ebebf5"
    readonly property color mSurfaceDim: "#111113"
    readonly property color mSurfaceBright: "#2c2c2e"
    readonly property color mSurfaceContainerLowest: "#0d0d0f"
    readonly property color mSurfaceContainerLow: "#1c1c1e"
    readonly property color mSurfaceContainer: "#222225"
    readonly property color mSurfaceContainerHigh: "#2c2c2e"
    readonly property color mSurfaceContainerHighest: "#3a3a3c"

    readonly property color mOutline: "#38383a"
    readonly property color mOutlineVariant: "#2a2a2d"
    readonly property color mShadow: "#000000"
    readonly property color mScrim: "#000000"

    readonly property color mInverseSurface: "#f5f5f7"
    readonly property color mInverseOnSurface: "#1c1c1e"
    readonly property color mInversePrimary: "#007aff"

    readonly property color mHover: "#0a84ff"
    readonly property color mOnHover: "#ffffff"
}
