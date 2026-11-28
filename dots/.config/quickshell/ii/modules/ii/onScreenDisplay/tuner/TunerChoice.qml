pragma ComponentBehavior: Bound
import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets

/**
 * The Tuner's body for one choice out of several (the tiling engine): every option on a strip
 * that slides under the beam, the current one lit, the neighbours fading out to the sides. It is
 * TunerSwitch with more than two detents, and it loops: the strip holds the options three times
 * over, follows `position` (which grows by one per step and never wraps), and once a slide ends
 * folds back onto the identical middle copy, so stepping past the last option carries on the same
 * way onto the first.
 */
Item {
    id: root

    required property string label
    required property var options       // [string]
    required property int index         // options[index] is the current one
    required property int position      // +1 per step forward, -1 back; never wraps
    property bool ruler: true

    readonly property int count: Math.max(1, (root.options ?? []).length)
    readonly property int labelY: 8
    readonly property int wordBaseline: root.ruler ? 39 : 54
    readonly property int tickMidY: 52
    readonly property int maxWidth: 360

    function wrap(k: int): int {
        return ((k % root.count) + root.count) % root.count;
    }

    // Distance between neighbouring options: the widest name plus room, rounded to the ruler's
    // 8 px so a tall tick lands under every option.
    property real widest: 0
    function measure(): void {
        let width = 0;
        for (let i = 0; i < probes.count; i++) {
            const item = probes.itemAt(i);
            if (item)
                width = Math.max(width, item.implicitWidth);
        }
        root.widest = width;
        root.settled = true;
    }
    readonly property int gap: Math.max(48, Math.ceil((root.widest + 28) / 8) * 8)
    readonly property int viewWidth: Math.min(root.maxWidth,
        Math.round(Math.max(root.gap * 2.6, labelMeasure.implicitWidth + 24)))

    // Which copy of which option sits under the beam. Starts on `index` and then only moves by
    // the steps `position` reports, so a slide always goes the way the key went. Set by hand,
    // not bound: a binding could catch up with `position` before onPositionChanged reads it.
    property int slot: 0
    property int lastPosition: 0
    readonly property int selectedIndex: root.wrap(root.slot)
    Component.onCompleted: {
        root.slot = root.index;
        root.lastPosition = root.position;
    }

    // Slides animate only once the widths are known (else the first measure would slide in
    // from nowhere) and never while folding onto another copy.
    property bool settled: false
    property bool folding: false
    property real shown: root.slot * root.gap
    Behavior on shown {
        enabled: root.settled && !root.folding
        NumberAnimation {
            duration: 550
            easing.type: Easing.OutQuart
        }
    }

    onPositionChanged: {
        root.slot += root.position - root.lastPosition;
        root.lastPosition = root.position;
        // Out past the copies (a long run of presses mid-slide): fold now rather than run dry.
        if (root.slot < 1 - root.count || root.slot > 2 * root.count - 2)
            root.fold();
        foldTimer.restart();
        Qt.callLater(root.resync);
    }

    // The layout can also change behind the keybind's back (Settings), which shows up as an
    // index the steps did not lead to. Walk on to it rather than leave the wrong one lit.
    function resync(): void {
        if (root.selectedIndex === root.index)
            return;
        root.slot += root.wrap(root.index - root.selectedIndex);
    }

    // Swap onto the matching copy in the middle with the animation off: every copy of the
    // current option is drawn lit, so the jump is invisible.
    function fold(): void {
        const folded = root.wrap(root.slot);
        if (folded === root.slot)
            return;
        root.folding = true;
        root.slot = folded;
        root.folding = false;
    }

    Timer {
        id: foldTimer
        interval: 600
        onTriggered: root.fold()
    }

    implicitWidth: root.viewWidth
    implicitHeight: 72

    component Word: StyledText {
        property bool selected: false
        property real size: root.ruler ? (selected ? 18 : 14) : (selected ? 22 : 15)
        property real weightAxis: (root.ruler || selected) ? 700 : 500
        font.pixelSize: size
        // Snapped: each distinct weight would open its own face of the variable font.
        readonly property real weightSnapped: Appearance.font.variableAxes.blend(500, 700, (weightAxis - 500) / 200)
        font.weight: weightSnapped
        font.variableAxes: root.ruler ? Appearance.font.variableAxes.main
            : Object.assign({}, Appearance.font.variableAxes.main, { "wght": weightSnapped })
        font.letterSpacing: size * 0.08
        color: selected ? Appearance.colors.colPrimary : Appearance.colors.colOutline
    }

    // Width probes for the spacing; never shown.
    Repeater {
        id: probes
        model: root.options ?? []

        Word {
            required property string modelData
            visible: false
            selected: true
            text: modelData.toUpperCase()
        }

        onItemAdded: Qt.callLater(root.measure)
        onItemRemoved: Qt.callLater(root.measure)
    }

    StyledText {
        id: labelMeasure
        visible: false
        text: labelText.text
        font.pixelSize: labelText.font.pixelSize
        font.letterSpacing: labelText.font.letterSpacing
        font.capitalization: labelText.font.capitalization
    }

    Item {
        id: viewport
        width: root.viewWidth
        height: parent.height
        clip: true

        StyledText {
            id: labelText
            y: root.labelY
            width: root.viewWidth - 24
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.label
            color: Appearance.colors.colOutline
            font.pixelSize: 10
            font.letterSpacing: 1.6
            font.capitalization: Font.AllUppercase
        }

        Item {
            id: strip
            x: root.viewWidth / 2 - root.shown
            width: 1
            height: parent.height

            // The options three times over: copies -1, 0 and +1 around the middle one.
            Repeater {
                model: root.count * 3

                Word {
                    required property int index
                    readonly property int k: index - root.count
                    readonly property real distance: Math.abs(k * root.gap - root.shown)

                    x: k * root.gap - width / 2
                    y: root.wordBaseline - baselineOffset
                    text: String((root.options ?? [])[root.wrap(k)] ?? "").toUpperCase()
                    selected: root.wrap(k) === root.selectedIndex
                    visible: opacity > 0
                    // Full in the middle, half by the next detent, gone at the edge.
                    opacity: Math.max(0, Math.min(1, (root.viewWidth / 2 - distance) / (root.gap * 0.6)))

                    Behavior on size {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on weightAxis {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                        }
                    }
                }
            }

            // Only the ticks in view, on the 8 px grid of the strip; the tall ones are the
            // options' detents.
            Repeater {
                model: root.ruler ? Math.ceil(root.viewWidth / 8) + 4 : 0

                TunerTick {
                    required property int index
                    readonly property int tickX: (Math.floor((root.shown - root.viewWidth / 2) / 8) - 1 + index) * 8

                    distance: tickX - root.shown
                    x: tickX - 1
                    midY: root.tickMidY
                    baseHeight: (((tickX % root.gap) + root.gap) % root.gap) === 0 ? 10 : 5
                    edgeOpacity: {
                        const xv = root.viewWidth / 2 + distance;
                        return Math.max(0, Math.min(1, Math.min(xv, root.viewWidth - xv) / 14));
                    }
                }
            }
        }

        TunerBeam {
            visible: root.ruler
            x: root.viewWidth / 2 - width / 2
            y: root.tickMidY - height / 2
            width: 28
            height: 22
            color: Appearance.colors.colPrimary
        }
    }
}
