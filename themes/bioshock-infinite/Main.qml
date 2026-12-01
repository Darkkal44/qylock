import QtQuick
import QtQuick.Window
import QtMultimedia
import Qt5Compat.GraphicalEffects
import Qt.labs.folderlistmodel
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "black"

    readonly property bool isQuickshell: typeof sddm === "undefined" || sddm.hostName === undefined
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property int userIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0

    property string scene: "title"
    property bool moving: false
    property int menuSel: 0
    property int optSel: 0
    property bool busy: false
    property string error: ""
    property real depart: 0
    QtObject {
        id: pulse
        property real value: 1
        property SequentialAnimation anim: SequentialAnimation {
            running: root.busy
            loops: Animation.Infinite
            onRunningChanged: if (!running) pulse.value = 1
            NumberAnimation { target: pulse; property: "value"; to: 0.35; duration: 450; easing.type: Easing.InOutSine }
            NumberAnimation { target: pulse; property: "value"; to: 1; duration: 450; easing.type: Easing.InOutSine }
        }
    }
    property date now: new Date()

    readonly property real u: height / 1080
    readonly property bool customFont: fontFolder.count > 0
    readonly property bool steelfish: customFont && /steelfish/i.test(fontFile)
    readonly property string fontFile: {
        var best = "", rank = -1
        for (var i = 0; i < fontFolder.count; i++) {
            var f = fontFolder.get(i, "fileName")
            var r = /steelfish/i.test(f) ? (/(outline|italic|\bit\b)/i.test(f) ? 1 : /\bbd\b|bold/i.test(f) ? 4 : /(rg|regular)\b/i.test(f) ? 3 : 2) : 0
            if (r > rank) { rank = r; best = f }
        }
        return best
    }
    readonly property real squeeze: Number(config.fontSqueeze) > 0 ? Number(config.fontSqueeze) : (customFont ? 1.0 : 0.72)
    readonly property string family: customFont ? menuFont.name : "Noto Sans"
    readonly property int weight: !customFont ? Font.Bold : steelfish ? Font.Normal : Font.Medium
    readonly property int idleSeconds: Number(config.idleTimeout) > 0 ? Number(config.idleTimeout) : 45

    readonly property color ink: "#86522a"
    readonly property color inkDark: "#3a2614"
    readonly property color denied: "#8c1f14"

    readonly property string userLogin: (userHelper.currentItem && userHelper.currentItem.uLogin) ? userHelper.currentItem.uLogin : (typeof userModel !== "undefined" && userModel.lastUser ? userModel.lastUser : "")
    readonly property string userName: ((userHelper.currentItem && userHelper.currentItem.uName) ? userHelper.currentItem.uName : (userLogin !== "" ? userLogin : "Booker")).toUpperCase()
    readonly property string sessionName: ((sessionHelper.currentItem && sessionHelper.currentItem.sName) ? sessionHelper.currentItem.sName : "Default").toUpperCase()
    readonly property int userCount: typeof userModel !== "undefined" ? userModel.rowCount() : 0
    readonly property int sessionCount: typeof sessionModel !== "undefined" ? sessionModel.rowCount() : 0

    readonly property var menuItems: [
        { key: "password" },
        { key: "unlock", title: "UNLOCK" },
        { key: "options", title: "OPTIONS" },
        { key: "reboot", title: "RESTART" },
        { key: "poweroff", title: "SHUT DOWN" }
    ]
    readonly property var optItems: {
        var list = [ { key: "user", title: "USER", hint: "Choose who is signing in." } ]
        if (!isQuickshell) list.push({ key: "session", title: "SESSION", hint: "Choose the desktop to start after signing in." })
        list.push({ key: "back", title: "BACK", hint: "Return to the main menu." })
        return list
    }

    TextConstants { id: textConstants }
    FolderListModel { id: fontFolder; folder: Qt.resolvedUrl("font"); nameFilters: ["*.ttf", "*.otf"]; showDirs: false }
    FontLoader { id: menuFont; source: root.fontFile !== "" ? "font/" + root.fontFile : "" }

    ListView { id: sessionHelper; model: typeof sessionModel !== "undefined" ? sessionModel : null; currentIndex: root.sessionIndex; opacity: 0; width: 100; height: 100; z: -100; delegate: Item { property string sName: model.name || "" } }
    ListView { id: userHelper; model: typeof userModel !== "undefined" ? userModel : null; currentIndex: root.userIndex; opacity: 0; width: 100; height: 100; z: -100; delegate: Item { property string uName: model.realName || model.name || ""; property string uLogin: model.name || "" } }

    Timer { interval: 300; running: true; onTriggered: pwd.forceActiveFocus() }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Timer { id: idle; interval: root.idleSeconds * 1000; running: root.scene !== "title" && !root.busy; onTriggered: { pwd.text = ""; root.go("title") } }
    Timer { id: errorClear; interval: 2600; onTriggered: root.error = "" }
    Timer { id: busyTimeout; interval: 8000; onTriggered: { root.busy = false; departIn.stop(); departOut.restart() } }

    function poke() { if (idle.running) idle.restart() }

    function layerFor(name) { return name === "menu" ? menuLayer : name === "options" ? optionsLayer : titleLayer }

    function go(next) {
        if (next === scene || moving) return
        whoosh.from = layerFor(scene)
        whoosh.to = layerFor(next)
        scene = next
        if (next === "menu") menuSel = pwd.text.length > 0 ? 0 : menuSel
        if (next === "options") optSel = 0
        if (next === "title") titleVideo.play()
        whoosh.restart()
        pwd.forceActiveFocus()
    }

    function menuEnabled(i) {
        return menuItems[i].key !== "unlock" || pwd.text.length > 0
    }

    function stepMenu(dir) {
        var i = menuSel
        for (var n = 0; n < menuItems.length; n++) {
            i = (i + dir + menuItems.length) % menuItems.length
            if (menuEnabled(i)) break
        }
        menuSel = i
    }

    function cycle(key, dir) {
        if (key === "user" && userCount > 1) { userIndex = (userIndex + dir + userCount) % userCount; pwd.text = "" }
        if (key === "session" && sessionCount > 1) sessionIndex = (sessionIndex + dir + sessionCount) % sessionCount
    }

    function doLogin() {
        if (pwd.text.length === 0) { menuSel = 0; return }
        if (busy) return
        busy = true
        error = ""
        busyTimeout.restart()
        departOut.stop()
        departIn.restart()
        if (typeof sddm !== "undefined") sddm.login(userLogin, pwd.text, sessionIndex)
    }

    function activateMenu(i) {
        var key = menuItems[i].key
        if (key === "password" || key === "unlock") doLogin()
        else if (key === "options") go("options")
        else if (key === "reboot" && typeof sddm !== "undefined") sddm.reboot()
        else if (key === "poweroff" && typeof sddm !== "undefined") sddm.powerOff()
    }

    function activateOption(i) {
        var key = optItems[i].key
        if (key === "back") go("menu")
        else cycle(key, 1)
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginFailed() {
            root.busy = false
            busyTimeout.stop()
            departIn.stop()
            departOut.restart()
            pwd.text = ""
            root.menuSel = 0
            root.error = "ACCESS DENIED"
            errorClear.restart()
            denyShake.restart()
            pwd.forceActiveFocus()
        }
        function onLoginSucceeded() {
            busyTimeout.stop()
            welcome.start()
        }
    }

    TextInput {
        id: pwd
        width: 1; height: 1; opacity: 0
        focus: true
        echoMode: TextInput.Password
        cursorVisible: false
        cursorDelegate: Item {}
        onTextEdited: {
            root.poke()
            root.error = ""
            if (root.scene !== "menu") root.go("menu")
            root.menuSel = 0
        }
        Keys.onPressed: (event) => {
            root.poke()
            var k = event.key
            var printable = event.text.length > 0 && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127
            if (root.scene === "title") {
                if (!printable) { root.go("menu"); event.accepted = true }
                return
            }
            if (root.moving && !printable) { event.accepted = true; return }
            if (root.scene === "menu") {
                if (k === Qt.Key_Up || k === Qt.Key_Backtab) { root.stepMenu(-1); event.accepted = true }
                else if (k === Qt.Key_Down || k === Qt.Key_Tab) { root.stepMenu(1); event.accepted = true }
                else if (k === Qt.Key_Left || k === Qt.Key_Right) event.accepted = true
                else if (k === Qt.Key_Return || k === Qt.Key_Enter) { root.activateMenu(root.menuSel); event.accepted = true }
                else if (k === Qt.Key_Escape) {
                    if (pwd.text.length > 0) pwd.text = ""
                    else root.go("title")
                    event.accepted = true
                }
                return
            }
            if (root.scene === "options") {
                var key = root.optItems[root.optSel].key
                if (k === Qt.Key_Up || k === Qt.Key_Backtab) { root.optSel = (root.optSel - 1 + root.optItems.length) % root.optItems.length; event.accepted = true }
                else if (k === Qt.Key_Down || k === Qt.Key_Tab) { root.optSel = (root.optSel + 1) % root.optItems.length; event.accepted = true }
                else if (k === Qt.Key_Left) { root.cycle(key, -1); event.accepted = true }
                else if (k === Qt.Key_Right) { root.cycle(key, 1); event.accepted = true }
                else if (k === Qt.Key_Return || k === Qt.Key_Enter) { root.activateOption(root.optSel); event.accepted = true }
                else if (k === Qt.Key_Escape || k === Qt.Key_Backspace) { root.go("menu"); event.accepted = true }
            }
        }
    }

    component Label: Item {
        id: lbl
        property alias text: t.text
        property alias color: t.color
        property real size: 58
        property real spacing: 1
        property real maxWidth: 0
        implicitWidth: (maxWidth > 0 ? Math.min(t.implicitWidth, maxWidth / root.squeeze) : t.implicitWidth) * root.squeeze
        implicitHeight: t.implicitHeight
        width: implicitWidth
        height: implicitHeight
        Text {
            id: t
            font.family: root.family
            font.weight: root.weight
            font.pixelSize: lbl.size
            font.letterSpacing: lbl.spacing
            color: root.ink
            width: lbl.maxWidth > 0 ? Math.min(implicitWidth, lbl.maxWidth / root.squeeze) : implicitWidth
            elide: Text.ElideRight
            transform: Scale { xScale: root.squeeze }
        }
    }

    component Ornament: Canvas {
        property bool flip: false
        property color tint: root.ink
        width: 64; height: 18
        onTintChanged: requestPaint()
        onPaint: {
            var c = getContext("2d")
            c.reset()
            if (flip) { c.translate(width, 0); c.scale(-1, 1) }
            c.strokeStyle = tint
            c.fillStyle = tint
            c.lineWidth = Math.max(1, height / 9)
            var m = height / 2
            c.beginPath(); c.moveTo(width * 0.05, m); c.lineTo(width * 0.78, m); c.stroke()
            c.beginPath(); c.moveTo(width, m); c.lineTo(width * 0.78, m - height * 0.32); c.lineTo(width * 0.84, m); c.lineTo(width * 0.78, m + height * 0.32); c.closePath(); c.fill()
            c.beginPath(); c.arc(width * 0.12, m, height * 0.16, 0, Math.PI * 2); c.fill()
            c.beginPath(); c.moveTo(width * 0.28, m - height * 0.28); c.lineTo(width * 0.36, m); c.lineTo(width * 0.28, m + height * 0.28); c.stroke()
        }
    }

    component Band: Image {
        property bool board: false
        source: board ? "assets/band_board.png" : "assets/band_sign.png"
        smooth: true
    }

    component Glyph: Row {
        property string key
        property string label
        property color tint: "#3f9a3a"
        spacing: 7 * root.u
        Rectangle {
            width: Math.max(22 * root.u, keyText.implicitWidth + 12 * root.u); height: 22 * root.u; radius: height / 2
            color: tint; border.color: "#d0ffffff"; border.width: 1
            anchors.verticalCenter: parent.verticalCenter
            Text { id: keyText; anchors.centerIn: parent; text: key; color: "white"; font.pixelSize: 11 * root.u; font.bold: true }
        }
        Label { text: label; size: 19 * root.u; color: "#eae0cc"; anchors.verticalCenter: parent.verticalCenter }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        scale: 1 + root.depart * 0.22
        layer.enabled: root.depart > 0.01
        layer.effect: ZoomBlur { length: root.depart * 90 * stage.k; samples: 24 }
        width: Math.max(root.width, root.height * 16 / 9)
        height: width * 9 / 16
        readonly property real k: width / 1920

        Item {
            id: titleLayer
            anchors.fill: parent
            property real blur: 0
            layer.enabled: blur > 0.01
            layer.effect: ZoomBlur { length: titleLayer.blur * 70 * stage.k; samples: 24 }

            MediaPlayer {
                id: titleVideo
                source: Qt.resolvedUrl("assets/title.mp4")
                loops: MediaPlayer.Infinite
                videoOutput: titleOut
                Component.onCompleted: play()
            }
            VideoOutput { id: titleOut; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.min(969 * stage.k, (root.height - stage.y) - 52 * root.u) - height / 2
                text: Qt.formatDate(root.now, "dddd, MMMM d").toUpperCase() + "   ·   " + Qt.formatTime(root.now, "h:mm AP")
                size: 25 * stage.k
                spacing: 2 * stage.k
                color: "#f2ead8"
            }
        }

        Item {
            id: menuLayer
            anchors.fill: parent
            opacity: 0
            visible: opacity > 0
            property real blur: 0
            layer.enabled: blur > 0.01
            layer.effect: ZoomBlur { length: menuLayer.blur * 70 * stage.k; samples: 24 }

            Image { anchors.fill: parent; source: "assets/street.jpg"; fillMode: Image.PreserveAspectCrop; asynchronous: false }

            Item {
                id: signBoard
                x: 425 * stage.k; y: 155 * stage.k
                width: 495 * stage.k; height: 795 * stage.k
                property real reveal: 0
                property real shake: 0

                Item {
                    width: parent.width * signBoard.reveal
                    height: parent.height
                    clip: true
                    Item {
                        width: signBoard.width; height: signBoard.height
                        x: signBoard.shake

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 88 * stage.k
                            text: root.userName
                            maxWidth: 420 * stage.k
                            size: 34 * stage.k
                            spacing: 3 * stage.k
                            color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.75)
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.cycle("user", 1); root.poke() } }
                        }

                        Band {
                            x: -2 * stage.k; width: 500 * stage.k
                            height: 84 * stage.k
                            y: (199 + root.menuSel * 81) * stage.k - height / 2
                            Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        }

                        Repeater {
                            model: root.menuItems.length
                            Item {
                                id: row
                                readonly property var item: root.menuItems[index]
                                readonly property bool enabledRow: root.menuEnabled(index)
                                width: signBoard.width; height: 76 * stage.k
                                y: (199 + index * 81) * stage.k - height / 2

                                Label {
                                    anchors.centerIn: parent
                                    opacity: row.item.key === "password" && root.busy ? pulse.value : 1
                                    size: 58 * stage.k
                                    spacing: 1.5 * stage.k
                                    text: row.item.key === "password"
                                          ? (root.error !== "" ? root.error : pwd.text.length > 0 ? "•".repeat(Math.min(pwd.text.length, 14)) : "ENTER PASSWORD")
                                          : row.item.title
                                    color: row.item.key === "password" && root.error !== "" ? root.denied
                                         : row.item.key === "password" && pwd.text.length === 0 && !root.busy ? Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.45)
                                         : row.enabledRow ? root.ink : Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.3)
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: row.enabledRow ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onEntered: if (row.enabledRow) root.menuSel = index
                                    onClicked: { root.poke(); if (row.enabledRow) { root.menuSel = index; root.activateMenu(index) } pwd.forceActiveFocus() }
                                }
                            }
                        }

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 600 * stage.k
                            text: Qt.formatTime(root.now, "h:mm AP") + "  ·  " + Qt.formatDate(root.now, "dddd").toUpperCase()
                            size: 28 * stage.k
                            spacing: 2 * stage.k
                            color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.6)
                        }
                    }
                }

                SequentialAnimation {
                    id: denyShake
                    NumberAnimation { target: signBoard; property: "shake"; to: -10 * stage.k; duration: 50 }
                    NumberAnimation { target: signBoard; property: "shake"; to: 10 * stage.k; duration: 80 }
                    NumberAnimation { target: signBoard; property: "shake"; to: -6 * stage.k; duration: 70 }
                    NumberAnimation { target: signBoard; property: "shake"; to: 0; duration: 60 }
                }
            }
        }

        Item {
            id: optionsLayer
            anchors.fill: parent
            opacity: 0
            visible: opacity > 0
            property real blur: 0
            layer.enabled: blur > 0.01
            layer.effect: ZoomBlur { length: optionsLayer.blur * 70 * stage.k; samples: 24 }

            Image { anchors.fill: parent; source: "assets/board.jpg"; fillMode: Image.PreserveAspectCrop }

            Item {
                id: board
                x: 625 * stage.k; y: 110 * stage.k
                width: 990 * stage.k; height: 690 * stage.k
                property real reveal: 0

                Item {
                    width: parent.width * board.reveal
                    height: parent.height
                    clip: true

                    Label {
                        x: 490 * stage.k - width / 2
                        y: 62 * stage.k - height / 2
                        text: "OPTIONS"
                        size: 58 * stage.k
                        spacing: 2 * stage.k
                        color: root.inkDark
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.horizontalCenterOffset: -6 * stage.k
                        y: 122 * stage.k - height / 2
                        text: root.optItems[root.optSel].hint
                        size: 31 * stage.k
                        spacing: 0.5 * stage.k
                        color: "#4a2e18"
                    }

                    Band {
                        board: true
                        x: -2 * stage.k; width: 960 * stage.k
                        height: 52 * stage.k
                        y: (200 + root.optSel * 66) * stage.k - height / 2
                        Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    }

                    Repeater {
                        model: root.optItems.length
                        Item {
                            id: opt
                            readonly property var item: root.optItems[index]
                            readonly property bool cycles: item.key !== "back"
                            readonly property bool many: item.key === "user" ? root.userCount > 1 : item.key === "session" ? root.sessionCount > 1 : false
                            x: 0; width: board.width; height: 60 * stage.k
                            y: (200 + index * 66) * stage.k - height / 2

                            Label {
                                x: 58 * stage.k
                                anchors.verticalCenter: parent.verticalCenter
                                text: opt.item.title
                                size: 36 * stage.k
                                spacing: 1 * stage.k
                                color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, root.optSel === index ? 1 : 0.85)
                            }

                            Ornament {
                                visible: opt.cycles
                                flip: true
                                x: 525 * stage.k; anchors.verticalCenter: parent.verticalCenter
                                width: 52 * stage.k; height: 14 * stage.k
                                tint: opt.many ? "#a0603c1e" : "#40603c1e"
                                MouseArea { anchors.fill: parent; anchors.margins: -12 * stage.k; onClicked: { root.optSel = index; root.cycle(opt.item.key, -1); root.poke() } }
                            }

                            Label {
                                visible: opt.cycles
                                anchors.verticalCenter: parent.verticalCenter
                                x: 710 * stage.k - width / 2
                                text: opt.item.key === "user" ? root.userName : opt.item.key === "session" ? root.sessionName : ""
                                maxWidth: 260 * stage.k
                                size: 34 * stage.k
                                spacing: 1 * stage.k
                                color: root.ink
                            }

                            Ornament {
                                visible: opt.cycles
                                x: 853 * stage.k; anchors.verticalCenter: parent.verticalCenter
                                width: 52 * stage.k; height: 14 * stage.k
                                tint: opt.many ? "#a0603c1e" : "#40603c1e"
                                MouseArea { anchors.fill: parent; anchors.margins: -12 * stage.k; onClicked: { root.optSel = index; root.cycle(opt.item.key, 1); root.poke() } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.rightMargin: parent.width - 500 * stage.k
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.optSel = index
                                onClicked: { root.optSel = index; root.activateOption(index); root.poke(); pwd.forceActiveFocus() }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: flash
            anchors.fill: parent
            color: "#fff6e4"
            opacity: 0
        }
    }

    Item {
        id: hints
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 46 * root.u
        width: hintRow.width + 220 * root.u
        height: 34 * root.u
        opacity: root.scene === "title" || root.moving ? 0 : 1 - root.depart
        Behavior on opacity { enabled: root.depart === 0; NumberAnimation { duration: 250 } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 0.25; color: "#a0000000" }
                GradientStop { position: 0.75; color: "#a0000000" }
                GradientStop { position: 1.0; color: "#00000000" }
            }
        }
        Row {
            id: hintRow
            anchors.centerIn: parent
            spacing: 26 * root.u
            Glyph { key: "ESC"; label: root.scene === "options" ? "BACK" : pwd.text.length > 0 ? "CLEAR" : "BACK"; tint: "#b8352a" }
            Glyph { key: "⏎"; label: "SELECT"; tint: "#3f9a3a" }
            Glyph { visible: root.scene === "options"; key: "◀▶"; label: "CHANGE"; tint: "#c4962a" }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.scene === "title"
        onClicked: root.go("menu")
    }

    SequentialAnimation {
        id: whoosh
        property Item from: titleLayer
        property Item to: menuLayer
        ScriptAction { script: { root.moving = true; whoosh.to.opacity = 0; whoosh.to.scale = 1.45; whoosh.to.blur = 1; if (whoosh.to === menuLayer) signBoard.reveal = 0; if (whoosh.to === optionsLayer) board.reveal = 0 } }
        ParallelAnimation {
            NumberAnimation { target: whoosh.from; property: "scale"; to: 1.6; duration: 380; easing.type: Easing.InQuad }
            NumberAnimation { target: whoosh.from; property: "blur"; to: 1; duration: 380; easing.type: Easing.InQuad }
            NumberAnimation { target: flash; property: "opacity"; to: 0.55; duration: 380; easing.type: Easing.InQuad }
            SequentialAnimation {
                PauseAnimation { duration: 220 }
                NumberAnimation { target: whoosh.from; property: "opacity"; to: 0; duration: 160 }
            }
        }
        ScriptAction { script: { whoosh.to.opacity = 1; if (whoosh.from === titleLayer) titleVideo.pause() } }
        ParallelAnimation {
            NumberAnimation { target: whoosh.to; property: "scale"; to: 1; duration: 620; easing.type: Easing.OutCubic }
            NumberAnimation { target: whoosh.to; property: "blur"; to: 0; duration: 620; easing.type: Easing.OutCubic }
            NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 520; easing.type: Easing.OutQuad }
        }
        ScriptAction { script: { whoosh.from.scale = 1; whoosh.from.blur = 0; root.moving = false } }
        NumberAnimation { target: whoosh.to === menuLayer ? signBoard : board; property: "reveal"; to: 1; duration: 420; easing.type: Easing.OutQuad }
    }

    Rectangle { anchors.fill: parent; color: "#fff6e4"; opacity: root.depart * 0.92 }
    Rectangle { id: blackout; anchors.fill: parent; color: "black"; opacity: 0 }

    NumberAnimation { id: departIn; target: root; property: "depart"; to: 1; duration: 650; easing.type: Easing.InQuad }
    NumberAnimation { id: departOut; target: root; property: "depart"; to: 0; duration: 450; easing.type: Easing.OutCubic }

    SequentialAnimation {
        id: welcome
        ScriptAction { script: { departIn.stop(); departOut.stop() } }
        NumberAnimation { target: root; property: "depart"; to: 1; duration: Math.max(1, (1 - root.depart) * 400); easing.type: Easing.InQuad }
        NumberAnimation { target: blackout; property: "opacity"; to: 1; duration: 450; easing.type: Easing.InOutQuad }
    }
}
