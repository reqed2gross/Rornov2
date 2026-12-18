import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

Controls.Popup {
	id: control

	property var tokens: DesignSystem
	property string message: ""
	property int timeout: 2800
	signal dismissed()

	width: Math.min(parent ? parent.width - tokens.space5 : 420, 420)
	height: tokens.iconButtonSize + tokens.space4
	padding: tokens.space2
	modal: false
	focus: false
	closePolicy: Controls.Popup.NoAutoClose
	onOpened: dismissalTimer.restart()
	onClosed: {
		dismissalTimer.stop()
		dismissed()
	}

	Timer {
		id: dismissalTimer
		interval: control.timeout
		repeat: false
		onTriggered: control.close()
	}

	background: Rectangle {
		radius: control.tokens.radiusControl
		color: control.tokens.card
		border.width: 1
		border.color: control.tokens.accent
	}

	contentItem: RowLayout {
		spacing: control.tokens.space3

		Rectangle {
			Layout.preferredWidth: 3
			Layout.fillHeight: true
			radius: width / 2
			color: control.tokens.accent
		}

		Controls.Label {
			Layout.fillWidth: true
			text: control.message
			color: control.tokens.textPrimary
			font.family: control.tokens.fontFamily
			font.pixelSize: control.tokens.fontBody
			wrapMode: Text.WordWrap
			verticalAlignment: Text.AlignVCenter
		}

		IconButton {
			tokens: control.tokens
			iconName: "close"
			tooltipText: qsTr("Dismiss notification")
			accessibleLabel: tooltipText
			implicitWidth: 32
			implicitHeight: 32
			onClicked: control.close()
		}
	}
}
