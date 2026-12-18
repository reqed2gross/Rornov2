import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
	id: control

	property var tokens: DesignSystem
	property string dialogTitle: ""
	property string dialogBody: ""
	property color bgSurface: tokens.card
	property color textPrimary: tokens.textPrimary
	property color textMuted: tokens.textSecondary
	property color accentPrimary: tokens.accent
	property string fontFamily: tokens.fontFamily
	property int fontSizePt: tokens.fontBody
	readonly property color borderColor: tokens.border

	function pt(scale) {
		return Math.max(9, Math.round(control.fontSizePt * scale))
	}

	anchors.centerIn: Overlay.overlay
	width: Math.min(parent ? parent.width - 32 : 380, 560)
	height: Math.min(parent ? parent.height - 64 : 600, 640)
	modal: true
	padding: tokens.space5
	closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
	Overlay.modal: Rectangle { color: "#B3000000" }

	enter: Transition {
		ParallelAnimation {
			NumberAnimation {
				property: "opacity"
				from: 0
				to: 1
				duration: control.tokens.durationFast
				easing.type: control.tokens.easingStandard
			}
			NumberAnimation {
				property: "scale"
				from: 0.96
				to: 1
				duration: control.tokens.durationStandard
				easing.type: control.tokens.easingStandard
			}
		}
	}
	exit: Transition {
		NumberAnimation {
			property: "opacity"
			from: 1
			to: 0
			duration: control.tokens.durationFast
			easing.type: Easing.InQuad
		}
	}

	background: Rectangle {
		radius: control.tokens.radiusDialog
		color: control.bgSurface
		border.color: control.borderColor
		border.width: 1
	}

	ColumnLayout {
		anchors.fill: parent
		spacing: control.tokens.space3

		SectionHeader {
			Layout.fillWidth: true
			title: control.dialogTitle
			tokens: control.tokens
			accentColor: control.accentPrimary
		}

		Rectangle {
			Layout.fillWidth: true
			Layout.preferredHeight: 1
			color: control.borderColor
		}

		Flickable {
			id: bodyFlick
			Layout.fillWidth: true
			Layout.fillHeight: true
			contentWidth: width
			contentHeight: Math.max(height, bodyText.implicitHeight + control.tokens.space3)
			clip: true
			boundsBehavior: Flickable.StopAtBounds

			TextEdit {
				id: bodyText
				width: bodyFlick.width
				readOnly: true
				selectByMouse: true
				text: control.dialogBody
				color: control.textPrimary
				selectionColor: control.accentPrimary
				font.family: control.fontFamily
				font.pointSize: control.pt(0.98)
				wrapMode: TextEdit.Wrap
			}
		}

		PrimaryButton {
			Layout.fillWidth: true
			text: qsTr("Понятно")
			tokens: control.tokens
			bg: control.accentPrimary
			fg: control.textPrimary
			onClicked: control.close()
		}
	}
}
