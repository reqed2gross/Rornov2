pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Rule34App 1.0 as Rorno

Item {
	id: root

	property var tokens: DesignSystem
	property var recentMedia: []
	property var recentActions: []
	property var lastPlayback: ({})
	property var hiddenWidgets: []
	property int favoriteCount: 0
	property int cacheFileCount: 0
	property string cacheSizeText: "0 Б"
	property string cacheStatusText: "Проверяется"
	property bool cacheBusy: false
	property string programStatusText: "Готово"
	property color programStatusColor: tokens.textSecondary

	readonly property int gridColumns: width < 960 ? 2 : 3
	readonly property bool canContinue: lastPlayback
		&& (Boolean(lastPlayback.isVideo) || Boolean(lastPlayback.isAudio))
		&& String(lastPlayback.fileUrl || "").length > 0
		&& Number(lastPlayback.positionMs) > 0
		&& Number(lastPlayback.durationMs) > Number(lastPlayback.positionMs)
	readonly property bool hasVisibleWidgets: widgetVisible("search")
		|| widgetVisible("recent")
		|| widgetVisible("continue")
		|| widgetVisible("library")
		|| widgetVisible("cache")
		|| widgetVisible("activity")
		|| widgetVisible("status")

	readonly property var widgetOptions: [
		{ id: "search", title: "Быстрый поиск" },
		{ id: "recent", title: "Недавно открыто" },
		{ id: "continue", title: "Продолжить воспроизведение" },
		{ id: "library", title: "Библиотека" },
		{ id: "cache", title: "Кэш" },
		{ id: "activity", title: "Последние действия" },
		{ id: "status", title: "Состояние программы" }
	]

	signal navigationRequested(int tab)
	signal searchRequested(string query)
	signal mediaRequested(var media, int positionMs)
	signal actionRequested(var action)
	signal cacheRefreshRequested()
	signal widgetVisibilityRequested(string widget, bool visible)

	function widgetVisible(widget) {
		return !hiddenWidgets || hiddenWidgets.indexOf(widget) < 0
	}

	function mediaTitle(media) {
		if (!media) return "Медиафайл"
		const tags = String(media.tags || "").trim()
		if (tags.length > 0) return tags
		const id = String(media.id || "").trim()
		return id.length > 0 ? "Медиафайл " + id : "Медиафайл"
	}

	function mediaSubtitle(media) {
		if (!media) return ""
		if (Boolean(media.isVideo)) return "Видео"
		if (Boolean(media.isGif)) return "GIF"
		if (Boolean(media.isAudio)) return "Аудио"
		return "Изображение"
	}

	function formatTime(milliseconds) {
		const seconds = Math.floor(Math.max(0, Number(milliseconds) || 0) / 1000)
		const minutes = Math.floor(seconds / 60)
		const remainder = seconds % 60
		return (minutes < 10 ? "0" : "") + minutes + ":"
				+ (remainder < 10 ? "0" : "") + remainder
	}

	function formatActionTime(timestamp) {
		const value = Number(timestamp)
		if (!isFinite(value) || value <= 0) return ""
		return Qt.formatTime(new Date(value), "hh:mm")
	}

	ColumnLayout {
		anchors.fill: parent
		spacing: root.tokens.space3

		RowLayout {
			Layout.fillWidth: true
			spacing: root.tokens.space3

			Rorno.SectionHeader {
				Layout.fillWidth: true
				tokens: root.tokens
				title: "Обзор"
				subtitle: "Быстрый доступ к вашей библиотеке и последним действиям"
			}

			Rorno.IconButton {
				id: widgetSettingsButton
				tokens: root.tokens
				iconName: "gear"
				tooltipText: "Настроить виджеты"
				accessibleLabel: tooltipText
				bg: root.tokens.surface
				onClicked: widgetPopup.open()
			}
		}

		ScrollView {
			id: dashboardScroll
			Layout.fillWidth: true
			Layout.fillHeight: true
			clip: true
			contentWidth: availableWidth
			ScrollBar.vertical.policy: ScrollBar.AsNeeded

			GridLayout {
				id: dashboardGrid
				width: dashboardScroll.availableWidth
				columns: root.gridColumns
				columnSpacing: root.tokens.space3
				rowSpacing: root.tokens.space3

				Rorno.Card {
					visible: root.widgetVisible("search")
					Layout.columnSpan: dashboardGrid.columns
					Layout.fillWidth: true
					Layout.preferredHeight: 128
					tokens: root.tokens
					sectionTitle: "Быстрый поиск"
					sectionSubtitle: "Найти публикации в ленте"
					cardIndex: 0

					RowLayout {
						Layout.fillWidth: true
						spacing: root.tokens.space2

						Rorno.SearchField {
							id: dashboardSearchField
							tokens: root.tokens
							Layout.fillWidth: true
							placeholderText: "Теги через пробел"
							searchTooltip: "Введите теги и нажмите Enter"
							inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
							EnterKey.type: Qt.EnterKeySearch
							onAccepted: root.searchRequested(text.trim())
						}

						Rorno.PrimaryButton {
							tokens: root.tokens
							text: "Найти"
							implicitWidth: 96
							onClicked: root.searchRequested(dashboardSearchField.text.trim())
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("recent")
					Layout.columnSpan: dashboardGrid.columns > 2 ? 2 : 1
					Layout.fillWidth: true
					Layout.preferredHeight: 250
					tokens: root.tokens
					sectionTitle: "Недавно открыто"
					sectionSubtitle: "Последние просмотренные медиафайлы"
					cardIndex: 1

					ColumnLayout {
						Layout.fillWidth: true
						spacing: root.tokens.space1

						Repeater {
							model: root.recentMedia.slice(0, 3)
							delegate: Rorno.SecondaryButton {
								id: recentMediaButton
								required property var modelData
								property string previewUrl: String(modelData.previewUrl || modelData.fileUrl || "")
								Layout.fillWidth: true
								implicitHeight: 48
								text: ""
								leftPadding: root.tokens.space2
								rightPadding: root.tokens.space2
								bg: root.tokens.surface
								Accessible.name: root.mediaTitle(modelData) + ", открыть"
								onClicked: root.mediaRequested(modelData, 0)

								contentItem: RowLayout {
									spacing: root.tokens.space2

									Rectangle {
										Layout.preferredWidth: 42
										Layout.preferredHeight: 42
										radius: root.tokens.radiusSmall
										color: root.tokens.cardHover
										clip: true

										Image {
											id: recentThumbnail
											anchors.fill: parent
											source: recentMediaButton.previewUrl
											fillMode: Image.PreserveAspectCrop
											asynchronous: true
											cache: true
											visible: status === Image.Ready
										}

										Rorno.VectorIcon {
											anchors.centerIn: parent
											width: 20
											height: 20
											kind: recentMediaButton.modelData.isVideo ? "play" : "home"
											iconColor: root.tokens.textSecondary
											visible: !recentThumbnail.visible
										}
									}

									ColumnLayout {
										Layout.fillWidth: true
										spacing: 2

										Label {
											Layout.fillWidth: true
											text: root.mediaTitle(recentMediaButton.modelData)
											color: root.tokens.textPrimary
											font.family: root.tokens.fontFamily
											font.pixelSize: root.tokens.fontBody
											elide: Text.ElideRight
										}

										Label {
											Layout.fillWidth: true
											text: root.mediaSubtitle(recentMediaButton.modelData)
											color: root.tokens.textSecondary
											font.family: root.tokens.fontFamily
											font.pixelSize: root.tokens.fontCaption
											elide: Text.ElideRight
										}
									}

									Rorno.VectorIcon {
										Layout.preferredWidth: 16
										Layout.preferredHeight: 16
										kind: "next"
										iconColor: root.tokens.textSecondary
									}
								}
							}
						}

						RowLayout {
							visible: root.recentMedia.length === 0
							Layout.fillWidth: true
							Layout.fillHeight: true
							spacing: root.tokens.space3

							Label {
								Layout.fillWidth: true
								text: "Просмотренные файлы появятся здесь после первого открытия."
								color: root.tokens.textSecondary
								font.family: root.tokens.fontFamily
								font.pixelSize: root.tokens.fontBody
								wrapMode: Text.WordWrap
							}

							Rorno.SecondaryButton {
								tokens: root.tokens
								text: "Открыть ленту"
								onClicked: root.navigationRequested(0)
							}
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("continue")
					Layout.fillWidth: true
					Layout.preferredHeight: 254
					tokens: root.tokens
					sectionTitle: "Продолжить воспроизведение"
					sectionSubtitle: root.canContinue ? "Сохранённая позиция медиафайла" : "Продолжение появится после просмотра медиафайла"
					cardIndex: 2

					ColumnLayout {
						Layout.fillWidth: true
						Layout.fillHeight: true
						spacing: root.tokens.space2

						Label {
							visible: root.canContinue
							Layout.fillWidth: true
							text: root.mediaTitle(root.lastPlayback)
							color: root.tokens.textPrimary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontBody
							font.bold: true
							elide: Text.ElideRight
						}

						Label {
							visible: root.canContinue
							Layout.fillWidth: true
							text: root.formatTime(root.lastPlayback.positionMs) + " / "
								  + root.formatTime(root.lastPlayback.durationMs)
							color: root.tokens.textSecondary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontCaption
						}

						Rectangle {
							visible: root.canContinue
							Layout.fillWidth: true
							Layout.preferredHeight: 4
							radius: 2
							color: root.tokens.border

							Rectangle {
								width: parent.width * Math.max(0, Math.min(1,
									Number(root.lastPlayback.positionMs) / Math.max(1, Number(root.lastPlayback.durationMs))))
								height: parent.height
								radius: parent.radius
								color: root.tokens.accent
							}
						}

						Item { Layout.fillHeight: true; visible: root.canContinue }

						Label {
							visible: !root.canContinue
							Layout.fillWidth: true
							Layout.fillHeight: true
							text: "Нет сохранённого воспроизведения. Позиция сохраняется во время просмотра."
							color: root.tokens.textSecondary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontBody
							wrapMode: Text.WordWrap
							verticalAlignment: Text.AlignVCenter
						}

						Rorno.PrimaryButton {
							visible: root.canContinue
							Layout.fillWidth: true
							tokens: root.tokens
							text: "Продолжить"
							onClicked: root.mediaRequested(root.lastPlayback, Number(root.lastPlayback.positionMs))
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("library")
					Layout.fillWidth: true
					Layout.preferredHeight: 206
					tokens: root.tokens
					sectionTitle: "Библиотека"
					sectionSubtitle: "Сохранённые элементы"
					cardIndex: 3

					ColumnLayout {
						Layout.fillWidth: true
						Layout.fillHeight: true
						spacing: root.tokens.space2

						Label {
							text: String(root.favoriteCount)
							color: root.tokens.accent
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontTitle
							font.bold: true
						}

						Label {
							Layout.fillWidth: true
							text: root.favoriteCount === 1 ? "элемент в избранном" : "элементов в избранном"
							color: root.tokens.textSecondary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontCaption
						}

						Item { Layout.fillHeight: true }

						Rorno.SecondaryButton {
							Layout.fillWidth: true
							tokens: root.tokens
							text: "Открыть избранное"
							onClicked: root.navigationRequested(1)
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("cache")
					Layout.fillWidth: true
					Layout.preferredHeight: 206
					tokens: root.tokens
					sectionTitle: "Кэш"
					sectionSubtitle: root.cacheStatusText
					cardIndex: 4

					ColumnLayout {
						Layout.fillWidth: true
						Layout.fillHeight: true
						spacing: root.tokens.space2

						RowLayout {
							Layout.fillWidth: true
							Label {
								Layout.fillWidth: true
								text: "Размер"
								color: root.tokens.textSecondary
								font.family: root.tokens.fontFamily
								font.pixelSize: root.tokens.fontBody
							}
							Label {
								text: root.cacheSizeText
								color: root.tokens.textPrimary
								font.family: root.tokens.fontFamily
								font.pixelSize: root.tokens.fontBody
								font.bold: true
							}
						}

						RowLayout {
							Layout.fillWidth: true
							Label {
								Layout.fillWidth: true
								text: "Файлов"
								color: root.tokens.textSecondary
								font.family: root.tokens.fontFamily
								font.pixelSize: root.tokens.fontBody
							}
							Label {
								text: String(root.cacheFileCount)
								color: root.tokens.textPrimary
								font.family: root.tokens.fontFamily
								font.pixelSize: root.tokens.fontBody
								font.bold: true
							}
						}

						Item { Layout.fillHeight: true }

						Rorno.SecondaryButton {
							Layout.fillWidth: true
							tokens: root.tokens
							text: root.cacheBusy ? "Обновление…" : "Обновить сведения"
							enabled: !root.cacheBusy
							onClicked: root.cacheRefreshRequested()
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("activity")
					Layout.fillWidth: true
					Layout.preferredHeight: 206
					tokens: root.tokens
					sectionTitle: "Последние действия"
					sectionSubtitle: "Поиски и изменения избранного"
					cardIndex: 5

					ColumnLayout {
						Layout.fillWidth: true
						spacing: root.tokens.space1

						Repeater {
							model: root.recentActions.slice(0, 3)
							delegate: Rorno.SecondaryButton {
								id: recentActionButton
								required property var modelData
								Layout.fillWidth: true
								implicitHeight: 36
								text: ""
								leftPadding: root.tokens.space2
								rightPadding: root.tokens.space2
								bg: root.tokens.surface
								Accessible.name: modelData.title
								onClicked: root.actionRequested(modelData)

								contentItem: RowLayout {
									spacing: root.tokens.space2
									Rorno.VectorIcon {
										Layout.preferredWidth: 16
										Layout.preferredHeight: 16
										kind: recentActionButton.modelData.kind === "search" ? "search" : "heart"
										iconColor: root.tokens.accent
									}
									Label {
										Layout.fillWidth: true
										text: recentActionButton.modelData.title
										color: root.tokens.textPrimary
										font.family: root.tokens.fontFamily
										font.pixelSize: root.tokens.fontCaption
										elide: Text.ElideRight
									}
									Label {
										visible: root.formatActionTime(recentActionButton.modelData.timestamp).length > 0
										text: root.formatActionTime(recentActionButton.modelData.timestamp)
										color: root.tokens.textSecondary
										font.family: root.tokens.fontFamily
										font.pixelSize: root.tokens.fontCaption
									}
								}
							}
						}

						Label {
							visible: root.recentActions.length === 0
							Layout.fillWidth: true
							Layout.fillHeight: true
							text: "Недавние действия появятся после поиска или изменения избранного."
							color: root.tokens.textSecondary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontBody
							wrapMode: Text.WordWrap
							verticalAlignment: Text.AlignVCenter
						}
					}
				}

				Rorno.Card {
					visible: root.widgetVisible("status")
					Layout.fillWidth: true
					Layout.preferredHeight: 206
					tokens: root.tokens
					sectionTitle: "Состояние программы"
					sectionSubtitle: "Текущий статус"
					cardIndex: 6

					RowLayout {
						Layout.fillWidth: true
						Layout.fillHeight: true
						spacing: root.tokens.space2

						Rectangle {
							Layout.preferredWidth: 10
							Layout.preferredHeight: 10
							radius: width / 2
							color: root.programStatusColor
						}

						Label {
							Layout.fillWidth: true
							text: root.programStatusText
							color: root.tokens.textPrimary
							font.family: root.tokens.fontFamily
							font.pixelSize: root.tokens.fontBody
							wrapMode: Text.WordWrap
						}
					}
				}

				Label {
					visible: !root.hasVisibleWidgets
					Layout.columnSpan: dashboardGrid.columns
					Layout.fillWidth: true
					text: "Все виджеты скрыты. Используйте кнопку настройки, чтобы вернуть нужные."
					color: root.tokens.textSecondary
					font.family: root.tokens.fontFamily
					font.pixelSize: root.tokens.fontBody
					horizontalAlignment: Text.AlignHCenter
					wrapMode: Text.WordWrap
					padding: root.tokens.space5
				}
			}
		}
	}

	Popup {
		id: widgetPopup
		parent: root
		x: Math.max(0, root.width - width)
		y: 48
		width: 280
		padding: root.tokens.space3
		modal: false
		focus: true
		closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

		background: Rectangle {
			radius: root.tokens.radiusCard
			color: root.tokens.card
			border.width: 1
			border.color: root.tokens.border
		}

		contentItem: ColumnLayout {
			spacing: root.tokens.space1

			Label {
				Layout.fillWidth: true
				text: "Виджеты главной"
				color: root.tokens.textPrimary
				font.family: root.tokens.fontFamily
				font.pixelSize: root.tokens.fontSection
				font.bold: true
				wrapMode: Text.WordWrap
			}

			Repeater {
				model: root.widgetOptions
				delegate: Rorno.ToggleSwitch {
					required property var modelData
					Layout.fillWidth: true
					tokens: root.tokens
					text: modelData.title
					checked: root.widgetVisible(modelData.id)
					onToggled: root.widgetVisibilityRequested(modelData.id, checked)
				}
			}
		}
	}
}
