import QtQuick
import QtQuick.Controls as Controls

Controls.Slider {
	id: control

	property var tokens: DesignSystem

	implicitHeight: Math.max(tokens.controlHeight, 24)
	Accessible.role: Accessible.Slider

	background: Item {
		x: control.leftPadding
		y: control.topPadding + (control.availableHeight - height) / 2
		width: control.availableWidth
		height: 24

		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			width: parent.width
			height: 4
			radius: height / 2
			color: control.tokens.border
		}

		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			width: Math.max(0, control.visualPosition * parent.width)
			height: 4
			radius: height / 2
			color: control.enabled ? control.tokens.accent : control.tokens.textSecondary
		}
	}

	handle: Rectangle {
		implicitWidth: 18
		implicitHeight: 18
		x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
		y: control.topPadding + (control.availableHeight - height) / 2
		radius: width / 2
		color: control.enabled ? control.tokens.accent : control.tokens.textSecondary
		border.width: control.activeFocus ? 3 : 2
		border.color: control.activeFocus ? control.tokens.textPrimary : control.tokens.card
		scale: control.pressed ? 1.15 : 1.0
		Behavior on scale {
			NumberAnimation { duration: control.tokens.durationFast; easing.type: control.tokens.easingStandard }
		}
	}
}
