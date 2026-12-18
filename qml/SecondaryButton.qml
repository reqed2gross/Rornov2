import QtQuick
import QtQuick.Controls as Controls

Controls.Button {
	id: control

	property var tokens: DesignSystem
	property color bg: tokens.surface
	property color fg: tokens.textPrimary
	property color borderColor: "transparent"
	property real fontScale: 1.0
	property int minPx: tokens.fontButton
	property bool bold: false
	property int radiusSize: tokens.radiusControl

	readonly property color resolvedHoverBg: bg === tokens.accent
		? tokens.accentHover : Qt.lighter(bg, 1.08)

	implicitHeight: tokens.controlHeight
	implicitWidth: Math.max(tokens.controlHeight, implicitContentWidth + leftPadding + rightPadding)
	leftPadding: tokens.space3
	rightPadding: tokens.space3
	Accessible.role: Accessible.Button
	Accessible.name: text

	background: Rectangle {
		radius: control.radiusSize
		color: control.pressed ? Qt.darker(control.bg, 1.08)
							   : (control.hovered ? control.resolvedHoverBg : control.bg)
		border.width: control.activeFocus ? 2 : (control.borderColor === "transparent" ? 0 : 1)
		border.color: control.activeFocus ? control.tokens.accent : control.borderColor
		opacity: !control.enabled ? control.tokens.disabledOpacity : 1.0
		scale: control.pressed ? 0.97 : 1.0
		Behavior on scale {
			NumberAnimation { duration: control.tokens.durationFast; easing.type: control.tokens.easingStandard }
		}
		Behavior on color {
			ColorAnimation { duration: control.tokens.durationStandard; easing.type: control.tokens.easingEmphasized }
		}
	}

	contentItem: Controls.Label {
		text: control.text
		color: control.enabled ? control.fg : control.tokens.textSecondary
		font.family: control.tokens.fontFamily
		font.pixelSize: Math.max(control.minPx, Math.round(control.tokens.fontButton * control.fontScale))
		font.bold: control.bold
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
	}
}
