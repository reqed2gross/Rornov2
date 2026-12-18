import QtQuick

SecondaryButton {
	id: control

	property string iconName: "close"
	property color iconColor: tokens.textPrimary
	property string tooltipText: ""
	property string accessibleLabel: tooltipText

	text: ""
	implicitWidth: tokens.iconButtonSize
	implicitHeight: tokens.iconButtonSize
	leftPadding: 0
	rightPadding: 0
	Accessible.name: accessibleLabel

	contentItem: VectorIcon {
		width: 20
		height: 20
		kind: control.iconName
		iconColor: control.enabled ? control.iconColor : control.tokens.textSecondary
		anchors.centerIn: parent
	}

	Tooltip {
		target: control
		text: control.tooltipText
		active: control.hovered || control.activeFocus
		tokens: control.tokens
	}
}
