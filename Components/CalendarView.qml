import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.Effects

Rectangle {
    id: root

    property date currentDate: new Date()
    property date selectedDate: new Date()
    property int viewYear: currentDate.getFullYear()
    property int viewMonth: currentDate.getMonth()

    property bool showBackground: true
    property bool showSubtitle: true
    property int cellHeight: 34

    signal dateClicked(date pickedDate)

    readonly property var dayHeaders: ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    readonly property real cellWidth: Math.floor((calendarGrid.width - 24) / 7)

    implicitWidth: 316
    implicitHeight: showBackground ? 356 : 324
    radius: showBackground ? 18 : 0
    antialiasing: true
    color: showBackground ? Qt.alpha(Theme.mSurface, 0.6) : "transparent"
    border.width: showBackground ? 1 : 0
    border.color: Qt.alpha(Theme.mSurface, 0.6)

    SpecularBorder {
        visible: root.showBackground
        radius: 12
        borderWidth: 1.8
        topLeftAlpha: 0.3
        bottomRightAlpha: 0.3
        minRimAlpha: 0.15
    }

    component NavButton: Rectangle {
        id: btn
        property string label
        property int fontSize: 16
        property bool autoWidth: false
        signal clicked()

        width: autoWidth ? btnLabel.implicitWidth + 16 : 26
        height: 26
        radius: 13
        color: btnMouse.containsMouse ? Theme.mSurfaceContainerHighest : Theme.mSurfaceContainerHigh

        Text {
            id: btnLabel
            anchors.centerIn: parent
            text: btn.label
            color: Theme.mOnSurface

            font { 
                family: Settings.fontMain
                pixelSize: btn.fontSize
                weight: Font.DemiBold 
            }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    function resetToToday(): void {
        const now = new Date();
        currentDate = now;
        selectedDate = now;
        viewYear = now.getFullYear();
        viewMonth = now.getMonth();
    }

    function shiftMonth(delta: int): void {
        const target = new Date(viewYear, viewMonth + delta, 1);
        viewYear = target.getFullYear();
        viewMonth = target.getMonth();
    }

    function buildCalendarGrid(year: int, month: int): var {
        const firstDay = new Date(year, month, 1).getDay();
        const today = new Date();
        const cells = [];

        for (let i = 0; i < 42; i++) {
            const d = new Date(year, month, 1 - firstDay + i);
            const day = d.getDate();
            const m = d.getMonth();
            const y = d.getFullYear();

            cells.push({
                day: day,
                month: m,
                year: y,
                inMonth: m === month,
                isToday: day === today.getDate() && m === today.getMonth() && y === today.getFullYear(),
                isSunday: i % 7 === 0
            });
        }
        return cells;
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.showBackground ? 16 : 0
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: Qt.locale("en_US").monthName(root.viewMonth, Locale.LongFormat) + " " + root.viewYear
                    color: Theme.mOnSurface

                    font { 
                        family: Settings.fontMain
                        pixelSize: 16
                        weight: Font.Bold 
                    }
                }

                Text {
                    visible: root.showSubtitle
                    text: Qt.formatDate(root.currentDate, "dddd, d MMM yyyy")
                    color: Qt.alpha(Theme.mOnSurfaceVariant, 0.65)
                    
                    font { 
                        family: Settings.fontMain
                        pixelSize: 11
                        weight: Font.Medium 
                    }
                }
            }

            NavButton { 
                label: "‹"
                onClicked: root.shiftMonth(-1) 
            }
            
            NavButton { 
                label: "Today"
                fontSize: 11
                autoWidth: true
                onClicked: root.resetToToday() 
            }
            
            NavButton { 
                label: "›"
                onClicked: root.shiftMonth(1) 
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.mOutline
        }

        Grid {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 4

            Repeater {
                model: root.dayHeaders

                Item {
                    width: root.cellWidth
                    height: 20

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: index === 0 ? Theme.mError : Qt.alpha(Theme.mOnSurfaceVariant, 0.65)
                        
                        font { 
                            family: Settings.fontMain
                            pixelSize: 10
                            weight: Font.Bold 
                        }
                    }
                }
            }
        }

        Grid {
            id: calendarGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rowSpacing: 4
            columnSpacing: 4

            Repeater {
                model: root.buildCalendarGrid(root.viewYear, root.viewMonth)

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isSelected:
                        modelData.day === root.selectedDate.getDate() &&
                        modelData.month === root.selectedDate.getMonth() &&
                        modelData.year === root.selectedDate.getFullYear()

                    width: root.cellWidth
                    height: root.cellHeight
                    radius: root.cellHeight / 2
                    border.width: (!modelData.isToday && isSelected) ? 1.5 : 0
                    border.color: Theme.mPrimary
                    color: modelData.isToday ? Theme.mPrimary
                         : isSelected ? Theme.mSurfaceContainerHighest
                         : cellMouse.containsMouse ? Theme.mSurfaceContainerHigh
                         : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData.day
                        
                        color: modelData.isToday ? Theme.mOnPrimary
                             : !modelData.inMonth ? Qt.alpha(Theme.mOnSurfaceVariant, 0.32)
                             : modelData.isSunday ? Theme.mError
                             : Theme.mOnSurface

                        font {
                            family: Settings.fontMain
                            pixelSize: 12
                            weight: (modelData.isToday || isSelected) ? Font.Bold : Font.Medium
                        }
                    }

                    MouseArea {
                        id: cellMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const picked = new Date(modelData.year, modelData.month, modelData.day);
                            root.selectedDate = picked;
                            root.dateClicked(picked);
                            if (!modelData.inMonth) {
                                root.viewMonth = modelData.month;
                                root.viewYear = modelData.year;
                            }
                        }
                    }
                }
            }
        }
    }
}
