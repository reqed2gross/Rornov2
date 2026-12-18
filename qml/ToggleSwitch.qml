import QtQuick
import QtQuick.Controls as Controls

Controls.Switch {
	id: control

	property var tokens: DesignSystem

	implicitHeight: tokens.controlHeight
	spacing: tokens.space3
	Accessible.role: Accessible.CheckBox
	Accessible.name: text

	indicator: Rectangle {
		implicitWidth: 50
		implicitHeight: 28
		x: control.leftPadding
		y: control.height * 0.5 - height * 0.5
		radius: height / 2
		color: control.checked ? control.tokens.accent
							   : Qt.rgba(control.tokens.textSecondary.r,
										 control.tokens.textSecondary.g,
										 control.tokens.textSecondary.b, 0.22)
		border.width: control.activeFocus ? 2 : 1
		border.color: control.activeFocus ? control.tokens.accent
										  : (control.checked ? control.tokens.accent : control.tokens.border)
		opacity: control.enabled ? 1.0 : control.tokens.disabledOpacity
		Behavior on color {
			ColorAnimation { duration: control.tokens.durationStandard; easing.type: control.tokens.easingEmphasized }
		}

		Rectangle {
			width: 22
			height: 22
			y: 3
			x: control.checked ? parent.width - width - 3 : 3
			radius: width / 2
			color: control.tokens.textPrimary
			Behavior on x {
				NumberAnimation { duration: control.tokens.durationFast; easing.type: control.tokens.easingStandard }
			}
		}
	}

	contentItem: Controls.Label {
		text: control.text
		color: control.enabled ? control.tokens.textPrimary : control.tokens.textSecondary
		font.family: control.tokens.fontFamily
		font.pixelSize: control.tokens.fontBody
		wrapMode: Text.WordWrap
		verticalAlignment: Text.AlignVCenter
		leftPadding: control.indicator.width + control.spacing
	}
}
