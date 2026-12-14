pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

Item {
    id: root

    property var values: []
    property Component delegate
    property int maxVisible: 5
    property int minRows: 1
    property int rowPadding: Utils.s(Tokens.spacing.small)
    property int rowHeight: Utils.s(Tokens.iconSize.xxl) + rowPadding * 2
    property int rowSpacing: Utils.s(Tokens.spacing.medium)
    property int indicatorWidth: Utils.s(3)
    property int indicatorHeight: Utils.s(18)
    property int indicatorInset: Utils.s(4)

    property alias currentIndex: list.currentIndex
    readonly property alias view: list
    readonly property int count: list.count
    readonly property int step: rowHeight + rowSpacing
    readonly property int visibleRows: Math.max(minRows, Math.min(values.length, maxVisible))
    readonly property var currentValue: currentIndex >= 0 && currentIndex < values.length ? values[currentIndex] : null

    default property alias empty: emptyHost.data

    signal activated(int index)

    implicitHeight: visibleRows * rowHeight + Math.max(0, visibleRows - 1) * rowSpacing

    function move(delta) {
        if (count <= 0)
            return;
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + delta));
    }

    function activateCurrent() {
        if (currentIndex >= 0 && currentIndex < values.length)
            activated(currentIndex);
    }

    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Down:
            move(1);
            return true;
        case Qt.Key_Up:
            move(-1);
            return true;
        case Qt.Key_PageDown:
            move(maxVisible);
            return true;
        case Qt.Key_PageUp:
            move(-maxVisible);
            return true;
        }
        return false;
    }

    onValuesChanged: Qt.callLater(list.resetSelection)

    ListView {
        id: list
        anchors.fill: parent
        clip: true
        spacing: root.rowSpacing
        boundsBehavior: Flickable.StopAtBounds
        currentIndex: 0
        highlightFollowsCurrentItem: false
        model: ScriptModel {
            values: root.values
        }
        delegate: root.delegate

        readonly property int rowHeight: root.rowHeight
        readonly property int rowPadding: root.rowPadding
        readonly property int indicatorInset: root.indicatorInset
        readonly property int step: root.step
        property bool indicatorInitialized: false

        signal activated(int index)

        function retargetIndicator(animate) {
            if (currentIndex < 0 || currentIndex >= count || width <= 0)
                return;
            const x1 = root.indicatorInset;
            const x2 = x1 + root.indicatorWidth;
            const y1 = currentIndex * step + (root.rowHeight - root.indicatorHeight) / 2;
            const y2 = y1 + root.indicatorHeight;
            if (animate && indicatorInitialized) {
                selectionIndicator.moveTo(x1, y1, x2, y2);
            } else {
                selectionIndicator.snapTo(x1, y1, x2, y2);
                indicatorInitialized = true;
            }
        }

        function resetSelection() {
            if (count <= 0)
                return;
            currentIndex = 0;
            positionViewAtBeginning();
            retargetIndicator(false);
        }

        function scrollBy(dir) {
            const max = Math.max(0, contentHeight - height);
            const target = (Math.round(contentY / step) + dir) * step;
            contentY = Math.max(0, Math.min(max, target));
        }

        onActivated: index => root.activated(index)

        onCurrentIndexChanged: {
            if (currentIndex < 0)
                return;
            positionViewAtIndex(currentIndex, ListView.Contain);
            retargetIndicator(true);
        }
        onCountChanged: Qt.callLater(resetSelection)
        onWidthChanged: retargetIndicator(false)
        Component.onCompleted: retargetIndicator(false)

        StretchBar2D {
            id: selectionIndicator
            parent: list.contentItem
            z: 2
            color: Colors.primary
            radius: root.indicatorWidth / 2
            visible: list.count > 0 && list.currentIndex >= 0 && list.indicatorInitialized
        }
    }

    Item {
        id: emptyHost
        anchors.fill: parent
        visible: list.count === 0
    }
}
