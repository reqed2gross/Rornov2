pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

Controls.BusyIndicator {
	id: control

	property var tokens: DesignSystem

	implicitWidth: 32
	implicitHeight: 32
	running: true
	Accessible.role: Accessible.Animation
	Accessible.name: qsTr("Loading")

	contentItem: Item {
		Repeater {
			model: 12
			delegate: Rectangle {
				required property int index
				x: parent.width / 2 - width / 2
				y: parent.height * 0.06
				width: Math.max(2, parent.width * 0.10)
				height: parent.height * 0.24
				radius: width / 2
				color: control.tokens.accent
				opacity: (index + 1) / 12
				rotation: index * 30
				transformOrigin: Item.Bottom
			}
		}
		RotationAnimation on rotation {
			from: 0
			to: 360
			duration: 900
			loops: Animation.Infinite
			running: control.running && control.tokens.durationFast > 0
		}
	}
}
