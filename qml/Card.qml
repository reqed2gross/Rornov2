import QtQuick
import QtQuick.Layouts

Rectangle {
	id: control

	property var tokens: DesignSystem
	property int cardIndex: 0
	property string sectionTitle: ""
	property string sectionSubtitle: ""
	default property alias content: contentColumn.data

	Layout.fillWidth: true
	implicitHeight: contentColumn.implicitHeight + tokens.space4 * 2
	radius: tokens.radiusCard
	color: tokens.card
	border.width: 1
	border.color: tokens.border
	opacity: 0
	transform: Translate { id: enterOffset; y: 12 }

	ParallelAnimation {
		running: true
		PauseAnimation { duration: Math.min(control.cardIndex, 5) * 25 }
		NumberAnimation {
			target: control
			property: "opacity"
			from: 0
			to: 1
			duration: control.tokens.durationStandard
			easing.type: control.tokens.easingStandard
		}
		NumberAnimation {
			target: enterOffset
			property: "y"
			from: 12
			to: 0
			duration: control.tokens.durationStandard
			easing.type: control.tokens.easingStandard
		}
	}

	ColumnLayout {
		id: contentColumn
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.top: parent.top
		anchors.margins: control.tokens.space4
		spacing: control.tokens.space3

		SectionHeader {
			title: control.sectionTitle
			subtitle: control.sectionSubtitle
			tokens: control.tokens
		}
	}
}
