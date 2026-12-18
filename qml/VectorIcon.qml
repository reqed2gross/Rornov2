import QtQuick

Canvas {
	id: control

	property var tokens: DesignSystem
	property string kind: "home"
	property color iconColor: tokens.textPrimary
	property real strokeW: 2.0

	implicitWidth: 22
	implicitHeight: 22
	onKindChanged: requestPaint()
	onIconColorChanged: requestPaint()
	onStrokeWChanged: requestPaint()

	onPaint: {
		const ctx = getContext("2d")
		ctx.clearRect(0, 0, width, height)
		ctx.strokeStyle = iconColor
		ctx.fillStyle = iconColor
		ctx.lineWidth = strokeW
		ctx.lineCap = "round"
		ctx.lineJoin = "round"

		const w = width
		const h = height
		const cx = w * 0.5
		const cy = h * 0.5

		if (kind === "home") {
			ctx.beginPath()
			ctx.moveTo(w * 0.18, h * 0.48)
			ctx.lineTo(cx, h * 0.18)
			ctx.lineTo(w * 0.82, h * 0.48)
			ctx.stroke()
			ctx.beginPath()
			ctx.rect(w * 0.28, h * 0.48, w * 0.44, h * 0.34)
			ctx.stroke()
		} else if (kind === "dashboard") {
			ctx.beginPath()
			ctx.rect(w * 0.18, h * 0.2, w * 0.27, h * 0.27)
			ctx.rect(w * 0.55, h * 0.2, w * 0.27, h * 0.27)
			ctx.rect(w * 0.18, h * 0.55, w * 0.27, h * 0.27)
			ctx.rect(w * 0.55, h * 0.55, w * 0.27, h * 0.27)
			ctx.stroke()
		} else if (kind === "heart") {
			ctx.beginPath()
			ctx.moveTo(cx, h * 0.82)
			ctx.bezierCurveTo(w * 0.12, h * 0.58, w * 0.12, h * 0.24, cx, h * 0.36)
			ctx.bezierCurveTo(w * 0.88, h * 0.24, w * 0.88, h * 0.58, cx, h * 0.82)
			ctx.fill()
		} else if (kind === "search") {
			const r = Math.min(w, h) * 0.26
			const ox = cx - w * 0.05
			const oy = cy - h * 0.05
			ctx.beginPath()
			ctx.arc(ox, oy, r, 0, Math.PI * 2)
			ctx.stroke()
			ctx.beginPath()
			ctx.moveTo(ox + r * 0.72, oy + r * 0.72)
			ctx.lineTo(w * 0.82, h * 0.82)
			ctx.stroke()
		} else if (kind === "gear") {
			const outerR = Math.min(w, h) * 0.34
			const innerR = Math.min(w, h) * 0.14
			ctx.beginPath()
			ctx.arc(cx, cy, innerR, 0, Math.PI * 2)
			ctx.stroke()
			ctx.beginPath()
			for (let i = 0; i < 6; ++i) {
				const ang = (i * Math.PI) / 3
				ctx.moveTo(cx + Math.cos(ang) * (innerR + 2), cy + Math.sin(ang) * (innerR + 2))
				ctx.lineTo(cx + Math.cos(ang) * outerR, cy + Math.sin(ang) * outerR)
			}
			ctx.stroke()
		} else if (kind === "prev" || kind === "next") {
			ctx.beginPath()
			if (kind === "prev") {
				ctx.moveTo(w * 0.64, h * 0.24)
				ctx.lineTo(w * 0.34, cy)
				ctx.lineTo(w * 0.64, h * 0.76)
			} else {
				ctx.moveTo(w * 0.36, h * 0.24)
				ctx.lineTo(w * 0.66, cy)
				ctx.lineTo(w * 0.36, h * 0.76)
			}
			ctx.stroke()
		} else if (kind === "refresh" || kind === "reset") {
			const r = Math.min(w, h) * 0.31
			ctx.beginPath()
			ctx.arc(cx, cy, r, -Math.PI * 0.75, Math.PI * 0.85)
			ctx.stroke()
			ctx.beginPath()
			ctx.moveTo(cx - r * 0.85, cy - r * 0.2)
			ctx.lineTo(cx - r * 0.25, cy - r * 0.2)
			ctx.lineTo(cx - r * 0.55, cy - r * 0.85)
			ctx.closePath()
			ctx.fill()
		} else if (kind === "close") {
			ctx.beginPath()
			ctx.moveTo(w * 0.28, h * 0.28)
			ctx.lineTo(w * 0.72, h * 0.72)
			ctx.moveTo(w * 0.72, h * 0.28)
			ctx.lineTo(w * 0.28, h * 0.72)
			ctx.stroke()
		} else if (kind === "download") {
			ctx.beginPath()
			ctx.moveTo(cx, h * 0.2)
			ctx.lineTo(cx, h * 0.62)
			ctx.moveTo(w * 0.3, h * 0.46)
			ctx.lineTo(cx, h * 0.66)
			ctx.lineTo(w * 0.7, h * 0.46)
			ctx.moveTo(w * 0.24, h * 0.82)
			ctx.lineTo(w * 0.76, h * 0.82)
			ctx.stroke()
		} else if (kind === "play") {
			ctx.beginPath()
			ctx.moveTo(w * 0.32, h * 0.24)
			ctx.lineTo(w * 0.76, cy)
			ctx.lineTo(w * 0.32, h * 0.76)
			ctx.closePath()
			ctx.fill()
		} else if (kind === "pause") {
			ctx.fillRect(w * 0.28, h * 0.24, w * 0.14, h * 0.52)
			ctx.fillRect(w * 0.58, h * 0.24, w * 0.14, h * 0.52)
		} else if (kind === "lock" || kind === "unlock") {
			ctx.beginPath()
			ctx.rect(w * 0.24, h * 0.44, w * 0.52, h * 0.38)
			ctx.stroke()
			ctx.beginPath()
			if (kind === "lock") {
				ctx.arc(cx, h * 0.36, w * 0.16, Math.PI, 0, false)
				ctx.lineTo(cx + w * 0.16, h * 0.44)
			} else {
				ctx.arc(cx + w * 0.06, h * 0.34, w * 0.15, Math.PI * 1.15, Math.PI * 0.15, false)
			}
			ctx.stroke()
		} else if (kind === "help") {
			const r = Math.min(w, h) * 0.36
			ctx.beginPath()
			ctx.arc(cx, cy, r, 0, Math.PI * 2)
			ctx.stroke()
			ctx.beginPath()
			ctx.moveTo(cx - r * 0.45, cy - r * 0.3)
			ctx.bezierCurveTo(cx - r * 0.45, cy - r * 0.9,
				cx + r * 0.55, cy - r * 0.9, cx + r * 0.42, cy - r * 0.2)
			ctx.bezierCurveTo(cx + r * 0.36, cy + r * 0.12, cx, cy + r * 0.05, cx, cy + r * 0.36)
			ctx.stroke()
			ctx.beginPath()
			ctx.arc(cx, cy + r * 0.67, Math.max(0.8, strokeW * 0.55), 0, Math.PI * 2)
			ctx.fill()
		} else if (kind === "minimize") {
			ctx.beginPath()
			ctx.moveTo(w * 0.24, h * 0.68)
			ctx.lineTo(w * 0.76, h * 0.68)
			ctx.stroke()
		} else if (kind === "maximize") {
			ctx.beginPath()
			ctx.rect(w * 0.25, h * 0.25, w * 0.5, h * 0.5)
			ctx.stroke()
		} else if (kind === "restore") {
			ctx.beginPath()
			ctx.moveTo(w * 0.38, h * 0.32)
			ctx.lineTo(w * 0.74, h * 0.32)
			ctx.lineTo(w * 0.74, h * 0.68)
			ctx.stroke()
			ctx.beginPath()
			ctx.rect(w * 0.26, h * 0.4, w * 0.4, h * 0.36)
			ctx.stroke()
		} else if (kind === "fullscreen") {
			ctx.beginPath()
			ctx.moveTo(w * 0.38, h * 0.2)
			ctx.lineTo(w * 0.2, h * 0.2)
			ctx.lineTo(w * 0.2, h * 0.38)
			ctx.moveTo(w * 0.62, h * 0.2)
			ctx.lineTo(w * 0.8, h * 0.2)
			ctx.lineTo(w * 0.8, h * 0.38)
			ctx.moveTo(w * 0.2, h * 0.62)
			ctx.lineTo(w * 0.2, h * 0.8)
			ctx.lineTo(w * 0.38, h * 0.8)
			ctx.moveTo(w * 0.8, h * 0.62)
			ctx.lineTo(w * 0.8, h * 0.8)
			ctx.lineTo(w * 0.62, h * 0.8)
			ctx.stroke()
		} else if (kind === "volume_on" || kind === "volume_off") {
			ctx.beginPath()
			ctx.moveTo(w * 0.18, h * 0.4)
			ctx.lineTo(w * 0.34, h * 0.4)
			ctx.lineTo(w * 0.54, h * 0.24)
			ctx.lineTo(w * 0.54, h * 0.76)
			ctx.lineTo(w * 0.34, h * 0.6)
			ctx.lineTo(w * 0.18, h * 0.6)
			ctx.closePath()
			ctx.fill()
			ctx.beginPath()
			if (kind === "volume_on") {
				ctx.arc(w * 0.56, cy, w * 0.16, -Math.PI * 0.28, Math.PI * 0.28, false)
				ctx.stroke()
				ctx.beginPath()
				ctx.arc(w * 0.56, cy, w * 0.26, -Math.PI * 0.28, Math.PI * 0.28, false)
			} else {
				ctx.moveTo(w * 0.66, h * 0.36)
				ctx.lineTo(w * 0.86, h * 0.64)
				ctx.moveTo(w * 0.86, h * 0.36)
				ctx.lineTo(w * 0.66, h * 0.64)
			}
			ctx.stroke()
		}
	}
}
