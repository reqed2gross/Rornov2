import QtQuick
import QtQuick.Controls

Popup {
	id: control

	property var tokens: DesignSystem
	property Item target: null
	property string text: ""
	property bool active: false

	parent: Overlay.overlay
	visible: target !== null && text.length > 0 && active
	x: target ? Math.max(4, Math.min(parent.width - width - 4,
									 target.mapToItem(parent, target.width / 2, target.height).x - width / 2)) : 0
	y: target ? Math.min(parent.height - height - 4,
						 target.mapToItem(parent, 0, target.height).y + tokens.space2) : 0
	padding: tokens.space2
	modal: false
	focus: false
	closePolicy: Popup.NoAutoClose
	enter: Transition {
		NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.tokens.durationFast }
	}
	exit: Transition {
		NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.tokens.durationFast }
	}

	background: Rectangle {
		radius: control.tokens.radiusSmall
		color: control.tokens.cardHover
		border.width: 1
		border.color: control.tokens.border
	}

	contentItem: Label {
		id: tooltipLabel
		text: control.text
		color: control.tokens.textPrimary
		font.family: control.tokens.fontFamily
		font.pixelSize: control.tokens.fontCaption
		wrapMode: Text.WordWrap
		maximumLineCount: 3
		width: Math.min(280, implicitWidth)
	}
}
