import QtQuick
import QtQuick.Effects
import "Components"

Item {
    id: root

    // Shared by all screens, see shell.qml
    required property var lock
    readonly property var config: lock.config

    // Everything is sized in units of u, so it looks the same on every screen
    readonly property real u: Math.min(width / 1920, height / 1080) * num(config.Scale, 1)
    readonly property color accent: config.AccentColor || "#cba6f7"
    readonly property color textColor: config.TextColor || "#f5e0dc"
    readonly property color glassColor: config.GlassColor || "#1e1e2e"
    readonly property real glassOpacity: num(config.GlassOpacity, 0.5)
    readonly property real radius: num(config.Radius, 16) * u
    readonly property color errorColor: "#f38ba8"
    readonly property real edge: 40 * u
    // Clock, date, name and password: "left", "center" or "right"
    readonly property string align: config.Align || "center"
    readonly property real sideMargin: width * num(config.SideMargin, 0.08)
    readonly property real shift: num(config.VerticalShift, 0)
    function place(w) {
        return align === "left" ? sideMargin
             : align === "right" ? width - sideMargin - w
             : (width - w) / 2
    }
    readonly property bool failed: lock.failed
    readonly property bool busy: lock.busy

    function num(value, fallback) {
        const n = parseFloat(value)
        return isNaN(n) ? fallback : n
    }

    FontLoader { source: "fonts/Outfit-Regular.ttf" }
    FontLoader { source: "fonts/Outfit-Medium.ttf" }
    FontLoader { source: "fonts/Outfit-SemiBold.ttf" }

    // ---------- Wallpaper ----------
    Rectangle { anchors.fill: parent; color: "#11111b" }

    Item {
        id: wallpaper
        anchors.fill: parent
        clip: true
        Image {
            readonly property real ratio: implicitHeight > 0 ? implicitWidth / implicitHeight : 1
            width: Math.max(parent.width, parent.height * ratio)
            height: width / ratio
            x: (parent.width - width) * root.num(config.BackgroundFocus, 0.5)
            y: (parent.height - height) / 2
            source: lock.background || ""
            asynchronous: false
            smooth: true
            mipmap: true
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0.067, 0.067, 0.106, root.num(config.Dim, 0.25))
        }
    }

    // Blurred copy of the wallpaper. Never shown itself, the glass panels cut pieces from it.
    MultiEffect {
        id: blurred
        anchors.fill: parent
        source: wallpaper
        visible: false
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: 64
        blurMultiplier: root.u
    }

    MouseArea { anchors.fill: parent; onClicked: password.forceActiveFocus() }

    // ---------- Clock ----------
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            const now = new Date()
            const loc = Qt.locale(config.Locale || "")
            clock.text = now.toLocaleTimeString(loc, config.TimeFormat || "HH:mm")
            const d = now.toLocaleDateString(loc, config.DateFormat || "dddd, d. MMMM")
            date.text = d.charAt(0).toUpperCase() + d.slice(1)
        }
    }
    Text {
        id: clock
        // The digits have some empty space on their sides, so line up the ink instead
        x: root.place(width) + (root.align === "left" ? -10 : root.align === "right" ? 10 : 0) * root.u
        y: root.height * (0.15 + root.shift)
        color: root.textColor
        font.family: config.ClockFont || "Outfit"
        font.pixelSize: 190 * root.u
        font.weight: Font.DemiBold
        font.features: { "tnum": 1 }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowColor: "#11111b"; shadowOpacity: 0.55
            shadowBlur: 1.0; shadowVerticalOffset: 4 * root.u
        }
    }
    Text {
        id: date
        x: root.place(width)
        anchors.top: clock.bottom
        anchors.topMargin: -14 * root.u
        color: root.textColor
        font.family: config.Font || "Outfit"
        font.pixelSize: 34 * root.u
        font.weight: Font.Medium
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowColor: "#11111b"; shadowOpacity: 0.7
            shadowBlur: 0.8; shadowVerticalOffset: 2 * root.u
        }
    }

    // ---------- Password ----------
    Glass {
        id: field
        property real shake: 0
        width: 380 * root.u
        height: 60 * root.u
        x: root.place(width) + shake
        y: root.height * (0.53 + root.shift)
        backdrop: blurred
        radius: root.radius
        tint: root.glassColor
        tintOpacity: root.glassOpacity
        borderWidth: Math.max(1, 1.5 * root.u)
        borderColor: root.failed ? root.errorColor
                   : password.activeFocus || password.text !== "" ? Qt.alpha(root.accent, 0.8) : Qt.rgba(1, 1, 1, 0.14)

        TextInput {
            id: password
            anchors.fill: parent
            anchors.leftMargin: 22 * root.u
            anchors.rightMargin: 64 * root.u
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            activeFocusOnTab: true
            echoMode: TextInput.Password
            passwordCharacter: "●"
            color: root.textColor
            selectionColor: root.accent
            selectedTextColor: "#11111b"
            font.family: config.Font || "Outfit"
            font.pixelSize: 20 * root.u
            font.letterSpacing: text === "" ? 0 : 3 * root.u
            readOnly: root.busy
            onTextEdited: { root.lock.password = text; root.lock.failed = false }
            onAccepted: root.lock.submit()
            Keys.onEscapePressed: root.lock.password = ""
            Keys.onPressed: event => root.lock.watchCapsLock(event)
        }
        Text {
            anchors.fill: password
            verticalAlignment: Text.AlignVCenter
            visible: password.text === ""
            text: config.PasswordText || "Password"
            color: root.textColor
            opacity: 0.65
            font.family: config.Font || "Outfit"
            font.pixelSize: 20 * root.u
        }
        Rectangle {
            id: go
            readonly property real gap: 8 * root.u
            anchors.right: parent.right
            anchors.rightMargin: gap
            anchors.verticalCenter: parent.verticalCenter
            width: field.height - 2 * gap
            height: width
            radius: Math.max(0, root.radius - gap)
            color: password.text !== "" ? root.accent : Qt.rgba(1, 1, 1, 0.1)
            opacity: root.busy ? 0.5 : 1
            Behavior on color { ColorAnimation { duration: 180 } }
            Image {
                anchors.centerIn: parent
                width: 20 * root.u
                height: width
                source: "icons/arrow-right.png"
                mipmap: true
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1
                    brightness: 0
                    colorizationColor: password.text !== "" ? "#11111b" : root.textColor
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { password.forceActiveFocus(); root.lock.submit() }
            }
        }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: field; property: "shake"; to: -12 * root.u; duration: 50 }
            NumberAnimation { target: field; property: "shake"; to: 12 * root.u; duration: 80 }
            NumberAnimation { target: field; property: "shake"; to: -7 * root.u; duration: 70 }
            NumberAnimation { target: field; property: "shake"; to: 0; duration: 60 }
        }
    }

    // Wrong password or Caps Lock
    Glass {
        readonly property string message: root.failed ? (root.lock.reason || config.WrongPasswordText || "Wrong password")
                                        : root.lock.capsLock ? (config.CapsLockText || "Caps Lock is on") : ""
        onMessageChanged: if (message !== "") note.text = message
        width: note.implicitWidth + 28 * root.u
        height: 34 * root.u
        x: root.place(width)
        y: root.height * (0.53 + root.shift) + field.height + 14 * root.u
        backdrop: blurred
        radius: Math.min(root.radius, height / 2)
        tint: root.glassColor
        tintOpacity: Math.min(1, root.glassOpacity + 0.2)
        opacity: message !== "" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Text {
            id: note
            anchors.centerIn: parent
            color: root.failed ? root.errorColor : "#f9e2af"
            font.family: config.Font || "Outfit"
            font.pixelSize: 16 * root.u
            font.weight: Font.Medium
        }
    }

    // ---------- Sleep, restart, shut down ----------
    Repeater {
        model: [
            { icon: "icons/moon.png", label: config.SleepText || "Sleep", confirm: false, command: ["systemctl", "suspend"] },
            { icon: "icons/rotate-cw.png", label: config.RestartText || "Restart", confirm: true, command: ["systemctl", "reboot"] },
            { icon: "icons/power.png", label: config.ShutdownText || "Shut down", confirm: true, command: ["systemctl", "poweroff"] }
        ]
        IconButton {
            id: powerButton
            required property int index
            required property var modelData
            property bool armed: false
            u: root.u
            x: root.edge + index * (width + 12 * root.u)
            y: root.height - root.edge - height
            backdrop: blurred
            radius: root.radius
            tint: root.glassColor
            tintOpacity: root.glassOpacity
            textColor: root.textColor
            accent: root.accent
            fontFamily: config.Font || "Outfit"
            icon: Qt.resolvedUrl(modelData.icon)
            label: armed ? (config.ConfirmText || "Klikk igjen") : modelData.label
            // Your programs are still open, so restart and shut down need a second click
            onClicked: {
                if (modelData.confirm && !armed) {
                    armed = true
                } else {
                    armed = false
                    password.forceActiveFocus()
                    root.lock.run(modelData.command)
                }
            }
            Timer {
                interval: 3000
                running: powerButton.armed
                onTriggered: { powerButton.armed = false; password.forceActiveFocus() }
            }
        }
    }

    // ---------- Your name, above the password ----------
    Glass {
        width: nameText.implicitWidth + 36 * root.u
        height: 44 * root.u
        x: root.place(width)
        y: field.y - height - 16 * root.u
        backdrop: blurred
        radius: Math.min(root.radius, height / 2)
        tint: root.glassColor
        tintOpacity: root.glassOpacity
        Text {
            id: nameText
            anchors.centerIn: parent
            text: root.lock.userLabel
            textFormat: Text.PlainText
            color: root.textColor
            font.family: config.Font || "Outfit"
            font.pixelSize: 18 * root.u
            font.weight: Font.Medium
        }
    }

    Connections {
        target: root.lock
        function onPasswordChanged() {
            if (password.text !== root.lock.password)
                password.text = root.lock.password
        }
        function onRejected() { shakeAnim.restart() }
    }

    Component.onCompleted: password.forceActiveFocus()
}
