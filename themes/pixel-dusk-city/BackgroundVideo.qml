import QtQuick
import QtQuick.Window
import QtMultimedia

Item {
    readonly property real s: Screen.height / 768
    anchors.fill: parent

        MediaPlayer {
            id: mediaplayer
            source: config.background || "bg.mp4"
            autoPlay: true
            loops: MediaPlayer.Infinite
            videoOutput: videoOutput
        }
        


    VideoOutput {
        id: videoOutput
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}

