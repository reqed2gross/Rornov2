pragma Singleton

import QtQuick

QtObject {
	readonly property color background: "#0B0B0D"
	readonly property color surface: "#111114"
	readonly property color card: "#18181D"
	readonly property color cardHover: "#202026"
	readonly property color border: "#29292F"
	readonly property color accent: "#FF7900"
	readonly property color accentHover: "#FF9A32"
	readonly property color textPrimary: "#F5F5F5"
	readonly property color textSecondary: "#85858F"
	readonly property color focusRing: Qt.rgba(1.0, 0.475, 0.0, 0.30)

	readonly property int space1: 4
	readonly property int space2: 8
	readonly property int space3: 12
	readonly property int space4: 16
	readonly property int space5: 24
	readonly property int space6: 32

	readonly property int radiusSmall: 8
	readonly property int radiusControl: 12
	readonly property int radiusCard: 16
	readonly property int radiusDialog: 20
	readonly property int radiusPill: 999

	readonly property string fontFamily: "Inter"
	readonly property int fontCaption: 12
	readonly property int fontBody: 15
	readonly property int fontButton: 15
	readonly property int fontSection: 18
	readonly property int fontTitle: 22

	readonly property int controlHeight: 48
	readonly property int iconButtonSize: 44
	readonly property real disabledOpacity: 0.42
	readonly property int durationFast: 120
	readonly property int durationStandard: 200
	readonly property int durationSlow: 300
	readonly property int easingStandard: Easing.OutCubic
	readonly property int easingEmphasized: Easing.InOutQuad
}
