import QtQuick

// The dashboard's map: one piece in the centre and the pieces it links to,
// or that link to it, around it, each with the step it is on. The centre is
// chosen from the steps on the left, or by clicking a piece around it.
Item {
    id: map

    property var app
    // Project.linkMap(part).
    property var entries: []
    // Project.beats(structure): the steps, in order.
    property var steps: []
    property color accent: "#00A2FF"
    // The centre, by path, so it stays through every save.
    property string centrePath: ""

    signal openRequested(string path)

    readonly property int centre: {
        for (var i = 0; i < entries.length; ++i) {
            if (entries[i].path === centrePath)
                return i;
        }
        return firstChoice;
    }
    // Pieces linked to or from another piece.
    readonly property var linked: {
        var marks = [];
        for (var i = 0; i < entries.length; ++i)
            marks.push(entries[i].links.length > 0);
        for (var j = 0; j < entries.length; ++j) {
            for (var k = 0; k < entries[j].links.length; ++k)
                marks[entries[j].links[k]] = true;
        }
        return marks;
    }
    // A placed piece with links first, then any placed piece.
    readonly property int firstChoice: {
        var placed = -1;
        for (var i = 0; i < entries.length; ++i) {
            if (entries[i].beat < 0)
                continue;
            if (linked[i])
                return i;
            if (placed < 0)
                placed = i;
        }
        return placed;
    }
    // What the list on the left holds: each step with its pieces, then the
    // pieces on no step that are linked to something.
    readonly property var groups: {
        var list = [];
        for (var s = 0; s < steps.length; ++s) {
            var on = [];
            for (var i = 0; i < entries.length; ++i) {
                if (entries[i].beat === s)
                    on.push(i);
            }
            list.push({ name: steps[s].name, pieces: on });
        }
        var loose = [];
        for (var j = 0; j < entries.length; ++j) {
            if (entries[j].beat < 0 && linked[j])
                loose.push(j);
        }
        if (loose.length > 0)
            list.push({ name: qsTr("Not on a beat"), pieces: loose });
        return list;
    }
    readonly property var neighbours: {
        if (centre < 0 || centre >= entries.length)
            return [];
        var list = entries[centre].links.slice();
        for (var i = 0; i < entries.length; ++i) {
            if (i !== centre && list.indexOf(i) < 0 && entries[i].links.indexOf(centre) >= 0)
                list.push(i);
        }
        return list;
    }
    // Turned so that no line runs close under the centre's name.
    readonly property real turn: {
        var n = neighbours.length;
        if (n === 0)
            return 0;
        var gap = 2 * Math.PI / n;
        var best = 0, bestScore = -1;
        for (var step = 0; step * Math.PI / 36 < gap; ++step) {
            var offset = step * Math.PI / 36;
            var nearest = Math.PI;
            for (var i = 0; i < n; ++i) {
                var a = offset + i * gap;
                var d = Math.abs(((a - Math.PI / 2) % (2 * Math.PI) + 3 * Math.PI) % (2 * Math.PI) - Math.PI);
                nearest = Math.min(nearest, d);
            }
            var score = Math.min(nearest, Math.PI / 3);
            if (score > bestScore + 0.001) {
                best = offset;
                bestScore = score;
            }
        }
        return best;
    }

    // The list is replaced on every save, and a binding can see the new
    // list with an old index for a moment: these read nothing then.
    function entry(index) {
        return index >= 0 && index < entries.length ? entries[index] : null;
    }
    function titleOf(index) {
        var found = entry(index);
        return found ? found.title : "";
    }
    function pathOf(index) {
        var found = entry(index);
        return found ? found.path : "";
    }
    function stepOf(index) {
        var found = entry(index);
        if (!found)
            return "";
        return found.step.length > 0 ? found.step : qsTr("not on a beat");
    }

    readonly property int listWidth: app.scaledSize(220)

    Rectangle {
        id: side
        width: map.listWidth
        height: parent.height
        radius: map.app.scaledSize(8)
        color: Qt.rgba(map.app.panelColor.r, map.app.panelColor.g, map.app.panelColor.b, 0.45)

        Flickable {
            anchors.fill: parent
            anchors.margins: map.app.scaledSize(14)
            contentHeight: sideColumn.height
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Column {
                id: sideColumn
                width: parent.width
                spacing: map.app.scaledSize(2)

                Text {
                    text: qsTr("Centre")
                    color: map.app.mutedColor
                    font.family: "IBM Plex Mono"
                    font.pixelSize: map.app.scaledSize(11)
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1
                    bottomPadding: map.app.scaledSize(4)
                }

                Repeater {
                    model: map.groups

                    Column {
                        id: group
                        required property var modelData
                        width: sideColumn.width

                        Text {
                            text: group.modelData.name
                            width: parent.width
                            elide: Text.ElideRight
                            topPadding: map.app.scaledSize(8)
                            bottomPadding: map.app.scaledSize(2)
                            color: map.app.mutedColor
                            opacity: group.modelData.pieces.length > 0 ? 1 : 0.55
                            font.family: "IBM Plex Mono"
                            font.pixelSize: map.app.scaledSize(11)
                        }

                        Repeater {
                            model: group.modelData.pieces

                            Item {
                                id: choice
                                required property int modelData
                                readonly property bool chosen: modelData === map.centre
                                width: group.width
                                height: choiceWord.height

                                Rectangle {
                                    visible: choice.chosen
                                    width: map.app.scaledSize(3)
                                    height: parent.height - map.app.scaledSize(4)
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: width / 2
                                    color: map.accent
                                }
                                WordButton {
                                    id: choiceWord
                                    objectName: "mapChoice"
                                    x: map.app.scaledSize(6)
                                    app: map.app
                                    text: map.titleOf(choice.modelData)
                                    active: choice.chosen
                                    strong: choice.chosen
                                    maxWidth: group.width - x
                                    onClicked: map.centrePath = map.pathOf(choice.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Item {
        id: field
        anchors.left: side.right
        anchors.leftMargin: map.app.scaledSize(20)
        anchors.right: parent.right
        height: parent.height
        clip: true

        readonly property real cx: width / 2
        readonly property real cy: height / 2 - map.app.scaledSize(10)
        // Room left at the sides for a name written beside its dot.
        readonly property real radius: Math.max(map.app.scaledSize(80),
            Math.min(width / 2 - map.app.scaledSize(210), height / 2 - map.app.scaledSize(80), map.app.scaledSize(260)))

        Text {
            visible: map.centre < 0
            anchors.centerIn: parent
            width: Math.min(parent.width, map.app.scaledSize(360))
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: qsTr("Place a piece on a beat to see it here.")
            color: map.app.mutedColor
            font.family: "IBM Plex Mono"
            font.pixelSize: map.app.scaledSize(12)
        }

        // The lines first, under the dots.
        Repeater {
            model: map.neighbours
            Rectangle {
                required property int index
                readonly property real angle: map.turn + index * 2 * Math.PI / map.neighbours.length
                x: field.cx
                y: field.cy - height / 2
                width: field.radius
                height: Math.max(1, map.app.scaledSize(1.5))
                transformOrigin: Item.Left
                rotation: angle * 180 / Math.PI
                antialiasing: true
                color: map.app.mutedColor
                opacity: 0.55
            }
        }

        Repeater {
            model: map.neighbours

            Item {
                id: around
                required property int index
                required property int modelData
                readonly property real angle: map.turn + index * 2 * Math.PI / map.neighbours.length
                readonly property real px: field.cx + Math.cos(angle) * field.radius
                readonly property real py: field.cy + Math.sin(angle) * field.radius
                // Written on the side away from the centre.
                readonly property string side: Math.abs(Math.cos(angle)) >= 0.35
                    ? (Math.cos(angle) > 0 ? "right" : "left")
                    : (Math.sin(angle) < 0 ? "above" : "below")
                readonly property bool lit: aroundArea.containsMouse
                readonly property int dot: map.app.scaledSize(12)
                readonly property int gap: map.app.scaledSize(10)

                objectName: "mapNeighbour"
                property string title: map.titleOf(modelData)

                Rectangle {
                    x: around.px - width / 2
                    y: around.py - height / 2
                    width: around.dot
                    height: around.dot
                    radius: width / 2
                    color: around.lit ? map.app.textColor : map.app.mutedColor
                }
                Rectangle {
                    x: aroundLabel.x - map.app.scaledSize(4)
                    y: aroundLabel.y - map.app.scaledSize(2)
                    width: aroundLabel.width + map.app.scaledSize(8)
                    height: aroundLabel.height + map.app.scaledSize(4)
                    radius: map.app.scaledSize(4)
                    color: map.app.pageColor
                }
                Column {
                    id: aroundLabel
                    x: around.side === "right" ? around.px + around.dot / 2 + around.gap
                     : around.side === "left" ? around.px - around.dot / 2 - around.gap - width
                     : around.px - width / 2
                    y: around.side === "above" ? around.py - around.dot / 2 - around.gap - height
                     : around.side === "below" ? around.py + around.dot / 2 + around.gap
                     : around.py - height / 2
                    Text {
                        anchors.right: around.side === "left" ? parent.right : undefined
                        anchors.horizontalCenter: around.side === "above" || around.side === "below" ? parent.horizontalCenter : undefined
                        text: map.titleOf(around.modelData)
                        color: map.app.textColor
                        font.family: "IBM Plex Mono"
                        font.pixelSize: map.app.scaledSize(13)
                    }
                    Text {
                        anchors.right: around.side === "left" ? parent.right : undefined
                        anchors.horizontalCenter: around.side === "above" || around.side === "below" ? parent.horizontalCenter : undefined
                        text: map.stepOf(around.modelData)
                        color: map.app.mutedColor
                        font.family: "IBM Plex Mono"
                        font.pixelSize: map.app.scaledSize(11)
                    }
                }
                MouseArea {
                    id: aroundArea
                    x: Math.min(around.px - around.dot / 2, aroundLabel.x) - map.app.scaledSize(4)
                    y: Math.min(around.py - around.dot / 2, aroundLabel.y) - map.app.scaledSize(4)
                    width: Math.max(around.px + around.dot / 2, aroundLabel.x + aroundLabel.width) - x + map.app.scaledSize(4)
                    height: Math.max(around.py + around.dot / 2, aroundLabel.y + aroundLabel.height) - y + map.app.scaledSize(4)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: map.centrePath = map.pathOf(around.modelData)
                    onDoubleClicked: map.openRequested(map.pathOf(around.modelData))
                }
            }
        }

        Item {
            id: middle
            visible: map.centre >= 0
            readonly property int dot: map.app.scaledSize(24)

            Rectangle {
                x: field.cx - width / 2
                y: field.cy - height / 2
                width: middle.dot
                height: middle.dot
                radius: width / 2
                color: map.accent
            }
            // The page's colour behind the centre's name, so a line passing
            // close under it never runs through the words.
            Rectangle {
                x: middleLabel.x - map.app.scaledSize(6)
                y: middleLabel.y - map.app.scaledSize(2)
                width: middleLabel.width + map.app.scaledSize(12)
                height: middleLabel.height + map.app.scaledSize(4)
                radius: map.app.scaledSize(4)
                color: map.app.pageColor
            }
            Column {
                id: middleLabel
                objectName: "mapCentre"
                property string title: map.titleOf(map.centre)
                x: field.cx - width / 2
                y: field.cy + middle.dot / 2 + map.app.scaledSize(10)
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: middleLabel.title
                    color: map.app.textColor
                    font.family: "IBM Plex Mono"
                    font.pixelSize: map.app.scaledSize(14)
                    font.weight: Font.DemiBold
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: map.stepOf(map.centre)
                    color: map.app.mutedColor
                    font.family: "IBM Plex Mono"
                    font.pixelSize: map.app.scaledSize(11)
                }
            }
            MouseArea {
                x: Math.min(field.cx - middle.dot / 2, middleLabel.x) - map.app.scaledSize(4)
                y: field.cy - middle.dot / 2 - map.app.scaledSize(4)
                width: Math.max(middle.dot, middleLabel.width) + map.app.scaledSize(8)
                height: middleLabel.y + middleLabel.height - y + map.app.scaledSize(4)
                cursorShape: Qt.PointingHandCursor
                onClicked: if (map.pathOf(map.centre).length > 0) map.openRequested(map.pathOf(map.centre))
            }
        }

        Text {
            visible: map.centre >= 0 && map.neighbours.length === 0
            x: field.cx - width / 2
            y: middleLabel.y + middleLabel.height + map.app.scaledSize(18)
            width: Math.min(field.width - map.app.scaledSize(20), map.app.scaledSize(340))
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: qsTr("No links yet. Write [[Note name]] in this note to link another.")
            color: map.app.mutedColor
            font.family: "IBM Plex Mono"
            font.pixelSize: map.app.scaledSize(12)
        }

        Text {
            visible: map.centre >= 0
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTr("Click a note to put it in the centre · click the centre to open it")
            elide: Text.ElideRight
            width: Math.min(implicitWidth, parent.width)
            color: map.app.mutedColor
            opacity: 0.8
            font.family: "IBM Plex Mono"
            font.pixelSize: map.app.scaledSize(11)
        }
    }
}
