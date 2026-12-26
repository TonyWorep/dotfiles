import QtQuick
import QtQuick.Effects

// A rounded panel that shows the blurred wallpaper behind it.
// It must be a direct child of the full-screen root item, because its
// x and y are used to find the matching piece of the wallpaper.
Item {
    id: glass

    property Item backdrop
    property real radius: 16
    property color tint: "#1e1e2e"
    property real tintOpacity: 0.5
    property color borderColor: Qt.rgba(1, 1, 1, 0.14)
    property real borderWidth: 1
    default property alias content: inner.data

    ShaderEffectSource {
        id: piece
        anchors.fill: parent
        visible: false
        sourceItem: glass.backdrop
        sourceRect: Qt.rect(glass.x, glass.y, glass.width, glass.height)
    }

    Rectangle {
        id: roundMask
        anchors.fill: parent
        radius: glass.radius
        visible: false
        layer.enabled: true
        layer.smooth: true
    }

    MultiEffect {
        anchors.fill: parent
        source: piece
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: roundMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: Qt.alpha(glass.tint, glass.tintOpacity)
        border.width: glass.borderWidth
        border.color: glass.borderColor
        Behavior on border.color { ColorAnimation { duration: 180 } }
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
