import QtQuick
import QtQuick.Controls as Controls

Controls.TextField {
	id: control

	property var tokens: DesignSystem

	color: tokens.textPrimary
	placeholderTextColor: tokens.textSecondary
	font.family: tokens.fontFamily
	font.pixelSize: tokens.fontBody
	implicitHeight: tokens.controlHeight
	leftPadding: tokens.space4
	rightPadding: tokens.space4
	Accessible.role: Accessible.EditableText

	background: Rectangle {
		radius: control.tokens.radiusControl
		color: control.enabled
			? (control.hovered ? control.tokens.cardHover : control.tokens.card)
			: control.tokens.surface
		border.width: control.activeFocus ? 2 : 1
		border.color: control.activeFocus ? control.tokens.accent : control.tokens.border
		opacity: control.enabled ? 1.0 : control.tokens.disabledOpacity
		Behavior on border.color {
			ColorAnimation { duration: control.tokens.durationFast; easing.type: control.tokens.easingEmphasized }
		}
	}
}
