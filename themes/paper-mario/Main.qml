import QtQuick
import QtQuick.Window
import QtMultimedia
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
    property bool closing: false
    property bool leaving: false
    property string shown: "intro"
    property bool landed: false
    readonly property int handover: 3033
    property int fileSel: 0
    property int boxSel: 0
    property bool busy: false
    property bool success: false
    property string error: ""
    property date now: new Date()
    property point pointer: Qt.point(-1, -1)

    readonly property bool filesUp: scene === "files" && !closing && !leaving
    readonly property bool confirmUp: scene === "confirm" && !closing && !leaving
    readonly property int idleSeconds: Number(config.idleTimeout) > 0 ? Number(config.idleTimeout) : 45
    readonly property string family: fontFolder.count > 0 ? gameFont.name : "Noto Sans"

    readonly property color ink: "#35353c"
    readonly property color accent: "#dc5f66"

    readonly property string userLogin: (userHelper.currentItem && userHelper.currentItem.uLogin) ? userHelper.currentItem.uLogin : (typeof userModel !== "undefined" && userModel.lastUser ? userModel.lastUser : "")
    readonly property string userName: (userHelper.currentItem && userHelper.currentItem.uName) ? userHelper.currentItem.uName : (userLogin !== "" ? userLogin : "Mario")
    readonly property string sessionName: (sessionHelper.currentItem && sessionHelper.currentItem.sName) ? sessionHelper.currentItem.sName : "Default"
    readonly property int userCount: typeof userModel !== "undefined" ? userModel.rowCount() : 0
    readonly property int sessionCount: typeof sessionModel !== "undefined" ? sessionModel.rowCount() : 0

    readonly property var files: [
        { key: "user", art: "user", title: userName },
        isQuickshell ? { key: "date", art: "red", title: "Today" } : { key: "session", art: "red", title: "Desktop" },
        { key: "reboot", art: "green", title: "Restart" },
        { key: "poweroff", art: "yellow", title: "Shut Down" }
    ]

    readonly property string question: {
        if (scene === "files") return "Which file will you use to play?"
        if (error !== "") return error
        if (busy) return "Opening the curtain..."
        if (pwd.text.length === 0) return "Enter your password."
        return "Start with " + userName + "?"
    }

    TextConstants { id: textConstants }
    FolderListModel { id: fontFolder; folder: Qt.resolvedUrl("font"); nameFilters: ["*.ttf", "*.otf"]; showDirs: false }
    FontLoader { id: gameFont; source: fontFolder.count > 0 ? "font/" + fontFolder.get(0, "fileName") : "" }

    ListView { id: sessionHelper; model: typeof sessionModel !== "undefined" ? sessionModel : null; currentIndex: root.sessionIndex; opacity: 0; width: 100; height: 100; z: -100; delegate: Item { property string sName: model.name || "" } }
    ListView { id: userHelper; model: typeof userModel !== "undefined" ? userModel : null; currentIndex: root.userIndex; opacity: 0; width: 100; height: 100; z: -100; delegate: Item { property string uName: model.realName || model.name || ""; property string uLogin: model.name || "" } }

    Timer { interval: 300; running: true; onTriggered: pwd.forceActiveFocus() }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Timer { id: idle; interval: root.idleSeconds * 1000; running: root.scene !== "title" && !root.busy && !root.success; onTriggered: { pwd.text = ""; root.showTitle() } }
    Timer { id: errorClear; interval: 2600; onTriggered: root.error = "" }
    Timer { id: busyTimeout; interval: 8000; onTriggered: root.busy = false }
    Timer { id: leaveTimer; interval: 260; onTriggered: root.playTitle() }
    Timer { id: closeGuard; interval: 2200; onTriggered: root.endClose() }

    function poke() { if (idle.running) idle.restart() }

    function pointerMoved(area, x, y) {
        var p = area.mapToItem(root, x, y)
        var moved = pointer.x >= 0 && (Math.abs(p.x - pointer.x) > 1 || Math.abs(p.y - pointer.y) > 1)
        pointer = Qt.point(p.x, p.y)
        return moved
    }

    function playTitle() {
        leaving = false
        scene = "title"
        closePlayer.stop()
        loopPlayer.stop()
        loopPlayer.pause()
        shown = "intro"
        landed = false
        introPlayer.stop()
        introPlayer.play()
    }

    function showTitle() {
        if (scene === "title" || leaving) return
        error = ""
        leaving = true
        leaveTimer.restart()
    }

    function leaveTitle(next) {
        if (scene !== "title") return
        fileSel = 0
        boxSel = 0
        var covered = shown === "intro" && introPlayer.position < 450
        scene = next
        if (covered) { endClose(); return }
        closing = true
        closePlayer.stop()
        closePlayer.play()
        closeGuard.restart()
    }

    function endClose() {
        closeGuard.stop()
        closing = false
        landed = false
        shown = "none"
        introPlayer.stop()
        loopPlayer.stop()
        closePlayer.stop()
    }

    function openConfirm() {
        scene = "confirm"
        boxSel = 0
        error = ""
        pwd.forceActiveFocus()
    }

    function backToFiles() {
        pwd.text = ""
        error = ""
        fileSel = 0
        scene = "files"
    }

    function cycleUser(dir) {
        if (userCount > 1 && !busy) { userIndex = (userIndex + dir + userCount) % userCount; pwd.text = ""; error = "" }
    }

    function activateFile(i) {
        var key = files[i].key
        if (key === "user") openConfirm()
        else if (key === "session") { if (sessionCount > 1) sessionIndex = (sessionIndex + 1) % sessionCount }
        else if (key === "reboot" && typeof sddm !== "undefined") sddm.reboot()
        else if (key === "poweroff" && typeof sddm !== "undefined") sddm.powerOff()
    }

    function moveFile(dx, dy) {
        var col = (fileSel % 2 + dx + 2) % 2
        var row = (Math.floor(fileSel / 2) + dy + 2) % 2
        fileSel = row * 2 + col
    }

    function doLogin() {
        if (pwd.text.length === 0) { boxSel = 0; nudge.restart(); return }
        if (busy || success) return
        busy = true
        error = ""
        busyTimeout.restart()
        press.restart()
        if (typeof sddm !== "undefined") sddm.login(userLogin, pwd.text, sessionIndex)
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginFailed() {
            root.busy = false
            busyTimeout.stop()
            pwd.text = ""
            root.boxSel = 0
            root.error = "Wrong password! Try again."
            errorClear.restart()
            nudge.restart()
            pwd.forceActiveFocus()
        }
        function onLoginSucceeded() {
            busyTimeout.stop()
            root.success = true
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
        readOnly: root.busy || root.success
        onTextEdited: {
            root.poke()
            root.error = ""
            if (root.leaving) { leaveTimer.stop(); root.leaving = false }
            if (root.scene === "title") root.leaveTitle("confirm")
            else if (root.scene === "files") root.openConfirm()
            root.boxSel = 0
        }
        Keys.onPressed: (event) => {
            root.poke()
            var k = event.key
            var printable = event.text.length > 0 && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127
            if (root.success) { event.accepted = true; return }
            if (root.scene === "title") {
                if (!printable) { root.leaveTitle("files"); event.accepted = true }
                return
            }
            if ((root.closing || root.leaving) && !printable) { event.accepted = true; return }
            var enter = k === Qt.Key_Return || k === Qt.Key_Enter
            if (root.scene === "files") {
                if (k === Qt.Key_Left) root.moveFile(-1, 0)
                else if (k === Qt.Key_Right) root.moveFile(1, 0)
                else if (k === Qt.Key_Up) root.moveFile(0, -1)
                else if (k === Qt.Key_Down) root.moveFile(0, 1)
                else if (k === Qt.Key_Tab) root.fileSel = (root.fileSel + 1) % 4
                else if (k === Qt.Key_Backtab) root.fileSel = (root.fileSel + 3) % 4
                else if (enter) root.activateFile(root.fileSel)
                else if (k === Qt.Key_Escape || k === Qt.Key_Backspace) root.showTitle()
                else return
                event.accepted = true
                return
            }
            if (k === Qt.Key_Up || k === Qt.Key_Down || k === Qt.Key_Tab || k === Qt.Key_Backtab) root.boxSel = 1 - root.boxSel
            else if (k === Qt.Key_Left) root.cycleUser(-1)
            else if (k === Qt.Key_Right) root.cycleUser(1)
            else if (enter) { if (root.boxSel === 0) root.doLogin(); else if (!root.busy) root.backToFiles() }
            else if (k === Qt.Key_Escape) { if (!root.busy) { if (pwd.text.length > 0) { pwd.text = ""; root.error = "" } else root.backToFiles() } }
            else return
            event.accepted = true
        }
    }

    component Label: Text {
        property real size: 44
        property bool heavy: false
        property real maxWidth: 0
        font.family: root.family
        font.pixelSize: size
        color: root.ink
        style: heavy ? Text.Outline : Text.Normal
        styleColor: color
        width: maxWidth > 0 ? Math.min(implicitWidth, maxWidth) : implicitWidth
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }

    component Badge: Row {
        property string key
        property string label
        property color tint
        spacing: 9
        Rectangle {
            width: Math.max(34, keyText.implicitWidth + 16); height: 34; radius: 17
            color: tint; border.color: "#f4ecdf"; border.width: 2
            anchors.verticalCenter: parent.verticalCenter
            Text { id: keyText; anchors.centerIn: parent; text: key; color: "white"; font.family: root.family; font.pixelSize: 19 }
        }
        Text { text: label; color: "white"; font.family: root.family; font.pixelSize: 31; style: Text.Outline; styleColor: "#4a1c14"; anchors.verticalCenter: parent.verticalCenter }
    }

    component Hand: Image {
        source: "assets/hand.png"
        width: 100; height: 80
        property real bob: 0
        transform: Translate { x: bob }
        SequentialAnimation on bob {
            loops: Animation.Infinite
            NumberAnimation { to: -9; duration: 360; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0; duration: 360; easing.type: Easing.InOutSine }
        }
    }

    component FileCard: Item {
        id: card
        property int slot: 0
        readonly property var file: root.files[slot]
        readonly property bool isUser: slot === 0
        readonly property bool picked: root.confirmUp && isUser
        readonly property bool lit: picked || (root.filesUp && root.fileSel === slot)
        readonly property int side: slot % 2 === 0 ? -1 : 1
        property real cx: picked ? 961 : root.filesUp ? (slot % 2 === 0 ? 531 : 1390) : 960 + side * 1500
        property real cy: picked ? (root.success ? -420 : 458) : slot < 2 ? 389 : 789
        property real zoom: picked ? 1 : root.filesUp && root.fileSel === slot ? 0.792 : 0.709
        property real shake: 0
        width: 1030; height: 469
        x: cx - width / 2 + shake; y: cy - height / 2
        scale: zoom
        z: picked || lit ? 2 : 1
        visible: x < 1920 && x + width > 0 && y + height > 0
        Behavior on cx { NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }
        Behavior on cy { NumberAnimation { duration: 340; easing.type: root.success ? Easing.InBack : Easing.OutCubic } }
        Behavior on zoom { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

        Image { source: "assets/card_" + card.file.art + ".png"; smooth: true; mipmap: true }
        Image { source: "assets/card_" + card.file.art + "_dim.png"; smooth: true; mipmap: true; opacity: card.lit ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 140 } } }

        Item {
            anchors.fill: parent
            opacity: card.lit ? 1 : 0.8

            Label {
                x: 515 - width / 2; y: 46 - height / 2
                text: card.file.title
                maxWidth: 510
                size: 52; heavy: true
                color: card.isUser ? "#0d3355" : "#26140c"
            }

            Item {
                visible: card.isUser
                anchors.fill: parent

                Label { x: 90; y: 140 - height / 2; text: card.picked ? "Name" : "File" }
                Label { x: 548 - width / 2; y: 140 - height / 2; text: card.picked ? root.userName : "1"; maxWidth: 420; size: 48 }
                Label { x: 90; y: 214 - height / 2; text: card.picked ? "Password" : "Time" }
                Label {
                    id: secret
                    x: 548 - width / 2; y: 214 - height / 2
                    text: !card.picked ? Qt.formatTime(root.now, "h:mm AP") : pwd.text.length > 0 ? "•".repeat(Math.min(pwd.text.length, 18)) : "_"
                    size: !card.picked ? 52 : pwd.text.length > 12 ? 40 : 52
                    SequentialAnimation on opacity {
                        running: card.picked && pwd.text.length === 0
                        loops: Animation.Infinite
                        onRunningChanged: if (!running) secret.opacity = 1
                        NumberAnimation { to: 0.2; duration: 420 }
                        NumberAnimation { to: 1; duration: 420 }
                    }
                }

                Repeater {
                    model: 7
                    Image {
                        id: star
                        readonly property bool on: card.picked ? index < pwd.text.length : index < 2
                        source: "assets/star_" + ["silver", "green", "red", "blue", "yellow", "pink", "purple"][index] + ".png"
                        x: 119 + index * 115; y: 274
                        scale: on ? 1 : 0.3
                        opacity: on ? 1 : 0
                        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                        SequentialAnimation on rotation {
                            running: root.busy && card.isUser
                            onRunningChanged: if (!running) star.rotation = 0
                            loops: Animation.Infinite
                            PauseAnimation { duration: index * 70 }
                            NumberAnimation { from: 0; to: 360; duration: 520; easing.type: Easing.InOutQuad }
                            PauseAnimation { duration: (6 - index) * 70 }
                        }
                    }
                }

                Label { x: 263 - width / 2; y: 418 - height / 2; text: Qt.formatDate(root.now, "dddd"); size: 40; color: "#f4fbff" }
                Label { x: 743 - width / 2; y: 418 - height / 2; text: Qt.formatDate(root.now, "MM/dd/yyyy"); size: 40; color: "#f4fbff" }
            }

            Label {
                visible: !card.isUser
                x: 515 - width / 2; y: 176 - height / 2
                maxWidth: 780
                size: 48
                text: card.file.key === "session" ? root.sessionName
                    : card.file.key === "date" ? Qt.formatDate(root.now, "dddd, MMMM d")
                    : card.file.key === "reboot" ? "From the beginning" : "Take a break"
            }

            Label {
                visible: card.file.key === "session" && root.sessionCount > 1
                x: 515 - width / 2; y: 418 - height / 2
                text: "Confirm to change"
                size: 40
                color: "#fff4ee"
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.filesUp || card.picked
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: (mouse) => { if (root.pointerMoved(this, mouse.x, mouse.y) && root.filesUp) root.fileSel = card.slot }
            onClicked: {
                root.poke()
                if (root.filesUp) { root.fileSel = card.slot; root.activateFile(card.slot) }
                else root.cycleUser(1)
                pwd.forceActiveFocus()
            }
        }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        width: 1920; height: 1080
        scale: Math.max(root.width / 1920, root.height / 1080)
        readonly property real visibleW: root.width / scale
        readonly property real visibleH: root.height / scale

        Image { anchors.fill: parent; source: "assets/curtain.jpg" }
        Image { anchors.fill: parent; source: "assets/loop.jpg"; visible: root.landed || (root.scene === "title" && introPlayer.error !== MediaPlayer.NoError) }

        MediaPlayer {
            id: introPlayer
            source: Qt.resolvedUrl("assets/intro.mp4")
            videoOutput: introOut
            Component.onCompleted: play()
            onPositionChanged: (position) => {
                if (root.scene !== "title") return
                if (position > 1500) root.landed = true
                if (position >= root.handover && loopPlayer.playbackState !== MediaPlayer.PlayingState) loopPlayer.play()
            }
            onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia && root.scene === "title") loopPlayer.play()
        }
        MediaPlayer {
            id: loopPlayer
            source: Qt.resolvedUrl("assets/loop.mp4")
            videoOutput: loopOut
            loops: MediaPlayer.Infinite
            Component.onCompleted: pause()
            onPositionChanged: (position) => { if (position > 60 && playbackState === MediaPlayer.PlayingState && root.scene === "title") root.shown = "loop" }
        }
        MediaPlayer {
            id: closePlayer
            source: Qt.resolvedUrl("assets/close.mp4")
            videoOutput: closeOut
            onPositionChanged: (position) => { if (position > 30 && root.closing) { root.shown = "close"; root.landed = false } }
            onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia && root.closing) root.endClose()
        }

        VideoOutput { id: introOut; anchors.fill: parent; opacity: root.shown === "intro" ? 1 : 0 }
        VideoOutput { id: loopOut; anchors.fill: parent; opacity: root.shown === "loop" ? 1 : 0 }
        VideoOutput { id: closeOut; anchors.fill: parent; opacity: root.shown === "close" ? 1 : 0 }

        MouseArea {
            anchors.fill: parent
            enabled: root.scene === "title"
            onClicked: { root.leaveTitle("files"); pwd.forceActiveFocus() }
        }

        Item {
            id: banner
            x: 362; width: 1198; height: 150
            y: (root.filesUp || root.confirmUp) && !root.success ? 0 : -180
            visible: y > -180
            Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutBack } }
            Rectangle { x: 23; width: 3; height: 62; color: "#d8c9c0" }
            Rectangle { x: 1174; width: 3; height: 62; color: "#d8c9c0" }
            Rectangle {
                y: 50; width: parent.width; height: 98; radius: 30
                gradient: Gradient {
                    GradientStop { position: 0; color: "#e6e2d3d3" }
                    GradientStop { position: 1; color: "#e6d2c0c1" }
                }
                border.color: "#80ffffff"; border.width: 2
            }
            Repeater {
                model: [24, 1175]
                Rectangle { x: modelData - 7; y: 55; width: 14; height: 14; radius: 7; color: "#b7262c"; border.color: "#f2d6d6"; border.width: 2 }
            }
            Label {
                x: 599 - width / 2; y: 101 - height / 2
                text: root.question
                maxWidth: 1100
                size: 46
                color: root.error !== "" ? "#a3141c" : "#3b3436"
            }
        }

        FileCard { slot: 0; id: userCard }
        FileCard { slot: 1 }
        FileCard { slot: 2 }
        FileCard { slot: 3 }

        Hand {
            visible: root.filesUp
            z: 3
            x: (root.fileSel % 2 === 0 ? 531 : 1390) - 453
            y: (root.fileSel < 2 ? 389 : 789) - 69
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }

        Item {
            id: box
            x: 728; width: 468; height: 260
            y: root.confirmUp && !root.success ? 749 : 1120
            visible: y < 1120
            property real squash: 1
            transform: Scale { origin.x: 234; origin.y: 130; xScale: box.squash; yScale: box.squash }
            Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }

            Image { source: "assets/box.png" }
            Image {
                source: "assets/button_on.png"
                x: 21; y: root.boxSel === 0 ? 40 : 142
                Behavior on y { NumberAnimation { duration: 100 } }
            }

            Label { x: 52; y: 83 - height / 2; text: "Start"; color: root.boxSel === 0 ? root.accent : root.ink; opacity: pwd.text.length === 0 ? 0.45 : 1 }
            Label { x: 52; y: 183 - height / 2; text: "Back"; color: root.boxSel === 1 ? root.accent : root.ink }
            Rectangle {
                x: 369; y: 161; width: 54; height: 46; radius: 23
                color: "#d9a520"
                Text { anchors.centerIn: parent; text: "Esc"; color: "white"; font.family: root.family; font.pixelSize: 22 }
            }

            MouseArea {
                x: 22; y: 40; width: 422; height: 82
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onPositionChanged: (mouse) => { if (root.pointerMoved(this, mouse.x, mouse.y)) root.boxSel = 0 }
                onClicked: { root.poke(); root.doLogin(); pwd.forceActiveFocus() }
            }
            MouseArea {
                x: 22; y: 142; width: 422; height: 82
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onPositionChanged: (mouse) => { if (root.pointerMoved(this, mouse.x, mouse.y)) root.boxSel = 1 }
                onClicked: { root.poke(); if (!root.busy) root.backToFiles(); pwd.forceActiveFocus() }
            }

            Hand {
                x: -48; y: root.boxSel === 0 ? 52 : 153
                Behavior on y { NumberAnimation { duration: 100 } }
            }
        }

        Row {
            x: (1920 + Math.min(1920, stage.visibleW)) / 2 - width - 22
            y: (1080 + Math.min(1080, stage.visibleH)) / 2 - height - 14
            spacing: 26
            opacity: (root.filesUp || root.confirmUp) && !root.success ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Badge { visible: root.confirmUp && root.userCount > 1; key: "◀▶"; label: "Player"; tint: "#2f8fd8" }
            Badge { key: "Esc"; label: "Back"; tint: "#d9a520" }
            Badge { key: "⏎"; label: "Confirm"; tint: "#d8646c" }
        }

        SequentialAnimation {
            id: nudge
            NumberAnimation { target: userCard; property: "shake"; to: -22; duration: 55 }
            NumberAnimation { target: userCard; property: "shake"; to: 20; duration: 85 }
            NumberAnimation { target: userCard; property: "shake"; to: -12; duration: 75 }
            NumberAnimation { target: userCard; property: "shake"; to: 0; duration: 65 }
        }

        SequentialAnimation {
            id: press
            NumberAnimation { target: box; property: "squash"; to: 0.9; duration: 90 }
            NumberAnimation { target: box; property: "squash"; to: 1; duration: 220; easing.type: Easing.OutBack }
        }
    }

    Rectangle { id: blackout; anchors.fill: parent; color: "black"; visible: false }
    Exit { id: curtainExit; visible: false }

    SequentialAnimation {
        id: welcome
        PauseAnimation { duration: 430 }
        ScriptAction { script: { if (!root.isQuickshell) { blackout.visible = true; curtainExit.visible = true; curtainExit.start() } } }
    }
}
