import QtQuick

Item {
    id: exit
    anchors.fill: parent
    property real progress: 0
    property real frame: 0
    signal finished()

    function start() { open.restart() }

    component Half: ShaderEffect {
        property real mirrored: 0
        property real progress: exit.progress
        property variant source: Image {
            source: "assets/cloth.jpg"
            sourceClipRect: Qt.rect(mirrored * 960, 0, 960, 1080)
            visible: false
        }
        width: 960; height: 1080
        x: mirrored * 960
        mesh: GridMesh { resolution: Qt.size(2, 64) }
        vertexShader: "shaders/curtain.vert.qsb"
        fragmentShader: "shaders/curtain.frag.qsb"
    }

    Item {
        anchors.centerIn: parent
        width: 1920; height: 1080
        scale: Math.max(exit.width / 1920, exit.height / 1080)

        Half { mirrored: 0 }
        Half { mirrored: 1 }
        Image { source: "assets/valance.png"; y: -exit.frame * 240 }
        Image { source: "assets/fringe.png"; y: 1022 + exit.frame * 62 }
    }

    SequentialAnimation {
        id: open
        PauseAnimation { duration: 80 }
        ParallelAnimation {
            NumberAnimation { target: exit; property: "progress"; from: 0; to: 1; duration: 1100; easing.type: Easing.InOutSine }
            SequentialAnimation {
                PauseAnimation { duration: 700 }
                NumberAnimation { target: exit; property: "frame"; from: 0; to: 1; duration: 450; easing.type: Easing.InCubic }
            }
        }
        ScriptAction { script: exit.finished() }
    }
}
