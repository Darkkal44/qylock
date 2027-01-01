import QtQuick
import Quickshell
import Quickshell.Wayland
import "./shim"

ShellRoot {
    id: shellRoot

    property string activeTheme: Quickshell.env("QS_THEME") || "nier-automata"
    property string themePath: Quickshell.env("QS_THEME_PATH") || (Quickshell.shellDir + "/themes/" + activeTheme)

    readonly property var sddm: greetdShim.sddm
    readonly property var config: greetdShim.config
    readonly property var userModel: greetdShim.userModel
    readonly property var sessionModel: greetdShim.sessionModel
    readonly property var keyboard: greetdShim.keyboard
    readonly property bool isWayland: Quickshell.env("XDG_SESSION_TYPE") !== "x11"
    property bool isTesting: Quickshell.env("QS_TESTING") === "1"
    property bool authenticated: false

    GreetdShim {
        id: greetdShim
        themePath: shellRoot.themePath
    }

    Connections {
        target: greetdShim.sddm
        function onLoginSucceeded() {
            shellRoot.authenticated = true;

            // Allow short built-in exit animations to play before Greetd.launch() exits the greeter.
            let delay = 100;
            if (shellRoot.activeTheme.includes("paper-mario")) {
                delay = 1750;
            } else if (shellRoot.activeTheme.includes("clockwork") && greetdShim.config.enableWindup === "true") {
                delay = 500;
            } else if (shellRoot.activeTheme.includes("bioshock-infinite")) {
                delay = 900;
            }

            launchTimer.interval = delay;
            launchTimer.start();
        }
    }

    Timer {
        id: launchTimer
        interval: 100
        onTriggered: {
            if (shellRoot.isTesting) {
                console.log("Greeter [preview]: login succeeded, exiting preview window.");
                Qt.quit();
            } else {
                greetdShim.launchPendingSession();
            }
        }
    }

    Component {
        id: themeComponent
        Loader {
            anchors.fill: parent
            source: "file://" + shellRoot.themePath + "/Main.qml"

            onLoaded: {
                item.forceActiveFocus();
            }
            onStatusChanged: {
                if (status === Loader.Error) {
                    console.error("FAILED to load greeter theme:", source);
                }
            }
        }
    }

    // Wayland greeter mode: fullscreen layer-shell surface per monitor (no session-lock needed).
    Loader {
        id: waylandLoader
        active: shellRoot.isWayland && !shellRoot.isTesting
        sourceComponent: Component {
            Variants {
                model: Quickshell.screens
                delegate: PanelWindow {
                    required property var modelData
                    screen: modelData
                    anchors { top: true; bottom: true; left: true; right: true }
                    exclusionMode: ExclusionMode.Ignore
                    color: "black"
                    WlrLayershell.layer: WlrLayer.Top
                    WlrLayershell.keyboardFocus: modelData === Quickshell.screens[0]
                        ? WlrKeyboardFocus.Exclusive
                        : WlrKeyboardFocus.OnDemand

                    PinchHandler { target: null }
                    WheelHandler { target: null }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.AllButtons
                        hoverEnabled: true
                        onWheel: (wheel) => { wheel.accepted = true; }
                    }

                    Loader {
                        anchors.fill: parent
                        sourceComponent: themeComponent
                    }
                }
            }
        }
    }

    // Preview / X11 fallback mode.
    Loader {
        id: windowLoader
        active: !shellRoot.isWayland || shellRoot.isTesting
        sourceComponent: Component {
            Variants {
                model: Quickshell.screens
                delegate: Window {
                    id: window
                    required property var modelData
                    screen: modelData
                    width: shellRoot.isTesting ? 1280 : screen.width
                    height: shellRoot.isTesting ? 720 : screen.height
                    visible: true
                    visibility: shellRoot.isTesting ? Window.Windowed : Window.FullScreen

                    onClosing: (close) => {
                        close.accepted = shellRoot.authenticated || shellRoot.isTesting;
                    }

                    flags: shellRoot.isTesting
                        ? Qt.Window
                        : (Qt.WindowStaysOnTopHint | Qt.FramelessWindowHint | Qt.MaximizeUsingFullscreenGeometryHint)
                    color: "black"

                    Shortcut {
                        sequence: "Escape"
                        enabled: shellRoot.isTesting
                        onActivated: Qt.quit()
                    }

                    Loader {
                        anchors.fill: parent
                        sourceComponent: themeComponent
                    }
                }
            }
        }
    }
}
