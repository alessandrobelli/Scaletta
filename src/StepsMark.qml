import QtQuick

// The Scaletta mark, a staircase of four steps climbing to the right. It is
// the app's one animation: play() draws the steps one after the other.
Item {
    id: mark

    property color color: "#111314"
    // How long each step takes to rise.
    property int stepDuration: 90
    // 0 to 4: how many steps are standing, the last one possibly part way.
    property real drawn: 4
    readonly property bool playing: draw.running

    function play() {
        snap();
        draw.restart();
    }

    // Where the mark lands on the screen's own pixels: at a fractional scale
    // it can start part way into one, and each step's edges would then be
    // rounded differently. The steps are moved back onto the grid.
    property real snapX: 0
    property real snapY: 0
    function snap() {
        if (!mark.parent)
            return;
        const at = mark.mapToItem(null, 0, 0);
        snapX = (Math.round(at.x * ratio) - at.x * ratio) / ratio;
        snapY = (Math.round(at.y * ratio) - at.y * ratio) / ratio;
    }
    onXChanged: snap()
    onYChanged: snap()
    onWidthChanged: snap()
    Component.onCompleted: snap()

    implicitWidth: 16
    implicitHeight: 16

    NumberAnimation {
        id: draw
        target: mark
        property: "drawn"
        from: 0
        to: 4
        duration: mark.stepDuration * 4
    }

    // One step is a whole number of the screen's own pixels, the same for
    // all four, as in the logo: a size that does not divide by four, or a
    // fractional screen scale, would otherwise make one step rise more than
    // the next. The staircase is centred in what is left over.
    readonly property real ratio: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1
    readonly property real unit: Math.max(1, Math.floor(Math.min(width, height) * ratio / 4)) / ratio
    readonly property real stepsLeft: Math.round((width - unit * 4) * ratio / 2) / ratio
    readonly property real stepsFloor: height - Math.round((height - unit * 4) * ratio / 2) / ratio

    Item {
        x: mark.snapX
        y: mark.snapY
        width: mark.width
        height: mark.height

        Repeater {
            model: 4

            Rectangle {
                objectName: "step"
                required property int index
                readonly property real grown: Math.max(0, Math.min(1, mark.drawn - index))

                x: mark.stepsLeft + mark.unit * index
                width: mark.unit
                height: Math.round(mark.unit * (index + 1) * grown * mark.ratio) / mark.ratio
                y: mark.stepsFloor - height
                color: mark.color
            }
        }
    }
}
