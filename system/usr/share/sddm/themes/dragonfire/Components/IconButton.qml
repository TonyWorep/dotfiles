import QtQuick

// Round glass button with an icon. Its label appears above it on hover.
Glass {
    id: button

    property url icon
    property string label
    property real u: 1
    property color textColor: "white"
    property color accent: "white"
    property string fontFamily
    readonly property bool lit: area.containsMouse || activeFocus
    signal clicked()

    width: 52 * u
    height: 52 * u
    activeFocusOnTab: true
    borderColor: lit ? accent : Qt.rgba(1, 1, 1, 0.14)

    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()

    Image {
        anchors.centerIn: parent
        width: 22 * button.u
        height: width
        source: button.icon
        mipmap: true
        opacity: button.lit ? 1 : 0.8
        scale: area.pressed ? 0.88 : 1
        Behavior on scale { NumberAnimation { duration: 90 } }
    }

    Text {
        anchors.bottom: parent.top
        anchors.bottomMargin: 10 * button.u
        anchors.left: parent.left
        text: button.label
        color: button.textColor
        font.family: button.fontFamily
        font.pixelSize: 15 * button.u
        font.weight: Font.Medium
        opacity: button.lit ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
