import QtQuick

// Glass pill that shows the current choice. Clicking it opens a list.
// With only one choice it is just a label.
Item {
    id: picker

    // The full-screen root item and the blurred wallpaper
    property Item screen
    property Item backdrop

    property var entries: []
    property int current: 0
    property bool opensUp: false
    property string align: "center"
    property url icon: ""
    property real u: 1
    property real radius: 16
    property color tint
    property real tintOpacity
    property color textColor: "white"
    property color accent: "white"
    property string fontFamily
    property bool open: false
    readonly property bool canChoose: entries.length > 1
    readonly property real pillWidth: row.implicitWidth + 36 * u
    property real pillHeight: 44 * u
    signal chosen()

    // Set by the user of this component: position of the pill on screen
    property real pillX
    property real pillY

    anchors.fill: parent

    function pick(i) {
        current = i
        open = false
        chosen()
    }

    // Click anywhere else to close the list
    MouseArea {
        anchors.fill: parent
        enabled: picker.open
        visible: picker.open
        onClicked: { picker.open = false; picker.chosen() }
    }

    Glass {
        id: pill
        x: picker.pillX
        y: picker.pillY
        width: picker.pillWidth
        height: picker.pillHeight
        backdrop: picker.backdrop
        radius: Math.min(picker.radius, height / 2)
        tint: picker.tint
        tintOpacity: picker.tintOpacity
        activeFocusOnTab: picker.canChoose
        borderColor: picker.canChoose && (pillArea.containsMouse || activeFocus || picker.open)
                     ? picker.accent : Qt.rgba(1, 1, 1, 0.14)

        Keys.onReturnPressed: if (picker.canChoose) picker.open = !picker.open
        Keys.onSpacePressed: if (picker.canChoose) picker.open = !picker.open
        Keys.onEscapePressed: { picker.open = false; picker.chosen() }
        Keys.onUpPressed: if (picker.canChoose) picker.current = (picker.current + picker.entries.length - 1) % picker.entries.length
        Keys.onDownPressed: if (picker.canChoose) picker.current = (picker.current + 1) % picker.entries.length

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 10 * picker.u

            Image {
                visible: picker.icon != ""
                anchors.verticalCenter: parent.verticalCenter
                width: 18 * picker.u
                height: width
                source: picker.icon
                mipmap: true
                opacity: 0.85
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: picker.entries[picker.current] ?? ""
                textFormat: Text.PlainText
                color: picker.textColor
                font.family: picker.fontFamily
                font.pixelSize: 18 * picker.u
                font.weight: Font.Medium
            }
            Image {
                visible: picker.canChoose
                anchors.verticalCenter: parent.verticalCenter
                width: 16 * picker.u
                height: width
                source: picker.opensUp ? "../icons/chevron-up.png" : "../icons/chevron-down.png"
                mipmap: true
                opacity: 0.7
                rotation: picker.open ? 180 : 0
                Behavior on rotation { NumberAnimation { duration: 160 } }
            }
        }

        MouseArea {
            id: pillArea
            anchors.fill: parent
            enabled: picker.canChoose
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { pill.forceActiveFocus(); picker.open = !picker.open }
        }
    }

    Glass {
        id: list
        readonly property real pad: 6 * picker.u
        width: Math.max(pill.width, column.widest + 2 * pad)
        height: column.height + 2 * pad
        x: picker.align === "right" ? pill.x + pill.width - width
         : picker.align === "left" ? pill.x
         : pill.x + (pill.width - width) / 2
        y: picker.opensUp ? pill.y - height - 10 * picker.u
                          : pill.y + pill.height + 10 * picker.u
        backdrop: picker.backdrop
        radius: picker.radius
        tint: picker.tint
        tintOpacity: Math.min(1, picker.tintOpacity + 0.3)
        visible: opacity > 0
        opacity: picker.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }

        Column {
            id: column
            x: list.pad
            y: list.pad
            width: list.width - 2 * list.pad
            property real widest: 0

            Repeater {
                model: picker.entries
                Rectangle {
                    id: entry
                    required property int index
                    required property string modelData
                    readonly property bool selected: index === picker.current
                    width: column.width
                    height: 42 * picker.u
                    radius: Math.max(0, picker.radius - list.pad)
                    color: entryArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

                    Text {
                        id: entryText
                        anchors.verticalCenter: parent.verticalCenter
                        x: 14 * picker.u
                        text: entry.modelData
                        textFormat: Text.PlainText
                        color: entry.selected ? picker.accent : picker.textColor
                        font.family: picker.fontFamily
                        font.pixelSize: 17 * picker.u
                        font.weight: entry.selected ? Font.DemiBold : Font.Normal
                        onImplicitWidthChanged: column.widest = Math.max(column.widest, implicitWidth + 60 * picker.u)
                        Component.onCompleted: column.widest = Math.max(column.widest, implicitWidth + 60 * picker.u)
                    }
                    Image {
                        visible: entry.selected
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 14 * picker.u
                        width: 16 * picker.u
                        height: width
                        source: "../icons/check.png"
                        mipmap: true
                    }
                    MouseArea {
                        id: entryArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: picker.pick(entry.index)
                    }
                }
            }
        }
    }
}
