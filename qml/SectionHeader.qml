import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

RowLayout {
	id: control

	property var tokens: DesignSystem
	property string title: ""
	property string subtitle: ""
	property color accentColor: tokens.accent

	visible: title.length > 0 || subtitle.length > 0
	spacing: tokens.space3
	Layout.fillWidth: true

	Rectangle {
		Layout.preferredWidth: 4
		Layout.preferredHeight: control.subtitle.length > 0 ? 34 : 24
		radius: width / 2
		color: control.accentColor
	}

	ColumnLayout {
		Layout.fillWidth: true
		spacing: 2

		Controls.Label {
			visible: control.title.length > 0
			text: control.title
			color: control.tokens.textPrimary
			font.family: control.tokens.fontFamily
			font.pixelSize: control.tokens.fontSection
			font.bold: true
			wrapMode: Text.WordWrap
			Layout.fillWidth: true
		}

		Controls.Label {
			visible: control.subtitle.length > 0
			text: control.subtitle
			color: control.tokens.textSecondary
			font.family: control.tokens.fontFamily
			font.pixelSize: control.tokens.fontCaption
			wrapMode: Text.WordWrap
			Layout.fillWidth: true
		}
	}
}
