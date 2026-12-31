import QtQuick
import QtQuick.Window
import Qt5Compat.GraphicalEffects
import Qt.labs.folderlistmodel
import QtCore
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: root.t.bg

    readonly property real s: Screen.height / 768
    property bool isQuickshell: typeof sddm === "undefined"
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property int userIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property bool use12Hour: false
    property int themeIndex: 0

    // Persistent memory for theme and clock format across reboots
    Settings {
        id: prefs
        category: "NothingSDDM"
        property alias themeIndex: root.themeIndex
        property alias use12Hour: root.use12Hour
    }

    // 4 Refined Theme Palettes: 0 = Black, 1 = White, 2 = Pink (#FFB5C0 bg), 3 = Blue (#4AB8E8 bg)
    readonly property var themes: [
        {
            name: "BLACK",
            bg: "#0a0a0a",
            dots: "#222222",
            card: "#111111",
            border: "#2a2a2a",
            borderActive: "#484848",
            pill: "#222222",
            pillHover: "#333333",
            pillPressed: "#1a1a1a",
            inputBg: "#222222",
            inputFocus: "#1a1a1a",
            textPrimary: "#ffffff",
            textSecondary: "#888888",
            textMuted: "#555555",
            headerText: "#ffffff",
            headerSub: "#888888",
            accent: "#ea1821",
            accentDark: "#b31018",
            onAccent: "#ffffff",
            btnBg: "#ffffff",
            btnText: "#111111",
            swatch: "#111111"
        },
        {
            name: "WHITE",
            bg: "#d5dbe0",
            dots: "#adb5bd",
            card: "#ebeff2",
            border: "#b4bcc4",
            borderActive: "#111111",
            pill: "#dde2e7",
            pillHover: "#cfd5dc",
            pillPressed: "#c1c8d0",
            inputBg: "#dfe4e9",
            inputFocus: "#ffffff",
            textPrimary: "#111111",
            textSecondary: "#52585e",
            textMuted: "#687078",
            headerText: "#111111",
            headerSub: "#52585e",
            accent: "#ea1821",
            accentDark: "#b31018",
            onAccent: "#ffffff",
            btnBg: "#111111",
            btnText: "#ffffff",
            swatch: "#ebeff2"
        },
        {
            name: "PINK",
            bg: "#FFB5C0",
            dots: "#e59aa6",
            card: "#111111",
            border: "#2a2a2a",
            borderActive: "#484848",
            pill: "#222222",
            pillHover: "#333333",
            pillPressed: "#1a1a1a",
            inputBg: "#222222",
            inputFocus: "#1a1a1a",
            textPrimary: "#ffffff",
            textSecondary: "#888888",
            textMuted: "#3d1e24",
            headerText: "#111111",
            headerSub: "#3d1e24",
            accent: "#ea1821",
            accentDark: "#b31018",
            onAccent: "#ffffff",
            btnBg: "#ffffff",
            btnText: "#111111",
            swatch: "#FFB5C0"
        },
        {
            name: "BLUE",
            bg: "#4AB8E8",
            dots: "#359bc7",
            card: "#111111",
            border: "#2a2a2a",
            borderActive: "#484848",
            pill: "#222222",
            pillHover: "#333333",
            pillPressed: "#1a1a1a",
            inputBg: "#222222",
            inputFocus: "#1a1a1a",
            textPrimary: "#ffffff",
            textSecondary: "#888888",
            textMuted: "#103242",
            headerText: "#111111",
            headerSub: "#103242",
            accent: "#ea1821",
            accentDark: "#b31018",
            onAccent: "#ffffff",
            btnBg: "#ffffff",
            btnText: "#111111",
            swatch: "#4AB8E8"
        }
    ]

    readonly property var t: themes[Math.max(0, Math.min(themeIndex, themes.length - 1))]

    onThemeIndexChanged: dotCanvas.requestPaint()

    Behavior on color { ColorAnimation { duration: 250 } }

    function getUserLogin() {
        if (userHelper.currentItem && userHelper.currentItem.uLogin) {
            return userHelper.currentItem.uLogin;
        }
        if (typeof userModel !== "undefined" && userModel) {
            if (typeof userModel.data === "function" && typeof userModel.index === "function") {
                var dataName = userModel.data(userModel.index(root.userIndex, 0), Qt.UserRole + 1);
                if (dataName) return dataName;
            }
            if (userModel.lastUser) return userModel.lastUser;
        }
        return "";
    }

    function getUserDisplayName() {
        if (userHelper.currentItem && userHelper.currentItem.uName) {
            return userHelper.currentItem.uName;
        }
        if (typeof userModel !== "undefined" && userModel) {
            if (typeof userModel.data === "function" && typeof userModel.index === "function") {
                var realName = userModel.data(userModel.index(root.userIndex, 0), Qt.UserRole + 2);
                if (realName) return realName;
                var dataName = userModel.data(userModel.index(root.userIndex, 0), Qt.UserRole + 1);
                if (dataName) return dataName;
            }
            if (userModel.lastUser) return userModel.lastUser;
        }
        return "USER";
    }

    function updateClock() {
        let d = new Date();
        hourText.text = root.use12Hour ? Qt.formatTime(d, "hh") : Qt.formatTime(d, "HH");
        minText.text = Qt.formatTime(d, "mm");
        secText.text = ":" + Qt.formatTime(d, "ss");
        ampmText.text = root.use12Hour ? Qt.formatTime(d, "AP") : "24H";
        dayText.text = Qt.formatDate(d, "dddd").toUpperCase();
        dateText.text = Qt.formatDate(d, "MMM d").toUpperCase();
    }

    // UI States
    property real ui1: 0
    property real ui2: 0
    property real ui3: 0
    property string errorMessage: ""

    FontLoader { id: pfDot; source: "font/NDot55.otf" }
    readonly property string sansFont: "Roboto, Inter, sans-serif"

    // Crisp Dot-Matrix Background Pattern
    Canvas {
        id: dotCanvas
        anchors.fill: parent
        z: -50
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = root.t.dots;
            var step = Math.max(18, Math.round(26 * root.s));
            var r = Math.max(1.2, 1.3 * root.s);
            for (var x = step; x < width; x += step) {
                for (var y = step; y < height; y += step) {
                    ctx.beginPath();
                    ctx.arc(x, y, r, 0, Math.PI * 2);
                    ctx.fill();
                }
            }
        }
    }

    ListView {
        id: sessionHelper
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        currentIndex: root.sessionIndex
        opacity: 0
        width: 100
        height: 100
        z: -100
        delegate: Item {
            property string sName: model.name || ""
        }
    }

    ListView {
        id: userHelper
        model: typeof userModel !== "undefined" ? userModel : null
        currentIndex: root.userIndex
        opacity: 0
        width: 100
        height: 100
        z: -100
        delegate: Item {
            property string uName: model.realName || model.name || ""
            property string uLogin: model.name || ""
        }
    }

    Timer {
        interval: 300
        running: true
        onTriggered: pwd.forceActiveFocus()
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginFailed() {
            root.errorMessage = "ACCESS DENIED";
            pwd.text = "";
            shakeAnim.start();
            errTimer.start();
        }
    }

    Timer {
        id: errTimer
        interval: 3000
        onTriggered: root.errorMessage = ""
    }

    Component.onCompleted: {
        root.updateClock();
        dotCanvas.requestPaint();
        fadeAnim.start();
    }

    SequentialAnimation {
        id: fadeAnim
        PauseAnimation { duration: 350 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "ui1"; from: 0; to: 1; duration: 800; easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "ui2"; from: 0; to: 1; duration: 800; easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "ui3"; from: 0; to: 1; duration: 800; easing.type: Easing.OutCubic }
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: shakeTranslate; property: "x"; to: Math.round(14 * s); duration: 50 }
        NumberAnimation { target: shakeTranslate; property: "x"; to: Math.round(-14 * s); duration: 50 }
        NumberAnimation { target: shakeTranslate; property: "x"; to: Math.round(14 * s); duration: 50 }
        NumberAnimation { target: shakeTranslate; property: "x"; to: Math.round(-14 * s); duration: 50 }
        NumberAnimation { target: shakeTranslate; property: "x"; to: 0; duration: 50 }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: -1
        onClicked: pwd.forceActiveFocus()
    }

    // Top-Left Logo
    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: Math.round(40 * s)
        text: "AUTHENTICATE"
        font.family: pfDot.name
        font.pixelSize: Math.round(24 * s)
        renderType: Text.NativeRendering
        color: root.t.headerText
        Behavior on color { ColorAnimation { duration: 250 } }
        opacity: root.ui1
        transform: Translate { y: Math.round((1 - root.ui1) * -20 * s) }
    }

    // Top-Right Status & Theme Switcher Pill
    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Math.round(38 * s)
        spacing: Math.round(14 * s)
        opacity: root.ui3
        transform: Translate { y: Math.round((1 - root.ui3) * -20 * s) }

        // Hostname + Pulsing Glyph LED
        Row {
            spacing: Math.round(8 * s)
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: glyphLed
                width: Math.round(8 * s)
                height: Math.round(8 * s)
                radius: Math.round(4 * s)
                color: root.t.accent
                anchors.verticalCenter: parent.verticalCenter

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 1.0; to: 0.25; duration: 1100; easing.type: Easing.InOutQuad }
                    NumberAnimation { from: 0.25; to: 1.0; duration: 1100; easing.type: Easing.InOutQuad }
                }
            }

            Text {
                text: (typeof sddm !== "undefined" && sddm.hostName) ? sddm.hostName.toUpperCase() : "NOTHING // OS"
                font.family: pfDot.name
                font.pixelSize: Math.round(15 * s)
                font.letterSpacing: 1.5
                renderType: Text.NativeRendering
                color: root.t.headerSub
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Compact Theme Cycler Button (Black -> White -> Pink -> Blue)
        Rectangle {
            id: themeToggle
            width: Math.round(112 * s)
            height: Math.round(34 * s)
            radius: Math.round(17 * s)
            color: themeMouse.containsMouse ? root.t.pillHover : root.t.card
            border.color: themeMouse.containsMouse ? root.t.borderActive : root.t.border
            border.width: 1
            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }

            Row {
                anchors.centerIn: parent
                spacing: Math.round(7 * s)

                Rectangle {
                    width: Math.round(10 * s)
                    height: Math.round(10 * s)
                    radius: Math.round(5 * s)
                    color: root.t.swatch
                    border.color: root.t.textPrimary
                    border.width: 1
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: root.t.name
                    font.family: pfDot.name
                    font.pixelSize: Math.round(12 * s)
                    font.letterSpacing: 1.2
                    renderType: Text.NativeRendering
                    color: root.t.textPrimary
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: themeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.themeIndex = (root.themeIndex + 1) % root.themes.length;
                    pwd.forceActiveFocus();
                }
            }
        }
    }

    // Widened Widget Grid
    Row {
        id: widgetGrid
        anchors.centerIn: parent
        spacing: Math.round(36 * s)

        // Clock Card (Click to toggle 12H / 24H)
        Rectangle {
            id: clockCard
            width: Math.round(340 * s)
            height: Math.round(300 * s)
            radius: Math.round(48 * s)
            color: root.t.card
            border.color: clockMouse.containsMouse ? root.t.borderActive : root.t.border
            border.width: 1
            Behavior on color { ColorAnimation { duration: 250 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }
            opacity: root.ui1
            transform: Translate { y: Math.round((1 - root.ui1) * 40 * s) }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: root.updateClock()
            }

            // 12H / 24H Pill Badge
            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: Math.round(24 * s)
                anchors.rightMargin: Math.round(28 * s)
                width: Math.round(44 * s)
                height: Math.round(22 * s)
                radius: Math.round(11 * s)
                color: clockMouse.containsMouse ? root.t.pillHover : root.t.pill
                border.color: root.t.border
                border.width: 1

                Text {
                    id: ampmText
                    anchors.centerIn: parent
                    text: "24H"
                    font.family: pfDot.name
                    font.pixelSize: Math.round(10 * s)
                    renderType: Text.NativeRendering
                    color: clockMouse.containsMouse ? root.t.textPrimary : root.t.textSecondary
                }
            }

            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: Math.round(-14 * s)
                spacing: Math.round(4 * s)

                Text {
                    id: hourText
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(new Date(), "HH")
                    font.family: pfDot.name
                    font.pixelSize: Math.round(114 * s)
                    font.letterSpacing: 4
                    renderType: Text.NativeRendering
                    color: root.t.textPrimary
                    Behavior on color { ColorAnimation { duration: 250 } }
                    height: Math.round(86 * s)
                    verticalAlignment: Text.AlignVCenter
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Math.round(4 * s)

                    Text {
                        id: minText
                        text: Qt.formatTime(new Date(), "mm")
                        font.family: pfDot.name
                        font.pixelSize: Math.round(114 * s)
                        font.letterSpacing: 4
                        renderType: Text.NativeRendering
                        color: root.t.accent
                        Behavior on color { ColorAnimation { duration: 250 } }
                        height: Math.round(86 * s)
                        verticalAlignment: Text.AlignVCenter
                    }

                    Text {
                        id: secText
                        text: ":" + Qt.formatTime(new Date(), "ss")
                        font.family: pfDot.name
                        font.pixelSize: Math.round(24 * s)
                        renderType: Text.NativeRendering
                        color: root.t.textSecondary
                        anchors.bottom: minText.bottom
                        anchors.bottomMargin: Math.round(10 * s)
                    }
                }
            }

            Row {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.round(30 * s)
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Math.round(8 * s)

                Text {
                    id: dayText
                    text: Qt.formatDate(new Date(), "dddd").toUpperCase()
                    font.family: root.sansFont
                    font.pixelSize: Math.round(11 * s)
                    font.letterSpacing: 1.5
                    font.bold: true
                    renderType: Text.NativeRendering
                    color: root.t.textSecondary
                }
                Text {
                    id: dateText
                    text: Qt.formatDate(new Date(), "MMM d").toUpperCase()
                    font.family: root.sansFont
                    font.pixelSize: Math.round(11 * s)
                    font.letterSpacing: 1.5
                    font.bold: true
                    renderType: Text.NativeRendering
                    color: root.t.textPrimary
                }
            }

            MouseArea {
                id: clockMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.use12Hour = !root.use12Hour;
                    root.updateClock();
                }
            }
        }

        // Widened Login Card
        Rectangle {
            id: loginWidget
            width: Math.round(420 * s)
            height: Math.round(300 * s)
            radius: Math.round(48 * s)
            color: root.t.card
            border.color: root.errorMessage !== "" ? root.t.accent : (pwd.activeFocus ? root.t.borderActive : root.t.border)
            border.width: 1
            Behavior on color { ColorAnimation { duration: 250 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }
            opacity: root.ui2
            transform: [
                Translate { id: shakeTranslate },
                Translate { y: Math.round((1 - root.ui2) * 40 * s) }
            ]

            Column {
                anchors.centerIn: parent
                spacing: Math.round(22 * s)
                width: Math.round(340 * s)

                // Username Pill
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.round(Math.min(parent.width, (userNameText.implicitWidth + 56 * s)))
                    height: Math.round(42 * s)
                    radius: Math.round(21 * s)
                    color: userMouse.pressed ? root.t.accentDark : (userMouse.containsMouse ? root.t.accent : root.t.pill)
                    border.color: userMouse.containsMouse ? root.t.accent : root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Row {
                        anchors.centerIn: parent
                        spacing: Math.round(8 * s)

                        Text {
                            text: "•"
                            font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                            font.pixelSize: Math.round(14 * s)
                            renderType: Text.NativeRendering
                            color: userMouse.containsMouse ? root.t.onAccent : root.t.accent
                            Behavior on color { ColorAnimation { duration: 150 } }
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            id: userNameText
                            width: Math.round(Math.min(implicitWidth, 240 * s))
                            elide: Text.ElideRight
                            text: root.getUserDisplayName().toUpperCase()
                            font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                            font.pixelSize: Math.round(16 * s)
                            font.letterSpacing: 1.5
                            renderType: Text.NativeRendering
                            color: userMouse.containsMouse ? root.t.onAccent : root.t.textPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "•"
                            font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                            font.pixelSize: Math.round(14 * s)
                            renderType: Text.NativeRendering
                            color: userMouse.containsMouse ? root.t.onAccent : root.t.accent
                            Behavior on color { ColorAnimation { duration: 150 } }
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: userMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (typeof userModel !== "undefined" && userModel && userModel.rowCount() > 0) {
                                root.userIndex = (root.userIndex + 1) % userModel.rowCount();
                            }
                        }
                    }
                }

                // Password Input + Clear Button
                Rectangle {
                    width: parent.width
                    height: Math.round(54 * s)
                    radius: Math.round(27 * s)
                    color: pwd.activeFocus ? root.t.inputFocus : root.t.inputBg
                    border.color: root.errorMessage !== "" ? root.t.accent : (pwd.activeFocus ? root.t.borderActive : root.t.border)
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    TextInput {
                        id: pwd
                        anchors.fill: parent
                        anchors.leftMargin: Math.round(36 * s)
                        anchors.rightMargin: Math.round(36 * s)
                        font.family: root.sansFont
                        font.pixelSize: Math.round(20 * s)
                        font.letterSpacing: 8
                        renderType: Text.NativeRendering
                        color: root.t.textPrimary
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        horizontalAlignment: TextInput.AlignHCenter
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true

                        cursorVisible: false
                        cursorDelegate: Item { width: 0; height: 0 }
                        selectionColor: root.t.accent

                        property bool wasClicked: false
                        onActiveFocusChanged: if (!activeFocus && text.length === 0) wasClicked = false

                        Text {
                            anchors.centerIn: parent
                            text: root.errorMessage !== "" ? root.errorMessage : "PASSWORD"
                            font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                            font.pixelSize: Math.round(12 * s)
                            font.letterSpacing: 1.5
                            renderType: Text.NativeRendering
                            color: root.errorMessage !== "" ? root.t.accent : root.t.textSecondary
                            opacity: pwd.text === "" && (!pwd.activeFocus || (!pwd.wasClicked && pwd.text.length === 0)) ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        // Cursor
                        Rectangle {
                            id: customCursor
                            width: 2
                            height: Math.round(20 * s)
                            color: root.t.accent
                            anchors.verticalCenter: parent.verticalCenter
                            x: Math.round(pwd.cursorRectangle.x)
                            visible: pwd.activeFocus && (pwd.text.length > 0 || pwd.wasClicked) && root.errorMessage === ""

                            SequentialAnimation {
                                loops: Animation.Infinite
                                running: customCursor.visible
                                NumberAnimation { target: customCursor; property: "opacity"; from: 1; to: 0; duration: 400; easing.type: Easing.InOutQuad }
                                NumberAnimation { target: customCursor; property: "opacity"; from: 0; to: 1; duration: 400; easing.type: Easing.InOutQuad }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.IBeamCursor
                            onClicked: {
                                pwd.wasClicked = true;
                                pwd.forceActiveFocus();
                            }
                        }

                        onAccepted: {
                            if (typeof sddm !== "undefined" && sddm && pwd.text !== "") {
                                let currentUser = root.getUserLogin();
                                sddm.login(currentUser, pwd.text, root.sessionIndex);
                            }
                        }
                    }

                    // Quick Clear ("X") Button when typing
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: Math.round(14 * s)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(24 * s)
                        height: Math.round(24 * s)
                        radius: Math.round(12 * s)
                        color: clearMouse.containsMouse ? root.t.accent : root.t.pillHover
                        border.color: root.t.border
                        border.width: 1
                        visible: pwd.text.length > 0

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            font.family: root.sansFont
                            font.pixelSize: Math.round(14 * s)
                            font.bold: true
                            renderType: Text.NativeRendering
                            color: clearMouse.containsMouse ? root.t.onAccent : root.t.textPrimary
                        }

                        MouseArea {
                            id: clearMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                pwd.text = "";
                                pwd.forceActiveFocus();
                            }
                        }
                    }
                }

                // Login Button
                Rectangle {
                    width: parent.width
                    height: Math.round(54 * s)
                    radius: Math.round(27 * s)
                    color: loginMouse.pressed ? root.t.accentDark : (loginMouse.containsMouse ? root.t.accent : root.t.btnBg)
                    border.color: root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Row {
                        anchors.centerIn: parent
                        spacing: Math.round(8 * s)

                        Text {
                            text: "UNLOCK"
                            font.family: root.sansFont
                            font.pixelSize: Math.round(14 * s)
                            font.letterSpacing: 2
                            font.bold: true
                            renderType: Text.NativeRendering
                            color: loginMouse.containsMouse ? root.t.onAccent : root.t.btnText
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        Text {
                            text: "→"
                            font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                            font.pixelSize: Math.round(16 * s)
                            renderType: Text.NativeRendering
                            color: loginMouse.containsMouse ? root.t.onAccent : root.t.btnText
                            Behavior on color { ColorAnimation { duration: 150 } }
                            transform: Translate {
                                x: loginMouse.containsMouse ? Math.round(4 * s) : 0
                                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                            }
                        }
                    }

                    MouseArea {
                        id: loginMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (pwd.text === "") {
                                pwd.forceActiveFocus();
                            } else {
                                pwd.accepted();
                            }
                        }
                    }
                }
            }

            // Caps Lock Indicator
            Text {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.round(16 * s)
                anchors.horizontalCenter: parent.horizontalCenter
                text: "CAPS LOCK ACTIVE"
                font.family: pfDot.source !== "" ? pfDot.name : root.sansFont
                font.pixelSize: Math.round(11 * s)
                font.letterSpacing: 1.5
                renderType: Text.NativeRendering
                color: root.t.accent
                visible: typeof keyboard !== "undefined" && keyboard.capsLock
            }
        }

        // Actions Card
        Rectangle {
            width: Math.round(340 * s)
            height: Math.round(300 * s)
            radius: Math.round(48 * s)
            color: root.t.card
            border.color: root.t.border
            border.width: 1
            Behavior on color { ColorAnimation { duration: 250 } }
            Behavior on border.color { ColorAnimation { duration: 250 } }
            opacity: root.ui3
            transform: Translate { y: Math.round((1 - root.ui3) * 40 * s) }

            Grid {
                anchors.centerIn: parent
                columns: 2
                spacing: Math.round(20 * s)

                // Power
                Rectangle {
                    width: Math.round(112 * s)
                    height: Math.round(112 * s)
                    radius: Math.round(56 * s)
                    color: powerMouse.pressed ? root.t.accentDark : (powerMouse.containsMouse ? root.t.accent : root.t.pill)
                    border.color: powerMouse.containsMouse ? root.t.accent : root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: Math.round(2 * s)
                        Text {
                            text: "P"
                            font.family: pfDot.name
                            font.pixelSize: Math.round(36 * s)
                            renderType: Text.NativeRendering
                            color: powerMouse.containsMouse ? root.t.onAccent : root.t.textPrimary
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        Text {
                            text: "POWER"
                            font.family: root.sansFont
                            font.pixelSize: Math.round(10 * s)
                            font.bold: true
                            font.letterSpacing: 1
                            renderType: Text.NativeRendering
                            color: powerMouse.containsMouse ? root.t.onAccent : root.t.textSecondary
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }

                    MouseArea {
                        id: powerMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (typeof sddm !== "undefined" && sddm && sddm.powerOff) sddm.powerOff();
                    }
                }

                // Session
                Rectangle {
                    width: Math.round(112 * s)
                    height: Math.round(112 * s)
                    radius: Math.round(56 * s)
                    color: sessionMouse.pressed ? root.t.pillPressed : (sessionMouse.containsMouse ? root.t.btnBg : root.t.pill)
                    border.color: sessionMouse.containsMouse ? root.t.btnBg : root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: Math.round(2 * s)
                        width: parent.width - Math.round(16 * s)
                        Text {
                            text: "S"
                            font.family: pfDot.name
                            font.pixelSize: Math.round(36 * s)
                            renderType: Text.NativeRendering
                            color: sessionMouse.containsMouse ? root.t.btnText : root.t.textPrimary
                            anchors.horizontalCenter: parent.horizontalCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        Text {
                            text: ((sessionHelper.currentItem && sessionHelper.currentItem.sName) ? sessionHelper.currentItem.sName : "PLASMA").toUpperCase()
                            font.family: root.sansFont
                            font.pixelSize: Math.round(9 * s)
                            font.bold: true
                            font.letterSpacing: 0.5
                            renderType: Text.NativeRendering
                            color: sessionMouse.containsMouse ? root.t.btnText : root.t.textSecondary
                            anchors.horizontalCenter: parent.horizontalCenter
                            elide: Text.ElideRight
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }

                    MouseArea {
                        id: sessionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (typeof sessionModel !== "undefined" && sessionModel && sessionModel.rowCount() > 0) {
                                root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount();
                            }
                        }
                    }
                }

                // Reboot
                Rectangle {
                    width: Math.round(112 * s)
                    height: Math.round(112 * s)
                    radius: Math.round(56 * s)
                    color: rebootMouse.pressed ? root.t.pillPressed : (rebootMouse.containsMouse ? root.t.btnBg : root.t.pill)
                    border.color: rebootMouse.containsMouse ? root.t.btnBg : root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: Math.round(2 * s)
                        Text {
                            text: "R"
                            font.family: pfDot.name
                            font.pixelSize: Math.round(36 * s)
                            renderType: Text.NativeRendering
                            color: rebootMouse.containsMouse ? root.t.btnText : root.t.textPrimary
                            anchors.horizontalCenter: parent.horizontalCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        Text {
                            text: "REBOOT"
                            font.family: root.sansFont
                            font.pixelSize: Math.round(10 * s)
                            font.bold: true
                            font.letterSpacing: 1
                            renderType: Text.NativeRendering
                            color: rebootMouse.containsMouse ? root.t.btnText : root.t.textSecondary
                            anchors.horizontalCenter: parent.horizontalCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }

                    MouseArea {
                        id: rebootMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (typeof sddm !== "undefined" && sddm && sddm.reboot) sddm.reboot();
                    }
                }

                // Suspend
                Rectangle {
                    width: Math.round(112 * s)
                    height: Math.round(112 * s)
                    radius: Math.round(56 * s)
                    color: suspendMouse.pressed ? root.t.pillPressed : (suspendMouse.containsMouse ? root.t.pillHover : root.t.pill)
                    border.color: suspendMouse.containsMouse ? root.t.borderActive : root.t.border
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: Math.round(2 * s)
                        Text {
                            text: "Z"
                            font.family: pfDot.name
                            font.pixelSize: Math.round(36 * s)
                            renderType: Text.NativeRendering
                            color: root.t.accent
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        Text {
                            text: "SLEEP"
                            font.family: root.sansFont
                            font.pixelSize: Math.round(10 * s)
                            font.bold: true
                            font.letterSpacing: 1
                            renderType: Text.NativeRendering
                            color: suspendMouse.containsMouse ? root.t.textPrimary : root.t.textSecondary
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }

                    MouseArea {
                        id: suspendMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (typeof sddm !== "undefined" && sddm && sddm.suspend) sddm.suspend();
                    }
                }
            }
        }
    }
}
