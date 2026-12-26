import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit

// Password popup for apps that need admin rights (a polkit agent).
ShellRoot {
    id: root

    readonly property color glass: "#bf1e1e2e"
    readonly property color row: "#8045475a"
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#a6adc8"
    readonly property color overlay: "#7f849c"
    readonly property color accent: "#cba6f7"
    readonly property color red: "#f38ba8"
    readonly property color crust: "#11111b"
    readonly property string font: "JetBrainsMono Nerd Font"

    PolkitAgent {
        id: agent
        onIsRegisteredChanged: if (!isRegistered) console.warn("Not registered. Is another polkit agent running?")
    }

    // Exists only while something asks for your password
    LazyLoader {
        active: agent.isActive

        PanelWindow {
            id: win

            readonly property AuthFlow flow: agent.flow
            readonly property bool ready: flow !== null && flow.isResponseRequired
            property bool wrong: false

            function submit() {
                if (!ready || input.text === "")
                    return
                wrong = false
                flow.submit(input.text)
                input.text = ""
            }
            function cancel() {
                if (flow)
                    flow.cancelAuthenticationRequest()
            }

            // No anchors: the compositor centres it on the active monitor
            implicitWidth: 440
            implicitHeight: content.implicitHeight + 40
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "polkit"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Connections {
                target: win.flow
                function onAuthenticationFailed() {
                    win.wrong = true
                    shake.restart()
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: 12
                color: root.glass
            }

            Column {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 20
                spacing: 16

                Row {
                    width: parent.width
                    spacing: 14

                    Rectangle {
                        id: badge
                        width: 40
                        height: 40
                        radius: 8
                        color: root.row
                        Text {
                            anchors.centerIn: parent
                            text: "󰌾"
                            color: win.wrong ? root.red : root.accent
                            font.family: root.font
                            font.pixelSize: 20
                        }
                    }
                    Column {
                        width: parent.width - badge.width - parent.spacing
                        spacing: 4
                        Text {
                            text: "Godkjenning kreves"
                            color: root.text
                            font.family: root.font
                            font.pixelSize: 16
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: win.flow ? win.flow.message : ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: root.subtext
                            font.family: root.font
                            font.pixelSize: 13
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 44

                    Rectangle {
                        id: field
                        width: parent.width
                        height: parent.height
                        radius: 8
                        color: root.row
                        border.width: 1
                        border.color: win.wrong ? root.red : root.accent

                        TextInput {
                            id: input
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            focus: true
                            echoMode: win.flow && win.flow.responseVisible ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "●"
                            color: root.text
                            selectionColor: root.accent
                            selectedTextColor: root.crust
                            font.family: root.font
                            font.pixelSize: 15
                            font.letterSpacing: echoMode === TextInput.Password ? 3 : 0
                            onTextEdited: win.wrong = false
                            onAccepted: win.submit()
                            Keys.onEscapePressed: win.cancel()
                        }
                        Text {
                            anchors.fill: input
                            verticalAlignment: Text.AlignVCenter
                            visible: input.text === ""
                            text: win.wrong ? "Feil passord, prøv igjen" : win.ready ? "Passord" : "Sjekker …"
                            color: win.wrong ? root.red : root.overlay
                            font.family: root.font
                            font.pixelSize: 15
                        }
                    }

                    SequentialAnimation {
                        id: shake
                        NumberAnimation { target: field; property: "x"; to: -8; duration: 50 }
                        NumberAnimation { target: field; property: "x"; to: 8; duration: 80 }
                        NumberAnimation { target: field; property: "x"; to: -5; duration: 70 }
                        NumberAnimation { target: field; property: "x"; to: 0; duration: 60 }
                    }
                }

                Row {
                    anchors.right: parent.right
                    spacing: 8

                    component Button: Rectangle {
                        id: button
                        property string label
                        property bool primary: false
                        signal clicked()
                        width: caption.implicitWidth + 32
                        height: 36
                        radius: 8
                        color: primary ? root.accent : root.row
                        opacity: !enabled ? 0.5 : mouse.containsMouse ? 0.85 : 1
                        Text {
                            id: caption
                            anchors.centerIn: parent
                            text: button.label
                            color: button.primary ? root.crust : root.text
                            font.family: root.font
                            font.pixelSize: 14
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: button.clicked()
                        }
                    }

                    Button { label: "Avbryt"; onClicked: win.cancel() }
                    Button {
                        label: "Godkjenn"
                        primary: true
                        enabled: win.ready && input.text !== ""
                        onClicked: win.submit()
                    }
                }
            }
        }
    }
}
