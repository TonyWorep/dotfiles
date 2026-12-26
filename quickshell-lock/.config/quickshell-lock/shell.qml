import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Lock screen that looks like the SDDM login screen.
// It reads the wallpaper, colours and layout from the SDDM theme that is in use,
// so changing the login theme changes this too. Started by lock.sh.
ShellRoot {
    id: root
    settings.watchFiles: false

    readonly property string themesDir: "/usr/share/sddm/themes/"
    readonly property string theme: Quickshell.env("LOCK_THEME") || ini(sddmConf.text()).Current || "train"
    readonly property string themeDir: theme.startsWith("/") ? theme : themesDir + theme

    function ini(text) {
        const out = {}
        for (const line of (text || "").split("\n")) {
            const m = line.match(/^\s*([A-Za-z]\w*)\s*=\s*(.*?)\s*$/)
            if (m)
                out[m[1]] = m[2].replace(/^"(.*)"$/, "$1")
        }
        return out
    }

    FileView { id: sddmConf; path: "/etc/sddm.conf.d/theme.conf"; blockLoading: true; printErrors: false }
    FileView { id: themeConf; path: root.themeDir + "/theme.conf"; blockLoading: true; printErrors: false }
    FileView { id: passwd; path: "/etc/passwd"; blockLoading: true; printErrors: false }

    QtObject {
        id: shared

        readonly property var config: root.ini(themeConf.text())
        readonly property string background: config.Background ? "file://" + root.themeDir + "/" + config.Background : ""
        readonly property string user: Quickshell.env("USER") || ""
        readonly property string userLabel: {
            const line = (passwd.text() || "").split("\n").find(l => l.startsWith(user + ":"))
            const realName = line ? line.split(":")[4].split(",")[0] : ""
            return realName || user
        }

        property string password: ""
        property string reason: ""
        property bool failed: false
        property bool busy: false
        property bool capsLock: false
        signal rejected()

        function submit() {
            if (busy || password === "")
                return
            failed = false
            reason = ""
            busy = true
            if (!pam.start())
                reject("")
        }
        function reject(why) {
            busy = false
            password = ""
            reason = why
            failed = true
            rejected()
        }
        function run(command) {
            Quickshell.execDetached(command)
        }
        // Wayland doesn't tell us about Caps Lock, but the typed letters do
        function watchCapsLock(event) {
            const t = event.text
            if (t.length === 1 && t.toLowerCase() !== t.toUpperCase())
                capsLock = (t === t.toUpperCase()) !== Boolean(event.modifiers & Qt.ShiftModifier)
            event.accepted = false
        }
    }

    // Checks your password with the same system rules as a text login and swaylock
    PamContext {
        id: pam
        property string info: ""
        config: "login"
        onActiveChanged: if (active) info = ""
        onPamMessage: {
            if (responseRequired)
                respond(shared.password)
            else if (message !== "")
                info = message
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                shared.password = ""
                sessionLock.locked = false
                Qt.exit(10) // tells lock.sh that the password was right
            } else {
                shared.reject(info)
            }
        }
    }

    // If the screen isn't locked by now, give up. lock.sh then starts swaylock instead.
    Timer { interval: 10000; running: sessionLock.locked && !sessionLock.secure; onTriggered: Qt.exit(1) }

    WlSessionLock {
        id: sessionLock
        locked: true

        WlSessionLockSurface {
            color: "#11111b"
            LockView {
                anchors.fill: parent
                lock: shared
            }
        }
    }
}
