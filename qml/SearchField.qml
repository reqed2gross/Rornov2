import QtQuick

TextField {
	id: control

	property string searchTooltip: ""
	property bool pointerHovered: false

	leftPadding: tokens.space6

	background: Rectangle {
		radius: control.tokens.radiusControl
		color: control.enabled ? control.tokens.card : control.tokens.surface
		border.width: control.activeFocus ? 2 : 1
		border.color: control.activeFocus ? control.tokens.accent : control.tokens.border

		VectorIcon {
			anchors.left: parent.left
			anchors.leftMargin: control.tokens.space4
			anchors.verticalCenter: parent.verticalCenter
			width: 18
			height: 18
			kind: "search"
			iconColor: control.tokens.textSecondary
		}
	}

	HoverHandler {
		onHoveredChanged: control.pointerHovered = hovered
	}

	Tooltip {
		target: control
		text: control.searchTooltip
		active: control.pointerHovered || control.activeFocus
		tokens: control.tokens
	}
}
