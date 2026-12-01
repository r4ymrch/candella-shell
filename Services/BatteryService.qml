pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    property int lowThreshold: 20
    property int critThreshold: 15

    readonly property var device: UPower.displayDevice
    readonly property bool hasBattery: root.device !== null && (root.device.isLaptopBattery ?? true)
    readonly property int state: root.device?.state ?? UPowerDeviceState.Unknown

    readonly property real percent: Math.max(0, Math.min(1, root.device?.percentage ?? 0))
    readonly property int percentInt: Math.round(root.percent * 100)
    readonly property string percentText: `${root.percentInt}%`

    readonly property bool isCharging: root.state === UPowerDeviceState.Charging || root.state === UPowerDeviceState.PendingCharge
    readonly property bool isFull: root.state === UPowerDeviceState.FullyCharged
    readonly property bool isLow: !root.isCharging && !root.isFull && root.percentInt <= root.lowThreshold
    readonly property bool isCritical: !root.isCharging && !root.isFull && root.percentInt <= root.critThreshold

    readonly property real energyRate: root.device?.changeRate ?? 0
    readonly property real timeToEmpty: root.device?.timeToEmpty ?? 0
    readonly property real timeToFull: root.device?.timeToFull ?? 0
}
