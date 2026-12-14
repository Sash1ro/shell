pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.services

Item {
    id: root

    property var values: []
    property Component delegate
    property int columns: 4
    property int visibleRows: 3
    property int spacing: Utils.s(Tokens.spacing.normal)
    property int itemWidth: Utils.s(256)
    property int itemHeight: Math.round(itemWidth * 9 / 16)
    property real indicatorRadius: Utils.s(Tokens.radius.medium)
    property var initialIndex: values => 0

    property alias currentIndex: grid.currentIndex
    readonly property alias view: grid
    readonly property int count: grid.count
    readonly property var currentValue: currentIndex >= 0 && currentIndex < values.length ? values[currentIndex] : null

    default property alias empty: emptyHost.data

    signal activated(int index)

    clip: true
    implicitWidth: columns * grid.cellWidth - spacing
    implicitHeight: visibleRows * grid.cellHeight - spacing

    function activate(index) {
        currentIndex = index;
        activated(index);
    }

    function activateCurrent() {
        if (currentIndex >= 0 && currentIndex < values.length)
            activated(currentIndex);
    }

    function scrollBy(dir) {
        const max = Math.max(0, grid.contentHeight - grid.height);
        grid.contentY = Math.max(0, Math.min(max, grid.contentY + dir * grid.cellHeight));
    }

    function navigate(dx, dy) {
        const n = values.length;
        if (n === 0)
            return;
        const start = currentIndex < 0 ? 0 : currentIndex;
        currentIndex = Math.max(0, Math.min(n - 1, start + dx + dy * columns));
        grid.positionViewAtIndex(currentIndex, GridView.Contain);
    }

    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Left:
            navigate(-1, 0);
            return true;
        case Qt.Key_Right:
            navigate(1, 0);
            return true;
        case Qt.Key_Up:
            navigate(0, -1);
            return true;
        case Qt.Key_Down:
            navigate(0, 1);
            return true;
        case Qt.Key_PageUp:
            navigate(0, -visibleRows);
            return true;
        case Qt.Key_PageDown:
            navigate(0, visibleRows);
            return true;
        }
        return false;
    }

    function selectInitial() {
        if (values.length === 0) {
            grid.currentIndex = -1;
            return;
        }
        const raw = typeof initialIndex === "function" ? Number(initialIndex(values)) : 0;
        const idx = Math.max(0, Math.min(values.length - 1, isNaN(raw) ? 0 : raw));
        grid.currentIndex = idx;
        grid.positionViewAtIndex(idx, GridView.Center);
        Qt.callLater(grid.retargetIndicator);
    }

    onValuesChanged: Qt.callLater(selectInitial)
    Component.onCompleted: selectInitial()

    GridView {
        id: grid
        x: 0
        y: 0
        width: root.columns * cellWidth
        height: root.visibleRows * cellHeight
        cellWidth: root.itemWidth + root.spacing
        cellHeight: root.itemHeight + root.spacing
        clip: true
        cacheBuffer: cellHeight
        boundsBehavior: Flickable.StopAtBounds
        activeFocusOnTab: false
        keyNavigationEnabled: false
        currentIndex: 0
        model: root.values
        delegate: root.delegate

        property bool indicatorInitialized: false

        function retargetIndicator() {
            const item = itemAtIndex(currentIndex);
            if (!item)
                return;
            const x = item.x;
            const y = item.y;
            if (!indicatorInitialized) {
                selectionIndicator.snapTo(x, y, x + root.itemWidth, y + root.itemHeight);
                indicatorInitialized = true;
            } else {
                selectionIndicator.moveTo(x, y, x + root.itemWidth, y + root.itemHeight);
            }
        }

        onCurrentIndexChanged: Qt.callLater(retargetIndicator)

        StretchBar2D {
            id: selectionIndicator
            parent: grid.contentItem
            z: 2
            color: "transparent"
            border.width: Utils.s(2)
            border.color: Colors.primary
            radius: root.indicatorRadius
            visible: grid.count > 0 && grid.currentIndex >= 0
        }
    }

    Item {
        id: emptyHost
        anchors.fill: parent
        visible: grid.count === 0
    }
}
