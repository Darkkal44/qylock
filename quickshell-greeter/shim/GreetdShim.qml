import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

Item {
    id: shim

    property string themePath: ""
    property string _loadedThemePath: ""
    property var config: ({})
    property bool configReady: false
    property bool previewMode: Quickshell.env("QS_TESTING") === "1"

    // Session metadata kept parallel to sessionModel so ListModel roles match SDDM.
    property var sessionEntries: []

    // Pending greetd login state.
    property string pendingUser: ""
    property string pendingPassword: ""
    property bool hasPendingResponse: false
    property int pendingSessionIndex: 0
    property bool pendingRetryAfterCancel: false
    property bool awaitingResponse: false

    function loadConfig(path) {
        if (path === _loadedThemePath && configReady) {
            return;
        }
        _loadedThemePath = path;

        if (!path) {
            config = {};
            configReady = true;
            return;
        }
        var url = "file://" + path + "/theme.conf";
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                var newConfig = {};
                if ((xhr.status === 200 || xhr.status === 0) && xhr.responseText) {
                    var lines = xhr.responseText.split("\n");
                    for (var i = 0; i < lines.length; i++) {
                        var line = lines[i].trim();
                        if (line.startsWith("[") || line === "" || line.startsWith("#")) continue;
                        var eq = line.indexOf("=");
                        if (eq > 0) {
                            newConfig[line.substring(0, eq).trim()] = line.substring(eq + 1).trim();
                        }
                    }
                }
                config = newConfig;
                configReady = true;
            }
        };
        try {
            xhr.open("GET", url, true);
            xhr.send();
        } catch (e) {
            console.warn("GreetdShim: failed to load theme.conf:", e);
            config = {};
            configReady = true;
        }
    }

    function clearPendingAuth() {
        pendingPassword = "";
        hasPendingResponse = false;
        awaitingResponse = false;
    }

    function stripFieldCodes(execLine) {
        if (!execLine) return "";
        return execLine
            .replace(/%[fFuUdDnNickvm]/g, "")
            .replace(/%%/g, "%")
            .trim();
    }

    function launchPendingSession() {
        if (previewMode || !Greetd.available) {
            console.log("GreetdShim [preview]: would launch session index", pendingSessionIndex);
            return;
        }
        if (Greetd.state !== GreetdState.ReadyToLaunch) {
            console.warn("GreetdShim: launchPendingSession called in state", GreetdState.toString(Greetd.state));
            return;
        }

        var idx = pendingSessionIndex;
        if (idx < 0 || idx >= sessionEntries.length) {
            idx = (internalSessionModel.lastIndex >= 0 && internalSessionModel.lastIndex < sessionEntries.length)
                ? internalSessionModel.lastIndex
                : 0;
        }

        var entry = sessionEntries[idx];
        if (!entry || !entry.exec) {
            console.error("GreetdShim: no executable command for session index", idx);
            Greetd.cancelSession();
            clearPendingAuth();
            shim.sddm.loginFailed();
            return;
        }

        var execCmd = stripFieldCodes(entry.exec);
        var env = [];
        env.push("XDG_SESSION_TYPE=" + (entry.sessionType || "wayland"));

        if (entry.desktopNames && entry.desktopNames !== "") {
            var desktopParts = entry.desktopNames.split(";").filter(function(p) { return p.length > 0; });
            if (desktopParts.length > 0) {
                env.push("XDG_CURRENT_DESKTOP=" + desktopParts.join(":"));
                env.push("XDG_SESSION_DESKTOP=" + desktopParts[0]);
            }
        }

        console.log("GreetdShim: launching session", entry.name, "cmd:", execCmd, "env:", env.join(", "));
        Greetd.launch(["/bin/sh", "-c", execCmd], env);
    }

    property var userModel: ListModel {
        id: internalUserModel
        property string lastUser: ""
        property int lastIndex: 0

        function rowCount() { return count; }
        function index(row, col) { return row; }

        function data(row, role) {
            var item = get(row);
            if (!item) return "";
            if (role === (Qt.UserRole + 1)) return item.name;
            if (role === (Qt.UserRole + 2)) return item.realName;
            if (role === (Qt.UserRole + 3)) return item.icon;
            if (role === (Qt.UserRole + 4)) return item.homeDir;
            return item.name;
        }
    }

    property var sessionModel: ListModel {
        id: internalSessionModel
        property int lastIndex: 0

        function rowCount() { return count; }
        function index(row, col) { return row; }

        function data(row, role) {
            var item = get(row);
            if (!item) return "";
            return item.name;
        }
    }

    // Read system hostname so themes detect a real display manager (isQuickshell === false)
    // and enable their session switcher controls.
    Process {
        id: hostnameReader
        command: ["bash", "-c", "cat /etc/hostname 2>/dev/null || uname -n 2>/dev/null || echo linux"]
        stdout: StdioCollector {
            onStreamFinished: {
                var h = (this.text || "").trim();
                shim.sddm.hostName = h !== "" ? h : "linux";
            }
        }
    }

    // Enumerate human login users (UID 1000..65533 with valid login shell).
    Process {
        id: userEnumerator
        command: [
            "bash", "-c",
            "awk -F: '$3 >= 1000 && $3 < 65534 && $7 !~ /(nologin|false|sync|shutdown|halt)$/ { " +
            "  split($5, g, \",\"); real = (g[1] != \"\" ? g[1] : $1); " +
            "  printf \"%s|||%s|||%s\\n\", $1, real, $6 " +
            "}' /etc/passwd"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                shim.parseUsers(this.text);
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (internalUserModel.count === 0) {
                var fallback = Quickshell.env("QS_DEFAULT_USER") || Quickshell.env("USER") || "user";
                internalUserModel.append({
                    name: fallback,
                    realName: fallback,
                    icon: "",
                    homeDir: "/home/" + fallback
                });
                internalUserModel.lastUser = fallback;
                internalUserModel.lastIndex = 0;
            }
        }
    }

    function parseUsers(output) {
        internalUserModel.clear();
        var preferredUser = (Quickshell.env("QS_DEFAULT_USER") || "").trim();
        var lines = (output || "").trim().split("\n");
        var bestIndex = 0;
        var added = 0;

        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (line === "") continue;
            var parts = line.split("|||");
            if (parts.length < 3 || parts[0] === "") continue;

            var uname = parts[0];
            var realName = parts[1] !== "" ? parts[1] : uname;
            var homeDir = parts[2] !== "" ? parts[2] : ("/home/" + uname);

            internalUserModel.append({
                name: uname,
                realName: realName,
                icon: "",
                homeDir: homeDir
            });

            if (preferredUser !== "" && uname === preferredUser) {
                bestIndex = added;
            }
            added++;
        }

        if (added > 0) {
            internalUserModel.lastIndex = bestIndex;
            internalUserModel.lastUser = internalUserModel.get(bestIndex).name;
        }
    }

    // Enumerate Wayland and X11 desktop sessions with Exec and DesktopNames metadata.
    Process {
        id: sessionEnumerator
        command: [
            "bash", "-c",
            "for dir in /usr/share/wayland-sessions /usr/share/xsessions; do " +
            "  [ -d \"$dir\" ] || continue; " +
            "  stype=\"wayland\"; [ \"$dir\" = \"/usr/share/xsessions\" ] && stype=\"x11\"; " +
            "  for f in \"$dir\"/*.desktop; do " +
            "    [ -f \"$f\" ] || continue; " +
            "    awk -v stype=\"$stype\" -v fname=\"$(basename \"$f\")\" '" +
            "      BEGIN { in_entry=0; name=\"\"; exec=\"\"; tryexec=\"\"; desktop=\"\"; hidden=0; } " +
            "      /^\\[Desktop Entry\\]/ { in_entry=1; next; } " +
            "      /^\\[/ { if (in_entry) in_entry=0; next; } " +
            "      !in_entry { next; } " +
            "      /^Name=/ && name==\"\" { name=substr($0, 6); } " +
            "      /^Exec=/ && exec==\"\" { exec=substr($0, 6); } " +
            "      /^TryExec=/ && tryexec==\"\" { tryexec=substr($0, 9); } " +
            "      /^DesktopNames=/ && desktop==\"\" { desktop=substr($0, 14); } " +
            "      /^(Hidden|NoDisplay)=[Tt][Rr][Uu][Ee]$/ { hidden=1; } " +
            "      END { " +
            "        if (!hidden && name != \"\" && exec != \"\") { " +
            "          printf \"%s|||%s|||%s|||%s|||%s|||%s\\n\", name, fname, exec, desktop, stype, tryexec; " +
            "        } " +
            "      }' \"$f\"; " +
            "  done; " +
            "done"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                shim.parseSessions(this.text);
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (internalSessionModel.count === 0) {
                internalSessionModel.append({ name: "No sessions found", file: "unknown.desktop" });
                shim.sessionEntries = [];
            }
        }
    }

    function parseSessions(output) {
        internalSessionModel.clear();
        var entries = [];
        var preferred = (Quickshell.env("QS_DEFAULT_SESSION") || "").trim().toLowerCase();
        var lines = (output || "").trim().split("\n");
        var bestIndex = 0;

        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (line === "") continue;

            var parts = line.split("|||");
            if (parts.length < 5) continue;

            var sName = parts[0].trim();
            var sFile = parts[1].trim();
            var sExec = parts[2].trim();
            var sDesktop = parts[3].trim();
            var sType = parts[4].trim();

            if (sName === "" || sFile === "" || sExec === "") continue;

            internalSessionModel.append({ name: sName, file: sFile });
            entries.push({
                name: sName,
                file: sFile,
                exec: sExec,
                desktopNames: sDesktop,
                sessionType: sType
            });

            var fileLower = sFile.toLowerCase();
            var stemLower = fileLower.replace(/\.desktop$/, "");
            if (preferred !== "" && (fileLower === preferred || stemLower === preferred)) {
                bestIndex = entries.length - 1;
            }
        }

        shim.sessionEntries = entries;
        if (entries.length > 0) {
            internalSessionModel.lastIndex = bestIndex;
        }
    }

    property var keyboard: QtObject {
        property bool numLock: false
        property bool capsLock: false
    }

    property var sddm: QtObject {
        property string hostName: ""
        signal loginFailed()
        signal loginSucceeded()

        function login(user, password, sessionIndex) {
            var targetUser = (user && user !== "") ? user : internalUserModel.lastUser;
            shim.pendingUser = targetUser;
            shim.pendingPassword = password !== undefined && password !== null ? String(password) : "";
            shim.hasPendingResponse = true;
            shim.pendingSessionIndex = (typeof sessionIndex === "number" && sessionIndex >= 0)
                ? sessionIndex
                : internalSessionModel.lastIndex;

            if (shim.previewMode || !Greetd.available) {
                console.log("GreetdShim [preview]: login requested for", targetUser, "session index", shim.pendingSessionIndex);
                if (shim.previewMode) {
                    shim.clearPendingAuth();
                    shim.sddm.loginSucceeded();
                } else {
                    console.error("GreetdShim: Greetd IPC socket is not available (is GREETD_SOCK set?).");
                    shim.clearPendingAuth();
                    shim.sddm.loginFailed();
                }
                return;
            }

            if (Greetd.state === GreetdState.Inactive) {
                shim.pendingRetryAfterCancel = false;
                shim.awaitingResponse = false;
                Greetd.createSession(targetUser);
            } else if (Greetd.state === GreetdState.Authenticating) {
                if (shim.awaitingResponse && Greetd.user === targetUser) {
                    shim.awaitingResponse = false;
                    var resp = shim.pendingPassword;
                    shim.pendingPassword = "";
                    shim.hasPendingResponse = false;
                    Greetd.respond(resp);
                } else {
                    shim.pendingRetryAfterCancel = true;
                    Greetd.cancelSession();
                }
            } else if (Greetd.state === GreetdState.ReadyToLaunch) {
                shim.clearPendingAuth();
                shim.sddm.loginSucceeded();
            } else {
                console.warn("GreetdShim: login ignored while in state", GreetdState.toString(Greetd.state));
            }
        }

        function reboot() {
            Quickshell.execDetached(["bash", "-c", "if [ -d /run/systemd/system ]; then systemctl reboot; else loginctl reboot; fi"]);
        }
        function suspend() {
            Quickshell.execDetached(["bash", "-c", "if [ -d /run/systemd/system ]; then systemctl suspend; else loginctl suspend; fi"]);
        }
        function powerOff() {
            Quickshell.execDetached(["bash", "-c", "if [ -d /run/systemd/system ]; then systemctl poweroff; else loginctl poweroff; fi"]);
        }
    }

    Connections {
        target: Greetd

        function onStateChanged() {
            if (Greetd.state === GreetdState.Inactive && shim.pendingRetryAfterCancel && shim.pendingUser !== "") {
                shim.pendingRetryAfterCancel = false;
                shim.awaitingResponse = false;
                Greetd.createSession(shim.pendingUser);
            }
        }

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (error) {
                console.warn("GreetdShim auth message (error):", message);
            } else if (message) {
                console.log("GreetdShim auth message:", message);
            }

            if (!responseRequired) {
                return;
            }

            if (shim.hasPendingResponse) {
                var resp = shim.pendingPassword;
                shim.pendingPassword = "";
                shim.hasPendingResponse = false;
                shim.awaitingResponse = false;
                Greetd.respond(resp);
            } else {
                // Multi-step or unexpected prompt without another submitted password.
                shim.awaitingResponse = true;
                Greetd.cancelSession();
                shim.clearPendingAuth();
                shim.sddm.loginFailed();
            }
        }

        function onAuthFailure(message) {
            console.warn("GreetdShim auth failure:", message);
            shim.pendingRetryAfterCancel = false;
            shim.clearPendingAuth();
            if (Greetd.state !== GreetdState.Inactive && Greetd.state !== GreetdState.Launched) {
                Greetd.cancelSession();
            }
            shim.sddm.loginFailed();
        }

        function onReadyToLaunch() {
            shim.pendingRetryAfterCancel = false;
            shim.clearPendingAuth();
            shim.sddm.loginSucceeded();
        }

        function onLaunched() {
            console.log("GreetdShim: session launched, exiting greeter.");
        }

        function onError(error) {
            console.error("GreetdShim error:", error);
            shim.pendingRetryAfterCancel = false;
            shim.clearPendingAuth();
            if (Greetd.state !== GreetdState.Inactive && Greetd.state !== GreetdState.Launched) {
                Greetd.cancelSession();
            }
            shim.sddm.loginFailed();
        }
    }

    onThemePathChanged: loadConfig(themePath)

    Component.onCompleted: {
        loadConfig(themePath);
        hostnameReader.running = true;
        userEnumerator.running = true;
        sessionEnumerator.running = true;
    }
}
