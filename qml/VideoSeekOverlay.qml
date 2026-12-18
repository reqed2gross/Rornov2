pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: seekOverlay

    property int seekStepMs: 5000
    property int currentPositionMs: 0
    property int durationMs: 0
    property bool canSeek: true
    property color textColor: "#F5F5F5"
    property string fontFamily: "Inter"
    property int fontSize: 16

    property string _side: "right"
    property int _displaySeekSeconds: 5
    property bool _activeBadge: false
    property bool _holdingSpeed: false

    signal singleTapRequested()
    signal seekRequested(int newPosMs)
    signal speedHoldChanged(bool holding)

    function showSeekFeedback(deltaMs) {
        if (!isFinite(deltaMs) || deltaMs === 0) return
        _side = deltaMs < 0 ? "left" : "right"
        _displaySeekSeconds = Math.max(1, Math.round(Math.abs(deltaMs) / 1000))
        _activeBadge = true
        badgeHideTimer.restart()
    }

    function triggerSeek(deltaMs) {
        if (!canSeek) return
        const base = Math.max(0, currentPositionMs)
        let target = base + deltaMs
        if (durationMs > 0) {
            target = Math.max(0, Math.min(durationMs, target))
        } else {
            target = Math.max(0, target)
        }
        showSeekFeedback(deltaMs)
        seekRequested(Math.round(target))
    }

    function setHolding(holding) {
        const next = Boolean(holding)
        if (_holdingSpeed === next) return
        _holdingSpeed = next
        speedHoldChanged(_holdingSpeed)
    }

    onVisibleChanged: function() {
        if (!visible) {
            setHolding(false)
            _activeBadge = false
            badgeHideTimer.stop()
        }
    }

    onEnabledChanged: function() {
        if (!enabled) {
            setHolding(false)
            _activeBadge = false
            badgeHideTimer.stop()
        }
    }

    Timer {
        id: badgeHideTimer
        interval: 450
        repeat: false
        onTriggered: function() { seekOverlay._activeBadge = false }
    }

    Timer {
        id: holdTimer
        interval: 350
        repeat: false
        onTriggered: function() {
            if (tapHandler.pressed) {
                seekOverlay.setHolding(true)
            }
        }
    }

    TapHandler {
        id: tapHandler
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onSingleTapped: function(eventPoint, button) {
            seekOverlay.singleTapRequested()
        }
        onDoubleTapped: function(eventPoint, button) {
            holdTimer.stop()
            seekOverlay.setHolding(false)
            const isLeft = eventPoint.position.x < seekOverlay.width * 0.5
            const step = Math.max(500, seekOverlay.seekStepMs)
            seekOverlay.triggerSeek(isLeft ? -step : step)
        }
        onPressedChanged: function() {
            if (pressed) {
                holdTimer.restart()
            } else {
                holdTimer.stop()
                seekOverlay.setHolding(false)
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: seekOverlay._activeBadge || badgeAnim.running
        opacity: seekOverlay._activeBadge ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation {
                id: badgeAnim
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            width: 116
            height: 116
            radius: 58
            x: seekOverlay._side === "left" ? 28 : Math.max(28, parent.width - width - 28)
            anchors.verticalCenter: parent.verticalCenter
            color: "#D9111114"
            border.width: 1
            border.color: "#5529292F"

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 3

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: seekOverlay._side === "left" ? "←" : "→"
                    color: seekOverlay.textColor
                    font.family: seekOverlay.fontFamily
                    font.pixelSize: 28
                    font.bold: true
                }

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: (seekOverlay._side === "left" ? "−" : "+")
                          + seekOverlay._displaySeekSeconds + " сек"
                    color: seekOverlay.textColor
                    font.family: seekOverlay.fontFamily
                    font.pixelSize: seekOverlay.fontSize
                    font.bold: true
                }
            }
        }
    }
}