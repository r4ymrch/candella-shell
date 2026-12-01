import QtQuick

QtObject {
    id: anim

    required property Item target
    property bool isBottomBar: false
    property real topGap: 6
    property real extraSlide: 4
    property real initialScale: 0.94
    property real closeScale: 0.96

    property int openDuration: 300
    property int closeDuration: 300
    property bool autoTransformOrigin: false
    property bool manageLayer: true

    readonly property bool running: openAnim.running || closeAnim.running
    property bool _managedLayer: false

    signal closeFinished()

    onRunningChanged: {
        if (!target)
            return;

        if (running) {
            if (autoTransformOrigin)
                target.transformOrigin = isBottomBar ? Item.Bottom : Item.Top;

            if (manageLayer && !target.layer.enabled) {
                target.layer.enabled = true;
                target.layer.smooth = true;
                _managedLayer = true;
            }
        } else if (_managedLayer) {
            target.layer.enabled = false;
            _managedLayer = false;
        }
    }

    function playOpen() {
        if (openAnim.running)
            return;

        const wasClosing = closeAnim.running;
        closeAnim.stop();

        if (target && !wasClosing) {
            target.opacity = 0.0;
            target.scale = initialScale;
            target.y = isBottomBar ? (topGap + extraSlide) : -extraSlide;
        }

        openAnim.restart();
    }

    function playClose() {
        if (closeAnim.running)
            return;

        openAnim.stop();
        closeAnim.restart();
    }

    function stop() {
        openAnim.stop();
        closeAnim.stop();
    }

    property ParallelAnimation openAnim: ParallelAnimation {
        NumberAnimation {
            target: anim.target
            property: "opacity"
            to: 1.0
            duration: Math.round(anim.openDuration * 0.78)
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: anim.target
            property: "scale"
            to: 1.0
            duration: anim.openDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.16, 1.0, 0.3, 1.0, 1.0, 1.0]
        }

        NumberAnimation {
            target: anim.target
            property: "y"
            to: anim.isBottomBar ? 0 : anim.topGap
            duration: anim.openDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.16, 1.0, 0.3, 1.0, 1.0, 1.0]
        }
    }

    property ParallelAnimation closeAnim: ParallelAnimation {
        NumberAnimation {
            target: anim.target
            property: "opacity"
            to: 0.0
            duration: Math.round(anim.closeDuration * 0.85)
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: anim.target
            property: "scale"
            to: anim.closeScale
            duration: anim.closeDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.4, 0.0, 0.2, 1.0, 1.0, 1.0]
        }

        NumberAnimation {
            target: anim.target
            property: "y"
            to: anim.isBottomBar ? (anim.topGap + anim.extraSlide * 0.5) : (-anim.extraSlide * 0.5)
            duration: anim.closeDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.4, 0.0, 0.2, 1.0, 1.0, 1.0]
        }

        onFinished: anim.closeFinished()
    }
}
