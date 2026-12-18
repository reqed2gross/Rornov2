pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtMultimedia

Item {
    id: scrubPreview

    property url videoSource: ""
    property alias sourceUrl: scrubPreview.videoSource
    property int previewPositionMs: 0
    property int durationMs: 0
    property real handleX: 0
    property real requestedY: 0
    property bool active: false
    property color surfaceColor: "#18181D"
    property alias surfaceCol: scrubPreview.surfaceColor
    property color textColor: "#F5F5F5"
    property alias textCol: scrubPreview.textColor
    property color accentColor: "#FF7900"
    property color strokeColor: "#29292F"
    property string fontFamily: "Inter"
    property int fontSize: 13

    width: 196
    height: 128
    x: Math.max(8, Math.min(Math.max(8, parent.width - width - 8), handleX - width / 2))
    y: Math.max(8, Math.min(Math.max(8, parent.height - height - 8), requestedY))
    visible: active
    opacity: active ? 1.0 : 0.0
    clip: true

    Behavior on opacity {
        NumberAnimation {
            duration: 130
            easing.type: Easing.OutCubic
        }
    }

    function formatMs(ms) {
        if (typeof ms !== "number" || !isFinite(ms) || ms < 0) return "0:00"
        const totalSec = Math.floor(ms / 1000)
        const mins = Math.floor(totalSec / 60)
        const secs = totalSec % 60
        return mins + ":" + (secs < 10 ? "0" + secs : secs)
    }

    function releasePlayer() {
        seekDebounce.stop()
        scrubPlayer.stop()
        scrubPlayer.source = ""
    }

    onActiveChanged: function() {
        if (!active) {
            releasePlayer()
        } else if (String(sourceUrl).length > 0) {
            scrubPlayer.source = sourceUrl
            seekDebounce.restart()
        }
    }

    onSourceUrlChanged: function() {
        if (active) {
            scrubPlayer.source = sourceUrl
            seekDebounce.restart()
        }
    }

    onPreviewPositionMsChanged: function() {
        if (active && String(scrubPlayer.source).length > 0) {
            seekDebounce.restart()
        }
    }

    Timer {
        id: seekDebounce
        interval: 80
        repeat: false
        onTriggered: function() {
            if (!scrubPreview.active || scrubPlayer.source === "") return
            if (scrubPlayer.mediaStatus === MediaPlayer.LoadedMedia
                    || scrubPlayer.mediaStatus === MediaPlayer.BufferedMedia) {
                scrubPlayer.pause()
                const target = Math.max(0, scrubPreview.previewPositionMs)
                if (scrubPlayer.seekable) {
                    scrubPlayer.position = scrubPlayer.duration > 0
                            ? Math.min(scrubPlayer.duration, target)
                            : target
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: scrubPreview.surfaceColor
        border.width: 1
        border.color: scrubPreview.strokeColor

        MediaPlayer {
            id: scrubPlayer
            audioOutput: AudioOutput {
                muted: true
                volume: 0.0
            }
            videoOutput: scrubVideoOut
            onMediaStatusChanged: function() {
                if (scrubPreview.active
                        && (mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia)) {
                    seekDebounce.restart()
                }
            }
        }

        VideoOutput {
            id: scrubVideoOut
            anchors.fill: parent
            anchors.margins: 2
            fillMode: VideoOutput.PreserveAspectCrop
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 26
            radius: 12
            color: "#CC000000"

            Label {
                anchors.centerIn: parent
                text: scrubPreview.formatMs(scrubPreview.previewPositionMs)
                      + (scrubPreview.durationMs > 0 ? " / " + scrubPreview.formatMs(scrubPreview.durationMs) : "")
                color: scrubPreview.textColor
                font.family: scrubPreview.fontFamily
                font.pixelSize: scrubPreview.fontSize
                font.bold: true
            }
        }
    }
}