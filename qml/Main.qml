pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQuick.Effects
import QtMultimedia
import Rule34App 1.0 as Rorno

ApplicationWindow {
    id: rootWindow
    visible: true
    width: 1440
    height: 900
    minimumWidth: 960
    minimumHeight: 640
    title: "Rorno"
    color: bgCol
    palette.window: bgCol
    palette.windowText: textCol
    palette.base: surfacePalette
    palette.alternateBase: secondaryBgCol
    palette.text: textCol
    palette.button: surfacePalette
    palette.buttonText: textCol
    palette.highlight: accentCol
    palette.highlightedText: textCol
    palette.mid: strokeCol
    palette.placeholderText: mutedCol

    // ---- Motion tokens ----
    readonly property bool performanceMode: Boolean(readProp("settingsManager", "reduceMotion", false))
    readonly property int animFast: performanceMode ? 0 : DesignSystem.durationFast
    readonly property int animNormal: performanceMode ? 0 : DesignSystem.durationStandard
    readonly property int animSlow: performanceMode ? 0 : DesignSystem.durationSlow
    readonly property int easingOut: Easing.OutCubic
    readonly property int easingInOut: Easing.InOutQuad

    // qmllint disable unqualified
    function resolveCtx(name) {
        switch (name) {
        case "platformHelper":
            return (typeof platformHelper !== "undefined") ? platformHelper : null
        case "themeManager":
            return (typeof themeManager !== "undefined") ? themeManager : null
        case "settingsManager":
            return (typeof settingsManager !== "undefined") ? settingsManager : null
        case "appController":
            return (typeof appController !== "undefined") ? appController : null
        case "favoritesManager":
            return (typeof favoritesManager !== "undefined") ? favoritesManager : null
        case "mediaCache":
            return (typeof mediaCache !== "undefined") ? mediaCache : null
        case "searchController":
            return (typeof searchController !== "undefined") ? searchController : null
        case "rule34Client":
            return (typeof rule34Client !== "undefined") ? rule34Client : null
        case "animationController":
            return (typeof animationController !== "undefined") ? animationController : null
        case "hotkeysManager":
            return (typeof hotkeysManager !== "undefined") ? hotkeysManager : null
        case "textWindow":
            return (typeof textWindow !== "undefined") ? textWindow : null
        default:
            return null
        }
    }
    // qmllint enable unqualified

    function readProp(ctxName, propName, fallback) {
        try {
            const obj = resolveCtx(ctxName)
            if (!obj) return fallback
            const val = obj[propName]
            return (val !== undefined && val !== null) ? val : fallback
        } catch (e) {
            return fallback
        }
    }

    function hudButtonVisible(button) {
        return hudButtons && hudButtons.indexOf(button) >= 0
    }

    function callMethod(ctxName, methodName, args) {
        try {
            const obj = resolveCtx(ctxName)
            if (!obj || typeof obj[methodName] !== "function") return undefined
            return obj[methodName].apply(obj, args || [])
        } catch (e) {
            return undefined
        }
    }

    readonly property color bgCol: readProp("themeManager", "bgColor", DesignSystem.background)
    readonly property color secondaryBgCol: readProp("themeManager", "secondaryBgColor", DesignSystem.surface)
    readonly property real panelOpacity: Math.max(0.4, Math.min(1.0, Number(readProp("settingsManager", "panelOpacity", 0.86))))
    readonly property color surfacePalette: readProp("themeManager", "surfaceColor", DesignSystem.card)
    readonly property color surfaceCol: Qt.rgba(surfacePalette.r, surfacePalette.g, surfacePalette.b, panelOpacity)
    readonly property color textCol: readProp("themeManager", "textColor", DesignSystem.textPrimary)
    readonly property color mutedCol: readProp("themeManager", "mutedText", DesignSystem.textSecondary)
    readonly property color accentCol: readProp("themeManager", "accentColor", DesignSystem.accent)
    readonly property color accentHoverCol: readProp("themeManager", "accentHoverColor", DesignSystem.accentHover)
    readonly property string currentTheme: String(readProp("themeManager", "themeName", "Rorno"))
    readonly property bool darkAppearance: Boolean(readProp("themeManager", "darkAppearance", true))
    readonly property string fontFam: String(readProp("themeManager", "fontFamily", DesignSystem.fontFamily))
    readonly property int basePt: {
        const ptVal = Number(readProp("settingsManager", "fontSizePt",
                                      readProp("themeManager", "fontSizePt", 13)))
        return isFinite(ptVal) && ptVal > 0 ? Math.max(10, Math.min(24, Math.round(ptVal))) : 13
    }

    readonly property string currentDownloadDir: {
        const fallbackDl = String(readProp("platformHelper", "downloadsDir",
                                           readProp("appController", "downloadsPath", "")))
        return String(readProp("settingsManager", "downloadDir", fallbackDl))
    }

    readonly property string currentFavoritesMediaDir: {
        const fallbackFav = String(readProp("platformHelper", "favoritesMediaDir", ""))
        return String(readProp("settingsManager", "favoritesMediaDir", fallbackFav))
    }

    readonly property bool blurPreviewsEnabled: Boolean(readProp("settingsManager", "blurFeedPreviews", false))
    property real previewBlurStrength: {
        const raw = Number(readProp("settingsManager", "blurStrength", 1.0))
        if (!isFinite(raw)) return 1.0
        const norm = raw > 1.0 ? (raw / 100.0) : raw
        return Math.max(0.10, Math.min(1.00, norm))
    }
    readonly property bool autoLockEnabled: Boolean(readProp("settingsManager", "autoLockOnMinimize", false))
    readonly property var hudButtons: readProp("settingsManager", "hudButtons",
                                               ["favorite", "download", "rotate", "speed", "tags", "fullscreen"])
    readonly property bool clearHistoryOnMinimizeEnabled: Boolean(readProp("settingsManager", "clearHistoryOnMinimize", false))
    readonly property int seekStepSec: {
        const v = Number(readProp("settingsManager", "seekStepSeconds", 5))
        return (v === 5 || v === 10 || v === 15) ? v : 5
    }

    readonly property int touchMin: DesignSystem.controlHeight
    readonly property bool isLandscape: width > height
    readonly property color strokeCol: readProp("themeManager", "borderColor", DesignSystem.border)
    readonly property color pillBgCol: Qt.rgba(textCol.r, textCol.g, textCol.b, 0.06)
    property alias designTokens: activeDesignTokens

    QtObject {
        id: activeDesignTokens
        readonly property color background: rootWindow.bgCol
        readonly property color surface: rootWindow.secondaryBgCol
        readonly property color card: rootWindow.surfaceCol
        readonly property color cardHover: rootWindow.darkAppearance ? DesignSystem.cardHover : Qt.darker(rootWindow.surfaceCol, 1.04)
        readonly property color border: rootWindow.strokeCol
        readonly property color accent: rootWindow.accentCol
        readonly property color accentHover: rootWindow.accentHoverCol
        readonly property color textPrimary: rootWindow.textCol
        readonly property color textSecondary: rootWindow.mutedCol
        readonly property color focusRing: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.30)
        readonly property int space1: DesignSystem.space1
        readonly property int space2: DesignSystem.space2
        readonly property int space3: DesignSystem.space3
        readonly property int space4: DesignSystem.space4
        readonly property int space5: DesignSystem.space5
        readonly property int space6: DesignSystem.space6
        readonly property int radiusSmall: DesignSystem.radiusSmall
        readonly property int radiusControl: DesignSystem.radiusControl
        readonly property int radiusCard: DesignSystem.radiusCard
        readonly property int radiusDialog: DesignSystem.radiusDialog
        readonly property int radiusPill: DesignSystem.radiusPill
        readonly property string fontFamily: rootWindow.fontFam
        readonly property int fontCaption: rootWindow.uiPx(0.84, DesignSystem.fontCaption)
        readonly property int fontBody: rootWindow.uiPx(1.0, DesignSystem.fontBody)
        readonly property int fontButton: rootWindow.uiPx(1.0, DesignSystem.fontButton)
        readonly property int fontSection: rootWindow.uiPx(1.18, DesignSystem.fontSection)
        readonly property int fontTitle: rootWindow.uiPx(1.3, DesignSystem.fontTitle)
        readonly property int controlHeight: DesignSystem.controlHeight
        readonly property int iconButtonSize: DesignSystem.iconButtonSize
        readonly property real disabledOpacity: DesignSystem.disabledOpacity
        readonly property int durationFast: rootWindow.performanceMode ? 0 : DesignSystem.durationFast
        readonly property int durationStandard: rootWindow.performanceMode ? 0 : DesignSystem.durationStandard
        readonly property int durationSlow: rootWindow.performanceMode ? 0 : DesignSystem.durationSlow
        readonly property int easingStandard: DesignSystem.easingStandard
        readonly property int easingEmphasized: DesignSystem.easingEmphasized
    }

    property int currentTab: 4
    property bool sidebarCompact: false
    property string commandQuery: ""
    property string pendingMediaSaveUrl: ""
    property int pendingPlaybackPositionMs: 0
    readonly property var commandItems: [
        { id: "dashboard", title: "Главная панель", description: "Обзор и последние действия", keywords: "главная дашборд" },
        { id: "feed", title: "Открыть ленту", description: "Поиск и публикации", keywords: "лента посты" },
        { id: "favorites", title: "Библиотека и избранное", description: "Открыть сохранённые публикации и медиа", keywords: "избранное библиотека сохранённые" },
        { id: "search", title: "Поиск", description: "Открыть расширенный поиск", keywords: "теги найти" },
        { id: "settings", title: "Настройки", description: "Открыть настройки приложения", keywords: "параметры" },
        { id: "settingsPrivacy", title: "Настройки: блокировка и приватность", description: "PIN-код и параметры конфиденциальности", keywords: "настройки безопасность pin пароль приватность история" },
        { id: "settingsAppearance", title: "Настройки: внешний вид", description: "Тема, цвета, шрифт и сетка", keywords: "настройки тема цвета оформление шрифт размер текста сетка" },
        { id: "settingsFeed", title: "Настройки: лента и поиск", description: "Лимит выдачи и поведение поиска", keywords: "настройки поиск лента выдача лимит постов история" },
        { id: "settingsPlayer", title: "Настройки: проигрыватель", description: "Автозапуск, громкость, цикл и перемотка", keywords: "настройки видео аудио плеер проигрыватель звук громкость скорость пауза" },
        { id: "settingsHotkeys", title: "Настройки: горячие клавиши", description: "Просмотр и переназначение сочетаний", keywords: "настройки клавиатура shortcuts hotkeys пауза воспроизведение поиск" },
        { id: "settingsStorage", title: "Настройки: хранилище и кэш", description: "Папки медиа, резервная копия и кэш", keywords: "настройки папка загрузки избранное резервная копия экспорт импорт кэш кеш cache storage" },
        { id: "settingsAbout", title: "Настройки: о приложении", description: "Версия, лицензия и ссылки", keywords: "настройки версия информация about" },
        { id: "refresh", title: "Обновить ленту", description: "Повторить текущий запрос", keywords: "обновить перезагрузить" },
        { id: "quickSettings", title: "Быстрые настройки", description: "Открыть тему и параметры интерфейса", keywords: "настройки тема" },
        { id: "openDownloads", title: "Открыть папку загрузок", description: "Показать папку сохранённых медиа в проводнике", keywords: "загрузки файлы папка проводник" },
        { id: "fullscreen", title: "Полноэкранный режим", description: "Переключить оконный режим", keywords: "экран fullscreen" },
        { id: "lock", title: "Заблокировать приложение", description: "Запросить PIN-код", keywords: "блокировка безопасность" },
        { id: "help", title: "Справка", description: "Показать сочетания клавиш", keywords: "помощь горячие клавиши" },
        { id: "playback", title: "Пауза / воспроизведение", description: "Управлять открытым медиа", keywords: "play pause видео аудио", requiresViewer: true },
        { id: "closeViewer", title: "Закрыть просмотр", description: "Вернуться к текущей странице", keywords: "закрыть медиа назад", requiresViewer: true }
    ]
    property bool sidebarExpandedByUser: false
    readonly property bool effectiveSidebarCompact: sidebarCompact || (width < 1180 && !sidebarExpandedByUser)
    readonly property int sidebarWidth: effectiveSidebarCompact ? 72 : 224
    readonly property var navigationItems: [
        { iconKind: "dashboard", label: "Главная", idx: 4 },
        { iconKind: "home", label: "Лента", idx: 0 },
        { iconKind: "heart", label: "Избранное", idx: 1 },
        { iconKind: "search", label: "Поиск", idx: 2 },
        { iconKind: "gear", label: "Настройки", idx: 3 }
    ]
    readonly property var dashboardRecentMedia: readProp("settingsManager", "dashboardRecentMedia", [])
    readonly property var dashboardRecentActions: readProp("settingsManager", "dashboardRecentActions", [])
    readonly property var dashboardLastPlayback: readProp("settingsManager", "dashboardLastPlayback", ({}))
    readonly property var dashboardHiddenWidgets: readProp("settingsManager", "dashboardHiddenWidgets", [])
    readonly property string dashboardProgramStatus: {
        if (errorMessage.length > 0) return "Ошибка: " + errorMessage
        if (Boolean(readProp("rule34Client", "busy", false))) return "Загрузка публикаций"
        return statusText
    }
    readonly property color dashboardProgramStatusColor: errorMessage.length > 0
        ? "#F87171" : (Boolean(readProp("rule34Client", "busy", false)) ? accentCol : mutedCol)
    readonly property string activePageTitle: {
        for (let i = 0; i < navigationItems.length; ++i) {
            if (navigationItems[i].idx === currentTab) return navigationItems[i].label
        }
        return "Главная"
    }
    readonly property bool textEntryFocused: activeFocusItem
        && (activeFocusItem instanceof TextInput || activeFocusItem instanceof TextEdit)

    function toggleSidebar() {
        if (width < 1180) {
            const expandSidebar = effectiveSidebarCompact
            sidebarCompact = false
            sidebarExpandedByUser = expandSidebar
            return
        }
        sidebarExpandedByUser = false
        sidebarCompact = !sidebarCompact
    }
    readonly property var savedShortcuts: readProp("settingsManager", "shortcuts", ({}))
    readonly property var searchMediaTypes: readProp("settingsManager", "searchMediaTypes", ["photo", "video", "gif"])
    property var tagSuggestions: []
    property bool welcomeDismissed: true
    property bool authUnlocked: !Boolean(readProp("settingsManager", "lockOnStartup", false))
    onAuthUnlockedChanged: function() {
        callMethod("animationController", "startInactivityLockTimer", [authUnlocked])
    }
    property string pinSettingsStatus: ""
    property bool staggeredMode: Boolean(readProp("settingsManager", "staggeredMode", false))
    property bool searchHelpOpen: false

    property var allPosts: []
    property var filteredPosts: []
    property var favoritesList: []
    property var favoritePostsList: []
    property var filteredFavoritesList: []
    property var historyList: []
    property var tagChips: []
    property var blacklistChips: []
    property var lastRemovedFav: null

    property int favMediaFilter: 0 // 0: Все, 1: Фото, 2: Видео
    property string favTagFilter: ""

    property int currentIndex: 0
    property int currentPage: 0
    property string activeTags: ""
    property string statusText: "Готово к работе"
    property string errorMessage: ""
    property string errorHint: ""

    property bool viewerOpen: false
    property bool viewerFromFavorites: false
    property var viewerPosts: []
    property int viewerIndex: 0
    property var viewerPost: ({})
    property bool hudVisible: true
    property bool viewerScreenLocked: false
    property bool exitArmed: false
    property string folderTargetKey: "downloadDir"
    property int currentVolumePercent: {
        const vol = Number(readProp("settingsManager", "lastVolumePercent",
                                    readProp("appController", "volumePercent", 80)))
        return isFinite(vol) ? Math.max(0, Math.min(100, Math.round(vol))) : 80
    }
    property bool volumeOsdVisible: false
    property string viewerOsdMessage: ""
    property bool viewerOsdVisible: false
    property bool viewerMediaPaused: false
    property string viewerImageError: ""
    property var activeVideoPlayer: null
    property var activeVideoAudioOut: null
    property bool fastForwardActive: false
    property int viewerRotation: 0
    property real videoSpeedRate: 1.0

    signal releaseVideoFastForwardRequested()
    signal viewerSeekFeedbackRequested(real deltaMs)
    signal viewerVolumeOverrideRequested()
    signal viewerZoomStepRequested(real factor)
    signal viewerZoomResetRequested()

    readonly property bool viewerIsVideo: {
        if (!rootWindow.viewerPost) return false
        const fileUrl = String(rootWindow.viewerPost.fileUrl || "")
        const path = fileUrl.split(/[?#]/)[0].toLowerCase()
        const hasVideoExtension = path.endsWith(".mp4")
            || path.endsWith(".webm")
            || path.endsWith(".mov")
        return Boolean(rootWindow.viewerPost.isVideo) || hasVideoExtension
    }
    readonly property bool viewerIsGif: {
        if (!rootWindow.viewerPost) return false
        const fileUrl = String(rootWindow.viewerPost.fileUrl || "")
        const path = fileUrl.split(/[?#]/)[0].toLowerCase()
        return Boolean(rootWindow.viewerPost.isGif) || path.endsWith(".gif")
    }
    readonly property bool viewerIsAudio: {
        if (!rootWindow.viewerPost) return false
        const fileUrl = String(rootWindow.viewerPost.fileUrl || "")
        const path = fileUrl.split(/[?#]/)[0].toLowerCase()
        const hasAudioExtension = path.endsWith(".mp3")
            || path.endsWith(".m4a")
            || path.endsWith(".aac")
            || path.endsWith(".ogg")
            || path.endsWith(".oga")
            || path.endsWith(".opus")
            || path.endsWith(".wav")
            || path.endsWith(".flac")
        return Boolean(rootWindow.viewerPost.isAudio) || hasAudioExtension
    }
    readonly property string viewerMediaUrl: {
        if (!rootWindow.viewerPost) return ""
        const source = rootWindow.viewerIsVideo || rootWindow.viewerIsAudio
            ? rootWindow.viewerPost.fileUrl
            : (rootWindow.viewerPost.fileUrl || rootWindow.viewerPost.previewUrl)
        return String(source || "").trim()
    }
    readonly property bool viewerHasMedia: rootWindow.viewerMediaUrl.length > 0
    readonly property bool viewerHasImage: rootWindow.viewerHasMedia
                                          && !rootWindow.viewerIsVideo
                                          && !rootWindow.viewerIsAudio

    readonly property var currentPost: (filteredPosts.length > 0
                                        && currentIndex >= 0
                                        && currentIndex < filteredPosts.length)
                                       ? filteredPosts[currentIndex]
                                       : null

    readonly property var vp: rootWindow.activeVideoPlayer
    readonly property var vAudioOut: rootWindow.activeVideoAudioOut

    function pt(m) {
        return Math.max(11, Math.round(rootWindow.basePt * m))
    }

    function uiPx(scale, minPx) {
        const floorPx = (typeof minPx === "number" && minPx > 0) ? minPx : 12
        const pxFromPt = rootWindow.basePt * 1.33 * scale
        return Math.max(floorPx, Math.round(pxFromPt))
    }

    function buildNetworkHint(errorText) {
        const msg = String(errorText || "").toLowerCase()
        if (msg.indexOf("not found") >= 0 || msg.indexOf("host ") >= 0 || msg.indexOf("dns") >= 0) {
            return "Не удалось определить адрес хоста (DNS/сеть). Проверьте интернет, VPN или частный DNS (например, 1.1.1.1 / 8.8.8.8) либо адрес API в клиенте."
        }
        return "Проверьте подключение к сети и повторите запрос."
    }

    function clearSearchHistoryNow() {
        rootWindow.callMethod("settingsManager", "clearSearchHistory", [])
        rootWindow.callMethod("settingsManager", "clearDashboardSearchActions", [])
        rootWindow.historyList = []
    }

    function shortcutSequence(action, fallback) {
        const sequence = rootWindow.savedShortcuts[action]
        return sequence ? String(sequence) : fallback
    }

    function setShortcut(action, field, fallback) {
        const accepted = rootWindow.callMethod("settingsManager", "setShortcut", [action, field.text])
        if (!accepted) {
            field.text = rootWindow.shortcutSequence(action, fallback)
            rootWindow.showToast("Недопустимая комбинация клавиш")
        } else {
            rootWindow.showToast("Сочетание сохранено")
        }
    }

    function setScreenLocked(locked) {
        rootWindow.viewerScreenLocked = Boolean(locked)
        if (rootWindow.viewerScreenLocked) {
            rootWindow.hudVisible = false
            rootWindow.viewerOsdVisible = false
            viewerOsdTimer.stop()
            rootWindow.volumeOsdVisible = false
            volumeOsdTimer.stop()
            rootWindow.releaseVideoFastForwardRequested()
        } else {
            rootWindow.hudVisible = true
            rootWindow.showViewerOsd("Управление разблокировано")
            const timeoutMs = Number(readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
            callMethod("animationController", "startHudTimer", [timeoutMs])
        }
    }

    function lockAppNow() {
        rootWindow.closeViewer()
        rootWindow.authUnlocked = false
    }

    function persistFavoritesNow() {
        const fm = resolveCtx("favoritesManager")
        if (fm) {
            if (typeof fm.saveNow === "function") {
                try { fm.saveNow() } catch (e) {}
            } else if (typeof fm.save === "function") {
                try { fm.save() } catch (e) {}
            }
        }

        const sm = resolveCtx("settingsManager")
        if (sm) {
            try {
                if (sm.savedFavoritesJson !== undefined && rootWindow.favoritesList !== undefined) {
                    sm.savedFavoritesJson = JSON.stringify(rootWindow.favoritesList)
                }
            } catch (e) {
                console.warn("Failed to serialize favoritesList:", e)
            }

            try {
                if (sm.savedFavoritePostsJson !== undefined && rootWindow.favoritePostsList !== undefined) {
                    sm.savedFavoritePostsJson = JSON.stringify(rootWindow.favoritePostsList)
                }
            } catch (e) {
                console.warn("Failed to serialize favoritePostsList:", e)
            }

            if (typeof sm.sync === "function") {
                try { sm.sync() } catch (e) {}
            }
        }
    }

    function changeAppPin(currentPinInput, nextPinInput, confirmPinInput) {
        const currentPin = String(currentPinInput || "").trim()
        const nextPin = String(nextPinInput || "").trim()
        const confirmation = String(confirmPinInput || "").trim()
        const manager = rootWindow.resolveCtx("settingsManager")
        if (!manager || typeof manager.verifyAppPin !== "function"
                || typeof manager.setAppPinCode !== "function") {
            rootWindow.pinSettingsStatus = "Хранилище настроек недоступно"
            return false
        }
        if (!manager.verifyAppPin(currentPin)) {
            rootWindow.pinSettingsStatus = "Текущий PIN-код указан неверно"
            return false
        }
        if (!/^\d{4}$/.test(nextPin)) {
            rootWindow.pinSettingsStatus = "Новый PIN-код должен состоять из 4 цифр"
            return false
        }
        if (nextPin !== confirmation) {
            rootWindow.pinSettingsStatus = "Новый PIN-код и подтверждение не совпадают"
            return false
        }

        if (!manager.setAppPinCode(nextPin)) {
            rootWindow.pinSettingsStatus = "Не удалось сохранить PIN-код"
            return false
        }
        manager.sync()
        rootWindow.pinSettingsStatus = ""
        rootWindow.showToast("PIN-код обновлён")
        return true
    }

    function formatTime(ms) {
        if (typeof ms !== "number" || !isFinite(ms) || ms < 0) return "0:00"
        const totalSec = Math.floor(ms / 1000)
        const m = Math.floor(totalSec / 60)
        const s = totalSec % 60
        return m + ":" + (s < 10 ? "0" + s : s)
    }

    function viewerFileName() {
        if (!rootWindow.viewerPost) return "Медиафайл"
        const rawUrl = String(rootWindow.viewerPost.fileUrl || rootWindow.viewerPost.previewUrl || "")
        const path = rawUrl.split(/[?#]/)[0].split(String.fromCharCode(92)).join("/")
        let name = path.substring(path.lastIndexOf("/") + 1)
        try { name = decodeURIComponent(name) } catch (e) {}
        return name || (rootWindow.viewerPost.id ? "Медиафайл #" + rootWindow.viewerPost.id : "Медиафайл")
    }

    function viewerFormatLabel() {
        const name = rootWindow.viewerFileName()
        const dot = name.lastIndexOf(".")
        const extension = dot >= 0 ? name.substring(dot + 1).toUpperCase() : ""
        const category = rootWindow.viewerIsVideo ? "Видео"
                : (rootWindow.viewerIsAudio ? "Аудио"
                   : (rootWindow.viewerIsGif ? "Анимация" : "Изображение"))
        return extension.length > 0 ? category + " • " + extension : category
    }

    function showViewerOsd(message) {
        const text = String(message || "").trim()
        if (!rootWindow.viewerOpen || text.length === 0) return
        rootWindow.viewerOsdMessage = text
        rootWindow.viewerOsdVisible = true
        viewerOsdTimer.restart()
    }

    function toggleViewerFullscreen() {
        const enteringFullscreen = rootWindow.visibility !== Window.FullScreen
        rootWindow.visibility = enteringFullscreen ? Window.FullScreen : Window.Windowed
        if (rootWindow.viewerOpen) {
            rootWindow.showViewerOsd(enteringFullscreen ? "Полноэкранный режим" : "Оконный режим")
            rootWindow.hudVisible = true
            const timeoutMs = Number(rootWindow.readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
            rootWindow.callMethod("animationController", "startHudTimer", [timeoutMs])
        }
    }

    function toFileUrl(pathStr) {
        const clean = String(pathStr || "").trim()
        if (clean.length === 0) return ""
        if (clean.indexOf("file://") === 0) return clean
        const normalized = clean.replace(/\\/g, "/")
        return "file:///" + normalized.replace(/^\/+/, "")
    }

    function fromFileUrl(urlVal) {
        const s = String(urlVal || "").trim()
        if (s.indexOf("file:///") === 0) {
            return decodeURIComponent(s.slice(7)).replace(/^\/([A-Za-z]:)/, "$1")
        }
        if (s.indexOf("file://") === 0) {
            return decodeURIComponent(s.slice(7))
        }
        return s
    }

    function showToast(msg) {
        rootWindow.statusText = String(msg || "")
        toastSnackbar.message = String(msg || "")
        toastSnackbar.open()
    }

    function toggleViewerPlayback() {
        if (!rootWindow.viewerOpen || rootWindow.viewerScreenLocked
                || (!rootWindow.viewerIsVideo && !rootWindow.viewerIsAudio && !rootWindow.viewerIsGif)) {
            return false
        }
        let paused
        if (rootWindow.viewerIsGif) {
            rootWindow.viewerMediaPaused = !rootWindow.viewerMediaPaused
            paused = rootWindow.viewerMediaPaused
        } else {
            if (!rootWindow.vp) return false
            paused = rootWindow.vp.playbackState === MediaPlayer.PlayingState
            if (paused) rootWindow.vp.pause()
            else rootWindow.vp.play()
        }
        rootWindow.showViewerOsd(paused ? "Пауза" : "Воспроизведение")
        rootWindow.hudVisible = true
        const timeoutMs = Number(rootWindow.readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
        rootWindow.callMethod("animationController", "startHudTimer", [timeoutMs])
        return true
    }

    function openFolderPicker(targetKey, currentPath) {
        rootWindow.folderTargetKey = targetKey
        pathFolderDialog.currentFolder = rootWindow.toFileUrl(currentPath)
        pathFolderDialog.open()
    }

    function openPathExternally(pathStr) {
        const cleanPath = String(pathStr || "").trim()
        if (cleanPath.length === 0) {
            infoPopup.dialogTitle = "Путь не задан"
            infoPopup.dialogBody = "Не удалось определить путь к папке."
            infoPopup.open()
            return
        }
        Qt.openUrlExternally(rootWindow.toFileUrl(cleanPath))
    }

    function resetPathToDefault(targetKey) {
        const sm = resolveCtx("settingsManager")
        if (targetKey === "downloadDir") {
            const defDl = String(readProp("platformHelper", "downloadsDir",
                                          readProp("appController", "downloadsPath", "")))
            if (sm && sm.downloadDir !== undefined) sm.downloadDir = defDl
            rootWindow.showToast("Путь обновлён")
        } else if (targetKey === "favoritesMediaDir") {
            const defFav = String(readProp("platformHelper", "favoritesMediaDir", ""))
            if (sm && sm.favoritesMediaDir !== undefined) sm.favoritesMediaDir = defFav
            rootWindow.showToast("Путь обновлён")
        }
    }

    function mediaSourceForUrl(url) {
        const u = String(url || "")
        if (u.length === 0) return ""
        if (u.indexOf("file://") === 0 || u.indexOf("/") === 0) {
            return toFileUrl(u)
        }
        const hasIt = Boolean(callMethod("mediaCache", "contains", [u]))
        if (hasIt) {
            const p = callMethod("mediaCache", "pathForUrl", [u])
            if (p && String(p).length > 0) {
                return toFileUrl(String(p))
            }
        }
        return u
    }

    function formatCacheSize(bytes) {
        let size = Number(bytes)
        if (!isFinite(size) || size <= 0) return "0 Б"
        const units = ["Б", "КБ", "МБ", "ГБ", "ТБ"]
        let unit = 0
        while (size >= 1024 && unit < units.length - 1) {
            size /= 1024
            ++unit
        }
        return size.toFixed(unit === 0 ? 0 : 2) + " " + units[unit]
    }

    function cacheStatusLabel() {
        const state = String(readProp("mediaCache", "cacheStatus", "checking"))
        if (state === "checking") return "Проверяется"
        if (state === "clearing") return "Очищается"
        if (state === "error") return "Ошибка доступа"
        return Boolean(readProp("mediaCache", "cacheAvailable", false)) ? "Кэш имеется" : "Кэш отсутствует"
    }

    function matchingCommands(query) {
        const needle = String(query || "").trim().toLowerCase()
        const availableCommands = rootWindow.commandItems.filter(function(item) {
            return !item.requiresViewer || rootWindow.viewerOpen
        })
        if (needle.length === 0) return availableCommands
        return availableCommands.filter(function(item) {
            const searchableText = item.title + " " + item.description + " " + (item.keywords || "")
            return searchableText.toLowerCase().indexOf(needle) >= 0
        })
    }

    function openSettingsSection(sectionCard) {
        rootWindow.currentTab = 3
        Qt.callLater(function() { settingsFlickable.scrollToCard(sectionCard) })
    }

    function runCommand(commandId) {
        commandPalette.close()
        switch (commandId) {
        case "dashboard": rootWindow.currentTab = 4; break
        case "feed": rootWindow.currentTab = 0; break
        case "favorites": rootWindow.currentTab = 1; break
        case "search": rootWindow.currentTab = 2; break
        case "settings": rootWindow.currentTab = 3; break
        case "settingsPrivacy": rootWindow.openSettingsSection(privacySectionCard); break
        case "settingsAppearance": rootWindow.openSettingsSection(appearanceSectionCard); break
        case "settingsFeed": rootWindow.openSettingsSection(feedSearchSectionCard); break
        case "settingsPlayer": rootWindow.openSettingsSection(playerSectionCard); break
        case "settingsHotkeys": rootWindow.openSettingsSection(hotkeysSectionCard); break
        case "settingsStorage": rootWindow.openSettingsSection(storageSectionCard); break
        case "settingsAbout": rootWindow.openSettingsSection(aboutSectionCard); break
        case "refresh": rootWindow.triggerSearch(rootWindow.activeTags, 0); break
        case "quickSettings": settingsPopover.open(); break
        case "openDownloads": rootWindow.openPathExternally(rootWindow.currentDownloadDir); break
        case "fullscreen":
            rootWindow.toggleViewerFullscreen()
            break
        case "lock": rootWindow.lockAppNow(); break
        case "help":
            infoPopup.dialogTitle = "Справка и управление"
            infoPopup.dialogBody = String(rootWindow.callMethod("hotkeysManager", "helpSectionText", []) || "")
            infoPopup.open()
            break
        case "playback": rootWindow.toggleViewerPlayback(); break
        case "closeViewer": rootWindow.closeViewer(); break
        }
        appRoot.forceActiveFocus()
    }

    function splitTokens(raw) {
        if (!raw) return []
        const str = Array.isArray(raw) ? raw.join(" ") : String(raw)
        return str.split(/[\s,]+/).map(function(t) { return t.trim() }).filter(function(t) { return t.length > 0 })
    }

    function syncChipsFromState() {
        rootWindow.tagChips = splitTokens(rootWindow.activeTags)
        const blRaw = readProp("searchController", "blacklistRaw",
                               readProp("settingsManager", "blacklistRaw", ""))
        rootWindow.blacklistChips = splitTokens(blRaw)
    }

    function applyTagChipsToQuery() {
        rootWindow.activeTags = rootWindow.tagChips.join(" ")
    }

    function addTagChip(rawText) {
        const tokens = splitTokens(rawText)
        if (tokens.length === 0) return
        const next = rootWindow.tagChips.slice()
        for (let i = 0; i < tokens.length; ++i) {
            if (next.indexOf(tokens[i]) < 0) next.push(tokens[i])
        }
        rootWindow.tagChips = next
        applyTagChipsToQuery()
    }

    function removeTagChip(tag) {
        rootWindow.tagChips = rootWindow.tagChips.filter(function(t) { return t !== tag })
        applyTagChipsToQuery()
    }

    function addBlacklistChip(rawText) {
        const tokens = splitTokens(rawText)
        if (tokens.length === 0) return
        const next = rootWindow.blacklistChips.slice()
        for (let i = 0; i < tokens.length; ++i) {
            if (next.indexOf(tokens[i]) < 0) next.push(tokens[i])
        }
        rootWindow.blacklistChips = next
        commitBlacklistChips()
    }

    function removeBlacklistChip(tag) {
        rootWindow.blacklistChips = rootWindow.blacklistChips.filter(function(t) { return t !== tag })
        commitBlacklistChips()
    }

    function commitBlacklistChips() {
        const joined = rootWindow.blacklistChips.join(", ")
        const sm = resolveCtx("settingsManager")
        if (sm && sm.blacklistRaw !== undefined) sm.blacklistRaw = joined
        callMethod("searchController", "setBlacklistFromRaw", [joined])
        applyFilterAndRefresh()
    }

    function resetAllFilters() {
        rootWindow.tagChips = []
        rootWindow.activeTags = ""
        rootWindow.blacklistChips = []
        rootWindow.errorMessage = ""
        rootWindow.errorHint = ""
        commitBlacklistChips()
        triggerSearch("", 0)
    }

    function postMatchesFavFilters(metaObj) {
        const isVid = Boolean(metaObj && metaObj.isVideo)
        if (rootWindow.favMediaFilter === 1 && isVid) return false
        if (rootWindow.favMediaFilter === 2 && !isVid) return false

        const q = String(rootWindow.favTagFilter || "").trim().toLowerCase()
        if (q.length > 0) {
            const tokens = q.split(/\s+/).filter(function(t) { return t.length > 0 })
            const hay = (String((metaObj && metaObj.tags) || "") + " #" + String((metaObj && metaObj.id) || "")).toLowerCase()
            for (let i = 0; i < tokens.length; ++i) {
                if (hay.indexOf(tokens[i]) < 0) return false
            }
        }
        return true
    }

    function rebuildFilteredFavorites() {
        const out = []
        for (let i = 0; i < rootWindow.favoritesList.length; ++i) {
            const idStr = String(rootWindow.favoritesList[i] || "")
            if (idStr.length === 0) continue
            const meta = rootWindow.findFavMeta(idStr)
            if (postMatchesFavFilters(meta)) {
                out.push(idStr)
            }
        }
        rootWindow.filteredFavoritesList = out
    }

    function syncBackendLists() {
        const fm = resolveCtx("favoritesManager")
        if (fm) {
            const fav = readProp("favoritesManager", "favorites", null)
            if (fav !== null && fav !== undefined) {
                rootWindow.favoritesList = normalizePosts(fav).map(function(x) { return String(x) })
            }

            const favPosts = readProp("favoritesManager", "favoritePosts", null)
            if (favPosts !== null && favPosts !== undefined) {
                rootWindow.favoritePostsList = normalizePosts(favPosts)
            }
        }

        if (rootWindow.favoritesList.length === 0) {
            const rawFavJson = String(readProp("settingsManager", "savedFavoritesJson", ""))
            if (rawFavJson.length > 0) {
                try {
                    const parsed = JSON.parse(rawFavJson)
                    if (Array.isArray(parsed) && parsed.length > 0) {
                        rootWindow.favoritesList = parsed.map(function(x) { return String(x) })
                    }
                } catch (e) {}
            }
        }

        if (rootWindow.favoritePostsList.length === 0) {
            const rawPostsJson = String(readProp("settingsManager", "savedFavoritePostsJson", ""))
            if (rawPostsJson.length > 0) {
                try {
                    const parsedPosts = JSON.parse(rawPostsJson)
                    if (Array.isArray(parsedPosts) && parsedPosts.length > 0) {
                        rootWindow.favoritePostsList = parsedPosts
                    }
                } catch (e) {}
            }
        }

        const hist = readProp("appController", "searchHistory",
                              readProp("settingsManager", "searchHistory", null))
        if (Array.isArray(hist)) rootWindow.historyList = hist.slice()

        const missing = callMethod("favoritesManager", "idsMissingMeta", [])
        if (Array.isArray(missing)) {
            for (let i = 0; i < missing.length; ++i) {
                callMethod("rule34Client", "fetchPostMeta", [missing[i]])
            }
        }

        rebuildFilteredFavorites()
    }

    function isFavoriteId(postId) {
        if (postId === undefined || postId === null) return false
        return rootWindow.favoritesList.indexOf(String(postId)) >= 0
    }

    function findFavMeta(idStr) {
        for (let i = 0; i < rootWindow.favoritePostsList.length; ++i) {
            const p = rootWindow.favoritePostsList[i]
            if (p && String(p.id) === idStr) return p
        }
        for (let j = 0; j < rootWindow.allPosts.length; ++j) {
            const ap = rootWindow.allPosts[j]
            if (ap && String(ap.id) === idStr) return ap
        }
        return ({ id: idStr, previewUrl: "", fileUrl: "", tags: "", isVideo: false })
    }

    function buildFavoritesViewerList(idsSource) {
        const src = Array.isArray(idsSource) ? idsSource : rootWindow.favoritesList
        const list = []
        for (let i = 0; i < src.length; ++i) {
            const idStr = String(src[i] || "")
            if (idStr.length === 0) continue
            list.push(findFavMeta(idStr))
        }
        return list
    }

    function togglePostFavorite(postObjOrId) {
        const idStr = (typeof postObjOrId === "object" && postObjOrId !== null)
                ? String(postObjOrId.id || "")
                : String(postObjOrId || "")
        if (idStr.length === 0) return

        const postObj = (typeof postObjOrId === "object" && postObjOrId !== null)
                ? postObjOrId : findFavMeta(idStr)

        const next = rootWindow.favoritesList.slice()
        const idx = next.indexOf(idStr)
        const willAdd = idx < 0

        if (willAdd) {
            next.unshift(idStr)
            const nextMeta = rootWindow.favoritePostsList.filter(function(item) {
                return !item || String(item.id) !== idStr
            })
            nextMeta.unshift(postObj)
            rootWindow.favoritePostsList = nextMeta
        } else {
            next.splice(idx, 1)
            rootWindow.favoritePostsList = rootWindow.favoritePostsList.filter(function(item) {
                return !item || String(item.id) !== idStr
            })
        }
        rootWindow.favoritesList = next
        rebuildFilteredFavorites()

        const fm = resolveCtx("favoritesManager")
        if (fm) {
            if (typeof fm.setFavorite === "function") {
                callMethod("favoritesManager", "setFavorite", [idStr, willAdd])
                if (willAdd && typeof fm.setPostMeta === "function") {
                    callMethod("favoritesManager", "setPostMeta", [postObj])
                }
            } else {
                callMethod("favoritesManager", "toggleFavoritePost", [postObj])
            }
        }

        rootWindow.recordDashboardAction({
            kind: "favorite",
            title: willAdd ? "Добавлено в избранное" : "Удалено из избранного"
        })

        if (willAdd) {
            favBadgeBounce.restart()
            if (Boolean(readProp("settingsManager", "saveFavoritesLocalMedia", false)) && postObj) {
                const favoriteUrl = String(postObj.fileUrl || postObj.previewUrl || "")
                if (favoriteUrl.length > 0) {
                    callMethod("appController", "saveMediaToFavorites", [favoriteUrl, idStr])
                }
            }
        }
        persistFavoritesNow()

        if (rootWindow.viewerOpen && rootWindow.viewerFromFavorites) {
            const updatedFavPosts = buildFavoritesViewerList(rootWindow.filteredFavoritesList)
            if (updatedFavPosts.length === 0) {
                rootWindow.closeViewer()
            } else {
                rootWindow.viewerPosts = updatedFavPosts
                rootWindow.viewerIndex = Math.min(rootWindow.viewerIndex, updatedFavPosts.length - 1)
                rootWindow.viewerPost = updatedFavPosts[rootWindow.viewerIndex]
            }
        }
    }

    function removeFavoriteWithUndo(idStr) {
        const cleanId = String(idStr || "")
        if (cleanId.length === 0) return
        const meta = findFavMeta(cleanId)
        rootWindow.lastRemovedFav = { id: cleanId, meta: meta }

        rootWindow.favoritesList = rootWindow.favoritesList.filter(function(x) { return String(x) !== cleanId })
        rootWindow.favoritePostsList = rootWindow.favoritePostsList.filter(function(p) {
            return !p || String(p.id) !== cleanId
        })
        rebuildFilteredFavorites()

        const fm = resolveCtx("favoritesManager")
        if (fm) {
            callMethod("favoritesManager", "setFavorite", [cleanId, false])
            }
            rootWindow.recordDashboardAction({ kind: "favorite", title: "Удалено из избранного" })
            persistFavoritesNow()
            undoSnackbar.open()
    }

    function undoRemoveFavorite() {
        if (!rootWindow.lastRemovedFav) return
        const item = rootWindow.lastRemovedFav
        rootWindow.lastRemovedFav = null

        if (rootWindow.favoritesList.indexOf(item.id) < 0) {
            rootWindow.favoritesList = [item.id].concat(rootWindow.favoritesList)
        }
        if (item.meta) {
            const filteredMeta = rootWindow.favoritePostsList.filter(function(p) {
                return !p || String(p.id) !== item.id
            })
            filteredMeta.unshift(item.meta)
            rootWindow.favoritePostsList = filteredMeta
        }
        rebuildFilteredFavorites()

        const fm = resolveCtx("favoritesManager")
        if (fm) {
            callMethod("favoritesManager", "setFavorite", [item.id, true])
            if (item.meta && typeof fm.setPostMeta === "function") {
                callMethod("favoritesManager", "setPostMeta", [item.meta])
            }
        }
        persistFavoritesNow()
        favBadgeBounce.restart()
        undoSnackbar.close()
    }

    function normalizePosts(raw) {
        if (!raw) return []
        if (Array.isArray(raw)) return raw
        if (typeof raw.length === "number") {
            const res = []
            for (let i = 0; i < raw.length; ++i) res.push(raw[i])
            return res
        }
        return []
    }

    function applyFilterAndRefresh() {
        const mode = String(readProp("settingsManager", "searchSortMode", "top"))
        const results = callMethod("searchController", "filterAndSortPosts",
                                   [rootWindow.allPosts, normalizePosts(rootWindow.searchMediaTypes), mode])
        rootWindow.filteredPosts = Array.isArray(results) ? results : []
        if (rootWindow.currentIndex >= rootWindow.filteredPosts.length) {
            rootWindow.currentIndex = Math.max(0, rootWindow.filteredPosts.length - 1)
        }
        updateStatusSummary()
    }

    function updateStatusSummary() {
        const total = rootWindow.filteredPosts.length
        const isBusy = Boolean(readProp("rule34Client", "busy", false))
        if (total === 0) {
            rootWindow.statusText = isBusy ? "Загрузка..." : "Нет постов"
        } else {
            rootWindow.statusText = (rootWindow.currentIndex + 1) + "/" + total
                    + " • Стр. " + (rootWindow.currentPage + 1)
        }
    }

    function triggerSearch(queryStr, pageNum) {
        const cleanQuery = String(queryStr || "").trim()
        rootWindow.activeTags = cleanQuery
        rootWindow.tagChips = splitTokens(cleanQuery)
        rootWindow.currentPage = Math.max(0, pageNum)
        rootWindow.errorMessage = ""
        rootWindow.errorHint = ""

        if (cleanQuery.length > 0) {
            callMethod("appController", "addSearchHistory", [cleanQuery])
            const hist = readProp("appController", "searchHistory", null)
            if (Array.isArray(hist)) {
                rootWindow.historyList = hist.slice()
            } else {
                const nextH = rootWindow.historyList.filter(function(h) { return h !== cleanQuery })
                nextH.unshift(cleanQuery)
                rootWindow.historyList = nextH.slice(0, 25)
            }
        }

        if (cleanQuery.length > 0) {
            rootWindow.recordDashboardAction({
                kind: "search",
                title: "Поиск: " + cleanQuery,
                query: cleanQuery
            })
        }

        const lim = Number(readProp("settingsManager", "pageLimit", 40)) || 40
        callMethod("rule34Client", "fetchPosts", [cleanQuery, rootWindow.currentPage, lim])
        callMethod("animationController", "startSkeleton", ["Загрузка постов"])
        updateStatusSummary()
    }

    function dashboardMediaSnapshot(post) {
        if (!post || typeof post !== "object") return null
        const fileUrl = String(post.fileUrl || post.previewUrl || "").trim()
        if (fileUrl.length === 0) return null
        const path = fileUrl.split(/[?#]/)[0].toLowerCase()
        const hasAudioExtension = path.endsWith(".mp3") || path.endsWith(".m4a")
                || path.endsWith(".aac") || path.endsWith(".ogg") || path.endsWith(".oga")
                || path.endsWith(".opus") || path.endsWith(".wav") || path.endsWith(".flac")
        return {
            id: String(post.id || fileUrl),
            fileUrl: fileUrl,
            previewUrl: String(post.previewUrl || fileUrl),
            tags: String(post.tags || ""),
            isVideo: Boolean(post.isVideo) || path.endsWith(".mp4") || path.endsWith(".webm") || path.endsWith(".mov"),
            isGif: Boolean(post.isGif) || path.endsWith(".gif"),
            isAudio: Boolean(post.isAudio) || hasAudioExtension,
            width: Number(post.width || 0),
            height: Number(post.height || 0)
        }
    }

    function recordDashboardMedia(post) {
        const media = dashboardMediaSnapshot(post)
        if (media) callMethod("settingsManager", "recordDashboardMedia", [media])
    }

    function recordDashboardAction(action) {
        callMethod("settingsManager", "recordDashboardAction", [action])
    }

    function persistDashboardPlayback(positionMs, durationMs) {
        if (!rootWindow.viewerOpen || (!rootWindow.viewerIsVideo && !rootWindow.viewerIsAudio)
                || !rootWindow.viewerPost) return false
        const media = dashboardMediaSnapshot(rootWindow.viewerPost)
        const position = Number(positionMs)
        const duration = Number(durationMs)
        if (!media || (!media.isVideo && !media.isAudio) || !isFinite(position) || !isFinite(duration)
                || position <= 0 || duration <= position) return false
        media.positionMs = Math.round(position)
        media.durationMs = Math.round(duration)
        const manager = rootWindow.resolveCtx("settingsManager")
        if (!manager) return false
        manager.dashboardLastPlayback = media
        return true
    }

    function openDashboardMedia(post, resumePositionMs) {
        const media = dashboardMediaSnapshot(post)
        if (!media) {
            rootWindow.showToast("Не удалось открыть: у медиафайла отсутствует адрес")
            return
        }
        rootWindow.pendingPlaybackPositionMs = (media.isVideo || media.isAudio)
                ? Math.max(0, Math.round(Number(resumePositionMs) || 0)) : 0
        rootWindow.viewerMediaPaused = false
        rootWindow.viewerImageError = ""
        rootWindow.viewerRotation = 0
        rootWindow.videoSpeedRate = 1.0
        rootWindow.viewerScreenLocked = false
        rootWindow.viewerFromFavorites = false
        rootWindow.viewerPosts = [media]
        rootWindow.viewerIndex = 0
        rootWindow.viewerPost = media
        photoStage.resetPhotoTransform()
        rootWindow.viewerOpen = true
        rootWindow.hudVisible = true
        rootWindow.recordDashboardMedia(media)
        const timeoutMs = Number(readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
        callMethod("animationController", "startHudTimer", [timeoutMs])
    }

    function openViewerFromFeed(index) {
        if (rootWindow.filteredPosts.length === 0) return
        const idx = Math.max(0, Math.min(rootWindow.filteredPosts.length - 1, index))
        rootWindow.currentIndex = idx
        updateStatusSummary()
        rootWindow.viewerRotation = 0
        rootWindow.videoSpeedRate = 1.0
        rootWindow.viewerMediaPaused = false
        rootWindow.viewerImageError = ""
        rootWindow.viewerScreenLocked = false
        rootWindow.viewerFromFavorites = false
        rootWindow.viewerPosts = rootWindow.filteredPosts.slice()
        rootWindow.viewerIndex = idx
        rootWindow.viewerPost = rootWindow.viewerPosts[idx]
        rootWindow.pendingPlaybackPositionMs = 0
        rootWindow.recordDashboardMedia(rootWindow.viewerPost)
        photoStage.resetPhotoTransform()
        rootWindow.viewerOpen = true
        rootWindow.hudVisible = true
        const timeoutMs = Number(readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
        callMethod("animationController", "startHudTimer", [timeoutMs])
    }

    function openViewerFromFilteredFavorites(index) {
        const favList = buildFavoritesViewerList(rootWindow.filteredFavoritesList)
        if (favList.length === 0) return
        const idx = Math.max(0, Math.min(favList.length - 1, index))
        rootWindow.viewerRotation = 0
        rootWindow.videoSpeedRate = 1.0
        rootWindow.viewerMediaPaused = false
        rootWindow.viewerImageError = ""
        rootWindow.viewerScreenLocked = false
        rootWindow.viewerFromFavorites = true
        rootWindow.viewerPosts = favList
        rootWindow.viewerIndex = idx
        rootWindow.viewerPost = favList[idx]
        rootWindow.pendingPlaybackPositionMs = 0
        rootWindow.recordDashboardMedia(rootWindow.viewerPost)
        photoStage.resetPhotoTransform()
        rootWindow.viewerOpen = true
        rootWindow.hudVisible = true
        const timeoutMs = Number(readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
        callMethod("animationController", "startHudTimer", [timeoutMs])
    }

    function stepViewerPost(delta) {
        if (rootWindow.viewerScreenLocked) return
        if (!rootWindow.viewerOpen || rootWindow.viewerPosts.length === 0) return
        rootWindow.persistDashboardPlayback(rootWindow.vp ? rootWindow.vp.position : 0,
                                            rootWindow.vp ? rootWindow.vp.duration : 0)
        rootWindow.pendingPlaybackPositionMs = 0
        const nextIdx = rootWindow.viewerIndex + delta
        if (nextIdx >= 0 && nextIdx < rootWindow.viewerPosts.length) {
            rootWindow.viewerRotation = 0
            rootWindow.videoSpeedRate = 1.0
            rootWindow.viewerMediaPaused = false
            rootWindow.viewerImageError = ""
            viewerSlideAnim.direction = delta >= 0 ? 1 : -1
            photoStage.resetPhotoTransform()
            rootWindow.viewerIndex = nextIdx
            rootWindow.viewerPost = rootWindow.viewerPosts[nextIdx]
            rootWindow.recordDashboardMedia(rootWindow.viewerPost)
            viewerSlideAnim.restart()
            if (!rootWindow.viewerFromFavorites) {
                rootWindow.currentIndex = nextIdx
                updateStatusSummary()
            }
        } else if (!rootWindow.viewerFromFavorites) {
            if (delta > 0 && !Boolean(readProp("rule34Client", "busy", false))) {
                triggerSearch(rootWindow.activeTags, rootWindow.currentPage + 1)
            } else if (delta < 0 && rootWindow.currentPage > 0 && !Boolean(readProp("rule34Client", "busy", false))) {
                triggerSearch(rootWindow.activeTags, rootWindow.currentPage - 1)
            }
        }
    }

    function closeViewer() {
        rootWindow.persistDashboardPlayback(rootWindow.vp ? rootWindow.vp.position : 0,
                                            rootWindow.vp ? rootWindow.vp.duration : 0)
        rootWindow.pendingPlaybackPositionMs = 0
        rootWindow.releaseVideoFastForwardRequested()
        rootWindow.viewerOsdVisible = false
        viewerOsdTimer.stop()
        volumeOsdTimer.stop()
        rootWindow.volumeOsdVisible = false
        rootWindow.viewerMediaPaused = false
        rootWindow.viewerImageError = ""
        rootWindow.viewerScreenLocked = false
        photoStage.resetPhotoTransform()
        rootWindow.viewerOpen = false
        rootWindow.viewerFromFavorites = false
        rootWindow.viewerPosts = []
        callMethod("animationController", "stopHudTimer", [])
    }

    function seekBy(ms) {
        if (rootWindow.viewerScreenLocked || !rootWindow.vp || !rootWindow.vp.seekable) return
        const target = rootWindow.vp.position + ms
        const dur = rootWindow.vp.duration > 0 ? rootWindow.vp.duration : target
        rootWindow.vp.position = Math.max(0, Math.min(dur, target))
        rootWindow.viewerSeekFeedbackRequested(ms)
        rootWindow.showViewerOsd("Перемотка " + Math.round(Math.abs(ms) / 1000)
                                 + " с " + (ms < 0 ? "назад" : "вперёд"))
    }

    function showVolumeOsd() {
        rootWindow.volumeOsdVisible = true
        volumeOsdTimer.restart()
    }

    function setVolumePercent(percent) {
        const value = Math.max(0, Math.min(100, Math.round(Number(percent))))
        const manager = rootWindow.resolveCtx("settingsManager")
        if (manager) manager.lastVolumePercent = value
        rootWindow.viewerVolumeOverrideRequested()
        if (rootWindow.vAudioOut) rootWindow.vAudioOut.volume = value / 100.0
        rootWindow.showVolumeOsd()
    }

    function toggleMute() {
        if (!rootWindow.vAudioOut) return
        rootWindow.vAudioOut.muted = !rootWindow.vAudioOut.muted
        if (!rootWindow.vAudioOut.muted && rootWindow.vp && rootWindow.vp.hasAudio) {
            rootWindow.vAudioOut.volume = rootWindow.currentVolumePercent / 100.0
        }
        rootWindow.showVolumeOsd()
    }

    Timer {
        id: viewerOsdTimer
        interval: 1450
        repeat: false
        onTriggered: rootWindow.viewerOsdVisible = false
    }

    Timer {
        id: volumeOsdTimer
        interval: 1700
        repeat: false
        onTriggered: function() { rootWindow.volumeOsdVisible = false }
    }

    function toggleHud() {
        if (rootWindow.viewerScreenLocked) return
        rootWindow.hudVisible = !rootWindow.hudVisible
        if (rootWindow.hudVisible) {
            const timeoutMs = Number(readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
            callMethod("animationController", "startHudTimer", [timeoutMs])
        }
    }

    function handleBack() {
        if (infoPopup.opened) { infoPopup.close(); return true }
        if (toastSnackbar.opened) { toastSnackbar.close(); return true }
        if (undoSnackbar.opened) { undoSnackbar.close(); return true }
        if (rootWindow.viewerScreenLocked) { rootWindow.setScreenLocked(false); return true }
        if (rootWindow.viewerOpen) { closeViewer(); return true }
        if (rootWindow.currentTab !== 4) { rootWindow.currentTab = 4; return true }
        if (!rootWindow.exitArmed) {
            rootWindow.exitArmed = true
            exitTimer.restart()
            return true
        }
        return false
    }

    onClosing: function(close) {
        rootWindow.persistFavoritesNow()
        rootWindow.persistDashboardPlayback(rootWindow.vp ? rootWindow.vp.position : 0,
                                            rootWindow.vp ? rootWindow.vp.duration : 0)
        if (rootWindow.handleBack()) close.accepted = false
    }

    Connections {
        target: rootWindow.resolveCtx("animationController")
        function onInactivityLockTimeout() {
            if (!rootWindow.authUnlocked) return
            rootWindow.closeViewer()
            rootWindow.authUnlocked = false
            rootWindow.showToast("Приложение заблокировано из-за бездействия")
        }
    }

    Connections {
        target: Qt.application
        function onStateChanged(state) {
            if (state !== Qt.ApplicationActive) {
                rootWindow.persistFavoritesNow()
                rootWindow.persistDashboardPlayback(rootWindow.vp ? rootWindow.vp.position : 0,
                                                    rootWindow.vp ? rootWindow.vp.duration : 0)
                if (rootWindow.clearHistoryOnMinimizeEnabled) {
                    rootWindow.clearSearchHistoryNow()
                }
                rootWindow.releaseVideoFastForwardRequested()
                if (rootWindow.vp && Boolean(rootWindow.readProp("settingsManager", "autoPauseOnMinimize", true))) {
                    rootWindow.vp.pause()
                }
                if (rootWindow.autoLockEnabled) {
                    rootWindow.closeViewer()
                    rootWindow.authUnlocked = false
                }
            } else if (state === Qt.ApplicationActive) {
                const sm = rootWindow.resolveCtx("settingsManager")
                if (sm && sm.autoPauseOnMinimize === true && rootWindow.authUnlocked
                        && rootWindow.viewerOpen
                        && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)) {
                    if (rootWindow.vp && Boolean(rootWindow.readProp("settingsManager", "fullscreenAutoplay", true))) {
                        rootWindow.vp.play()
                    }
                }
            }
        }
    }

    Timer {
        id: exitTimer
        interval: 2200
        onTriggered: rootWindow.exitArmed = false
    }

    Timer {
        interval: 5000
        repeat: true
        running: rootWindow.viewerOpen && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                 && rootWindow.vp && rootWindow.vp.playbackState === MediaPlayer.PlayingState
        onTriggered: rootWindow.persistDashboardPlayback(rootWindow.vp.position, rootWindow.vp.duration)
    }

    Shortcut {
        sequence: "Ctrl+K"
        enabled: !rootWindow.textEntryFocused && rootWindow.authUnlocked
        onActivated: function() {
            rootWindow.commandQuery = ""
            commandPalette.open()
        }
    }
    Shortcut {
        sequence: rootWindow.shortcutSequence("find", "Ctrl+F")
        enabled: !rootWindow.textEntryFocused
        onActivated: {
            rootWindow.currentTab = 0
            quickSearchField.forceActiveFocus()
        }
    }
    Shortcut {
        sequence: "/"
        enabled: !rootWindow.textEntryFocused
        onActivated: {
            rootWindow.currentTab = 0
            quickSearchField.forceActiveFocus()
        }
    }
    Shortcut { sequence: rootWindow.shortcutSequence("tab1", "Ctrl+1"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.currentTab = 0 } }
    Shortcut { sequence: rootWindow.shortcutSequence("tab2", "Ctrl+2"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.currentTab = 1 } }
    Shortcut { sequence: rootWindow.shortcutSequence("tab3", "Ctrl+3"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.currentTab = 2 } }
    Shortcut { sequence: rootWindow.shortcutSequence("sidebar", "Ctrl+B"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.toggleSidebar() } }
    Shortcut { sequence: rootWindow.shortcutSequence("lock", "Ctrl+L"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.lockAppNow() } }
    Shortcut { sequence: rootWindow.shortcutSequence("refresh", "F5"); enabled: !rootWindow.textEntryFocused; onActivated: function() { rootWindow.triggerSearch(rootWindow.activeTags, 0) } }
    Shortcut { sequence: "Ctrl+R"; enabled: !rootWindow.textEntryFocused; onActivated: rootWindow.triggerSearch(rootWindow.activeTags, 0) }
    Shortcut {
        sequence: rootWindow.shortcutSequence("fullscreen", "F11")
        enabled: !rootWindow.textEntryFocused
        onActivated: rootWindow.toggleViewerFullscreen()
    }
    Shortcut {
        sequence: rootWindow.shortcutSequence("help", "F1")
        enabled: !rootWindow.textEntryFocused
        onActivated: function() {
            infoPopup.dialogTitle = "Справка и управление"
            infoPopup.dialogBody = String(rootWindow.callMethod("hotkeysManager", "helpSectionText", []) || "")
            infoPopup.open()
        }
    }
    Shortcut { sequence: "Left"; enabled: rootWindow.viewerOpen && rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.seekBy(-5000) } }
    Shortcut { sequence: "Right"; enabled: rootWindow.viewerOpen && rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.seekBy(5000) } }
    Shortcut { sequence: "A"; enabled: rootWindow.viewerOpen && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.stepViewerPost(-1) } }
    Shortcut { sequence: "D"; enabled: rootWindow.viewerOpen && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.stepViewerPost(1) } }
    Shortcut { sequence: "L"; enabled: rootWindow.viewerOpen && rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.seekBy(10000) } }
    Shortcut { sequence: "Shift+Left"; enabled: rootWindow.viewerOpen && rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.seekBy(-5000) } }
    Shortcut { sequence: "Shift+Right"; enabled: rootWindow.viewerOpen && rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.seekBy(5000) } }
    Shortcut {
        sequence: "Up"
        enabled: rootWindow.viewerOpen
                 && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                 && !rootWindow.textEntryFocused
        onActivated: function() {
            if (!rootWindow.vAudioOut) return
            rootWindow.setVolumePercent(rootWindow.currentVolumePercent + 10)
        }
    }
    Shortcut {
        sequence: "Down"
        enabled: rootWindow.viewerOpen
                 && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                 && !rootWindow.textEntryFocused
        onActivated: function() {
            if (!rootWindow.vAudioOut) return
            rootWindow.setVolumePercent(rootWindow.currentVolumePercent - 10)
        }
    }
    Shortcut {
        sequence: "M"
        enabled: rootWindow.viewerOpen
                 && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                 && rootWindow.vp !== null
                 && rootWindow.vp.hasAudio
                 && !rootWindow.textEntryFocused
        onActivated: function() { rootWindow.toggleMute() }
    }
    Shortcut {
        sequence: "F"
        enabled: rootWindow.viewerOpen && !rootWindow.textEntryFocused
        onActivated: rootWindow.toggleViewerFullscreen()
    }
    Shortcut {
        sequence: "S"
        enabled: rootWindow.viewerOpen && !rootWindow.textEntryFocused
        onActivated: function() { rootWindow.closeViewer() }
    }
    Shortcut {
        sequence: "Ctrl+S"
        enabled: rootWindow.viewerOpen && !rootWindow.textEntryFocused
        onActivated: function() {
            if (!rootWindow.viewerPost) return
            rootWindow.callMethod("appController", "saveMediaToDownloads",
                                 [rootWindow.viewerPost.fileUrl || rootWindow.viewerPost.previewUrl,
                                  String(rootWindow.viewerPost.id || "")])
        }
    }
    Shortcut { sequence: "+"; enabled: rootWindow.viewerOpen && !rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.viewerZoomStepRequested(1.2) } }
    Shortcut { sequence: "-"; enabled: rootWindow.viewerOpen && !rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.viewerZoomStepRequested(0.84) } }
    Shortcut { sequence: "0"; enabled: rootWindow.viewerOpen && !rootWindow.viewerIsVideo && !rootWindow.textEntryFocused; onActivated: function() { rootWindow.viewerZoomResetRequested() } }
    Shortcut {
        sequence: "?"
        enabled: !rootWindow.textEntryFocused
        onActivated: function() {
            infoPopup.dialogTitle = "Справка и управление"
            infoPopup.dialogBody = String(rootWindow.callMethod("hotkeysManager", "helpSectionText", []) || "")
            infoPopup.open()
        }
    }

    FolderDialog {
        id: pathFolderDialog
        title: rootWindow.folderTargetKey === "downloadDir"
               ? "Папка скачивания медиа"
               : "Папка локального избранного"
        onAccepted: {
            const chosenPath = rootWindow.fromFileUrl(selectedFolder)
            if (chosenPath.length === 0) return
            const sm = rootWindow.resolveCtx("settingsManager")
            if (rootWindow.folderTargetKey === "downloadDir") {
                if (sm && sm.downloadDir !== undefined) sm.downloadDir = chosenPath
                rootWindow.showToast("Путь обновлён")
            } else if (rootWindow.folderTargetKey === "favoritesMediaDir") {
                if (sm && sm.favoritesMediaDir !== undefined) sm.favoritesMediaDir = chosenPath
                rootWindow.showToast("Путь обновлён")
            }
        }
    }

    FileDialog {
        id: mediaSaveDialog
        fileMode: FileDialog.SaveFile
        title: "Сохранить медиа"
        nameFilters: ["All files (*)"]
        onAccepted: {
            const targetPath = rootWindow.fromFileUrl(selectedFile)
            if (targetPath.length === 0) {
                rootWindow.pendingMediaSaveUrl = ""
                rootWindow.showToast("Путь сохранения не выбран")
                return
            }
            rootWindow.callMethod("appController", "saveMediaToFile",
                                  [rootWindow.pendingMediaSaveUrl, targetPath])
            rootWindow.pendingMediaSaveUrl = ""
        }
        onRejected: rootWindow.pendingMediaSaveUrl = ""
    }

    FileDialog {
        id: exportFavoritesDialog
        fileMode: FileDialog.SaveFile
        title: "Экспорт избранного (JSON)"
        nameFilters: ["JSON files (*.json)"]
        onAccepted: {
            const pathStr = rootWindow.fromFileUrl(selectedFile)
            if (pathStr.length === 0) return
            rootWindow.persistFavoritesNow()
            const res = rootWindow.callMethod("settingsManager", "exportFavoritesToJsonFile", [pathStr])
            if (res === false) {
                rootWindow.showToast("Ошибка экспорта избранного")
            } else {
                rootWindow.showToast("Избранное экспортировано")
            }
        }
    }

    FileDialog {
        id: importFavoritesDialog
        fileMode: FileDialog.OpenFile
        title: "Импорт избранного (JSON)"
        nameFilters: ["JSON files (*.json)"]
        onAccepted: {
            const pathStr = rootWindow.fromFileUrl(selectedFile)
            if (pathStr.length === 0) return
            const res = rootWindow.callMethod("settingsManager", "importFavoritesFromJsonFile", [pathStr])
            if (res === false) {
                rootWindow.showToast("Ошибка импорта избранного")
            } else {
                rootWindow.syncBackendLists()
                rootWindow.showToast("Избранное импортировано")
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("themeManager") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("themeManager")
            ignoreUnknownSignals: true
            function onAppearanceChanged() {
                themeFlashAnim.restart()
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("rule34Client") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("rule34Client")
            ignoreUnknownSignals: true
            function onPostsLoadedModels(posts) {
                rootWindow.errorMessage = ""
                rootWindow.errorHint = ""
                rootWindow.allPosts = rootWindow.normalizePosts(posts)
                rootWindow.currentIndex = 0
                rootWindow.applyFilterAndRefresh()
                if (feedGrid) feedGrid.positionViewAtBeginning()
                if (rootWindow.viewerOpen && !rootWindow.viewerFromFavorites) {
                    if (rootWindow.filteredPosts.length > 0) {
                        rootWindow.viewerPosts = rootWindow.filteredPosts.slice()
                        rootWindow.viewerIndex = 0
                        rootWindow.viewerPost = rootWindow.viewerPosts[0]
                    } else {
                        rootWindow.closeViewer()
                    }
                }
                rootWindow.callMethod("animationController", "stopSkeleton", [])
            }
            function onRequestFailed(errorText) {
                const errStr = String(errorText || "Ошибка сети")
                rootWindow.errorMessage = errStr
                rootWindow.errorHint = rootWindow.buildNetworkHint(errStr)
                rootWindow.statusText = "Ошибка сети"
                rootWindow.callMethod("animationController", "stopSkeleton", [])
                rootWindow.updateStatusSummary()
            }
            function onPostMetaLoaded(meta) {
                if (!meta) return
                const idStr = String(meta.id || "")
                if (idStr.length > 0) {
                    rootWindow.callMethod("favoritesManager", "setPostMeta", [meta])
                    const filteredMeta = rootWindow.favoritePostsList.filter(function(p) {
                        return !p || String(p.id) !== idStr
                    })
                    filteredMeta.unshift(meta)
                    rootWindow.favoritePostsList = filteredMeta
                    rootWindow.rebuildFilteredFavorites()
                    if (rootWindow.viewerOpen && rootWindow.viewerFromFavorites) {
                        rootWindow.viewerPosts = rootWindow.buildFavoritesViewerList(rootWindow.filteredFavoritesList)
                        if (rootWindow.viewerIndex >= 0 && rootWindow.viewerIndex < rootWindow.viewerPosts.length) {
                            rootWindow.viewerPost = rootWindow.viewerPosts[rootWindow.viewerIndex]
                        }
                    }
                }
            }
            function onTagSuggestionsLoaded(suggestions) {
                rootWindow.tagSuggestions = rootWindow.normalizePosts(suggestions)
            }
            function onBusyChanged(busy) {
                rootWindow.updateStatusSummary()
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("settingsManager") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("settingsManager")
            ignoreUnknownSignals: true
            function onSearchMediaTypesChanged() { rootWindow.applyFilterAndRefresh() }
            function onSearchSortModeChanged() { rootWindow.applyFilterAndRefresh() }
            function onStorageError(message) { rootWindow.showToast(String(message || "Ошибка записи настроек")) }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("searchController") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("searchController")
            ignoreUnknownSignals: true
            function onBlacklistChanged(tags) {
                rootWindow.syncChipsFromState()
                rootWindow.applyFilterAndRefresh()
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("appController") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("appController")
            ignoreUnknownSignals: true
            function onMediaSaveDialogRequested(sourceUrl, suggestedPath) {
                rootWindow.pendingMediaSaveUrl = String(sourceUrl || "")
                mediaSaveDialog.currentFile = rootWindow.toFileUrl(suggestedPath)
                mediaSaveDialog.open()
            }
            function onMediaSaved(savedPath) {
                rootWindow.statusText = "Сохранено"
                infoPopup.dialogTitle = "Сохранено"
                infoPopup.dialogBody = "Файл сохранён:\n" + savedPath
                infoPopup.open()
            }
            function onMediaSaveFailed(reason) {
                rootWindow.statusText = "Ошибка сохранения"
                infoPopup.dialogTitle = "Ошибка сохранения"
                infoPopup.dialogBody = String(reason || "Не удалось сохранить файл")
                infoPopup.open()
            }
            function onCredentialsStorageError(reason) {
                infoPopup.dialogTitle = "Ошибка сохранения учетных данных"
                infoPopup.dialogBody = String(reason || "Учетные данные не сохранены")
                infoPopup.open()
            }
            function onHistoryChanged(history) {
                rootWindow.historyList = history || []
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("favoritesManager") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("favoritesManager")
            ignoreUnknownSignals: true
            function onFavoritesUpdated() {
                rootWindow.syncBackendLists()
            }
            function onStorageError(message) {
                rootWindow.showToast(String(message || "Ошибка файла избранного"))
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("mediaCache") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("mediaCache")
            ignoreUnknownSignals: true
            function onCacheOperationFailed(message) {
                rootWindow.showToast(String(message || "Ошибка операции с кэшем"))
            }
            function onCacheOperationFinished(success) {
                rootWindow.showToast(success ? "Кэш очищен" : "Не удалось очистить кэш")
            }
        }
    }

    Instantiator {
        active: rootWindow.resolveCtx("animationController") !== null
        model: 1
        delegate: Connections {
            target: rootWindow.resolveCtx("animationController")
            ignoreUnknownSignals: true
            function onHudHideTimeout() {
                const paused = rootWindow.viewerIsGif
                        ? rootWindow.viewerMediaPaused
                        : (rootWindow.vp && rootWindow.vp.playbackState === MediaPlayer.PausedState)
                if (rootWindow.viewerOpen && !rootWindow.viewerScreenLocked && !paused) {
                    rootWindow.hudVisible = false
                }
            }
        }
    }

    Component.onCompleted: {
        photoStage.resetPhotoTransform()
        syncBackendLists()
        syncChipsFromState()
        const sm = resolveCtx("settingsManager")
        const ac = resolveCtx("appController")
        if (sm) {
            callMethod("animationController", "setInactivityLockTimeoutMs", [Number(sm.idleLockMinutes || 0) * 60000])
            callMethod("animationController", "startInactivityLockTimer", [rootWindow.authUnlocked])
            if (ac) {
                if (ac.apiKey !== undefined) apiKeyField.text = String(ac.apiKey || "")
                if (ac.userId !== undefined) userIdField.text = String(ac.userId || "")
            }
            if (sm.startInSearchMode) {
                rootWindow.currentTab = 2
            }
            if (sm.skipWelcomeScreen !== undefined) {
                rootWindow.welcomeDismissed = Boolean(sm.skipWelcomeScreen)
            } else if (rootWindow.historyList.length === 0) {
                rootWindow.welcomeDismissed = false
            }
        }
        triggerSearch("", 0)
    }

    component BlurrableThumb: Item {
        id: bThumb
        property string source: ""
        property bool blurActive: rootWindow.blurPreviewsEnabled
        property real blurStrength: rootWindow.previewBlurStrength
        readonly property int mediaStatus: bThumb.blurActive ? sourceForEffect.status : rawThumb.status

        Image {
            id: rawThumb
            anchors.fill: parent
            source: bThumb.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            sourceSize.width: 540
            sourceSize.height: 720
            visible: !bThumb.blurActive
            opacity: status === Image.Ready ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 900; easing.type: rootWindow.easingOut } }
        }

        Image {
            id: sourceForEffect
            anchors.fill: parent
            source: bThumb.blurActive ? bThumb.source : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            sourceSize.width: 540
            sourceSize.height: 720
            visible: false
        }

        MultiEffect {
            id: thumbBlurEffect
            anchors.fill: parent
            visible: bThumb.blurActive && sourceForEffect.status === Image.Ready
            source: sourceForEffect
            blurEnabled: !rootWindow.performanceMode
                         && Boolean(rootWindow.readProp("settingsManager", "blurEnabled", true))
                         && Number(rootWindow.readProp("settingsManager", "blurRadius", 36)) > 0
            blur: Number(rootWindow.readProp("settingsManager", "blurRadius", 36)) / 64
            blurMax: Number(rootWindow.readProp("settingsManager", "blurRadius", 36))
            autoPaddingEnabled: false
        }
    }

    // ---- Reusable components ----
    component TouchButton: Rorno.SecondaryButton {
        tokens: rootWindow.designTokens
        bg: rootWindow.surfaceCol
        fg: rootWindow.textCol
    }

    component TouchField: Rorno.TextField {
        tokens: rootWindow.designTokens
        inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
    }

    component TouchSwitch: Rorno.ToggleSwitch {
        tokens: rootWindow.designTokens
    }

    component TouchSlider: Rorno.Slider {
        tokens: rootWindow.designTokens
    }

    component SettingHintLabel: Label {
        id: shLbl
        property string hintText: ""
        visible: hintText.length > 0
        text: hintText
        color: rootWindow.mutedCol
        font.family: rootWindow.fontFam
        font.pixelSize: rootWindow.uiPx(0.84, 12)
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
        Layout.leftMargin: 62
    }

    component SettingDivider: Rectangle {
        Layout.fillWidth: true
        height: 1
        color: rootWindow.strokeCol
    }

    component SectionCard: Rorno.Card {
        tokens: rootWindow.designTokens
        radius: Number(rootWindow.readProp("settingsManager", "cardRadius", DesignSystem.radiusCard))
    }

    // ---- Root ----
    Item {
        id: appRoot
        anchors.fill: parent
        focus: true

        NumberAnimation {
            id: themeFlashAnim
            target: appRoot
            property: "opacity"
            from: 0.6
            to: 1.0
            duration: 180
            easing.type: rootWindow.easingOut
        }

        Rectangle {
            anchors.fill: parent
            color: rootWindow.bgCol
            z: -1000
        }

        Keys.onPressed: function(event) {
            if (rootWindow.textEntryFocused || !rootWindow.viewerOpen || rootWindow.viewerScreenLocked) return
            const playbackKeys = rootWindow.shortcutSequence("playback", "Space; J; О; K")
            const matchesPlayback = Boolean(rootWindow.callMethod(
                "hotkeysManager", "matchesPlaybackKey",
                [event.key, event.modifiers, event.text, playbackKeys]))
            if (!matchesPlayback) return
            event.accepted = true
            if (!event.isAutoRepeat) rootWindow.toggleViewerPlayback()
        }

        Keys.onReleased: function(event) {
            if (event.key === Qt.Key_Escape) {
                event.accepted = true
                if (!rootWindow.handleBack()) Qt.quit()
            }
        }

        Rorno.LocalAuthView {
            id: localAuthView
            anchors.fill: parent
            z: 150
            visible: !rootWindow.authUnlocked
            enabled: visible
            pinVerifier: function(candidate) {
                return Boolean(rootWindow.callMethod("settingsManager", "verifyAppPin", [candidate]))
            }
            bgCol: rootWindow.bgCol
            surfaceCol: rootWindow.surfaceCol
            textCol: rootWindow.textCol
            mutedCol: rootWindow.mutedCol
            accentCol: rootWindow.accentCol
            fontFam: rootWindow.fontFam
            onAuthenticated: function() {
                rootWindow.authUnlocked = true
                rootWindow.syncBackendLists()
                rootWindow.showToast("Доступ открыт")
                appRoot.forceActiveFocus()
            }
        }

        Loader {
            id: welcomeLoader
            anchors.fill: parent
            z: 100
            active: rootWindow.authUnlocked && !rootWindow.welcomeDismissed
            sourceComponent: Component {
                Rorno.WelcomeView {
                    bgCol: rootWindow.bgCol
                    surfaceCol: rootWindow.surfaceCol
                    textCol: rootWindow.textCol
                    mutedCol: rootWindow.mutedCol
                    accentCol: rootWindow.accentCol
                    fontFam: rootWindow.fontFam

                    onOpenFeedRequested: {
                        rootWindow.welcomeDismissed = true
                        rootWindow.currentTab = 0
                        appRoot.forceActiveFocus()
                    }
                    onSkipForeverRequested: {
                        const sm = rootWindow.resolveCtx("settingsManager")
                        if (sm) sm.skipWelcomeScreen = true
                        rootWindow.welcomeDismissed = true
                        rootWindow.currentTab = 0
                        appRoot.forceActiveFocus()
                    }
                }
            }
        }

        Popup {
            id: settingsPopover
            parent: Overlay.overlay
            x: Math.max(12, rootWindow.width - width - 24)
            y: 76
            width: Math.min(360, rootWindow.width - 24)
            padding: 16
            modal: false
            focus: true
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            background: Rectangle {
                radius: 18
                color: rootWindow.surfaceCol
                border.width: 1
                border.color: rootWindow.strokeCol
            }
            enter: Transition {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: rootWindow.animNormal; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 0.96; to: 1.0; duration: rootWindow.animNormal; easing.type: Easing.OutCubic }
            }
            exit: Transition {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: rootWindow.animFast; easing.type: Easing.OutCubic }
            }
            contentItem: ColumnLayout {
                spacing: 10
                Label {
                    text: "Быстрые настройки"
                    color: rootWindow.textCol
                    font.family: rootWindow.fontFam
                    font.pixelSize: 17
                    font.bold: true
                }
                ComboBox {
                    id: popoverTheme
                    Layout.fillWidth: true
                    model: ["Rorno", "AMOLED", "Light", "System"]
                    currentIndex: Math.max(0, model.indexOf(rootWindow.currentTheme))
                    onActivated: function(index) {
                        const sm = rootWindow.resolveCtx("settingsManager")
                        if (sm) sm.setThemeAndDark(currentText, currentText !== "Light")
                    }
                }
                Label {
                    text: "Прозрачность панелей: " + Math.round(rootWindow.panelOpacity * 100) + "%"
                    color: rootWindow.textCol
                    font.family: rootWindow.fontFam
                    Layout.fillWidth: true
                }
                TouchSlider {
                    Layout.fillWidth: true
                    from: 0.4
                    to: 1.0
                    stepSize: 0.02
                    value: rootWindow.panelOpacity
                    onMoved: function() {
                        const sm = rootWindow.resolveCtx("settingsManager")
                        if (sm) sm.panelOpacity = value
                    }
                }
                Label {
                    text: "Радиус блюра: " + Number(rootWindow.readProp("settingsManager", "blurRadius", 36))
                    color: rootWindow.textCol
                    font.family: rootWindow.fontFam
                    Layout.fillWidth: true
                }
                TouchSlider {
                    Layout.fillWidth: true
                    from: 0
                    to: 64
                    stepSize: 1
                    value: Number(rootWindow.readProp("settingsManager", "blurRadius", 36))
                    onMoved: function() {
                        const sm = rootWindow.resolveCtx("settingsManager")
                        if (sm) sm.blurRadius = Math.round(value)
                    }
                }
                TouchSwitch {
                    text: "Снижение анимаций / Производительность"
                    Layout.fillWidth: true
                    checked: rootWindow.performanceMode
                    onToggled: function() {
                        const sm = rootWindow.resolveCtx("settingsManager")
                        if (sm) sm.reduceMotion = checked
                    }
                }
                TouchButton {
                    text: "Развёрнутые настройки"
                    Layout.fillWidth: true
                    bg: rootWindow.accentCol
                    fg: "#FFFFFF"
                    onClicked: function() {
                        settingsPopover.close()
                        rootWindow.currentTab = 3
                    }
                }
            }
        }

        Popup {
            id: commandPalette
            parent: Overlay.overlay
            anchors.centerIn: Overlay.overlay
            width: Math.min(560, rootWindow.width - 32)
            height: Math.min(520, rootWindow.height - 48)
            padding: 14
            modal: true
            focus: true
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            onOpened: function() {
                Qt.callLater(function() { commandSearchField.forceActiveFocus() })
            }
            onClosed: function() { appRoot.forceActiveFocus() }

            background: Rectangle {
                radius: 18
                color: rootWindow.surfaceCol
                border.width: 1
                border.color: rootWindow.strokeCol
            }
            enter: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: rootWindow.animNormal; easing.type: Easing.OutCubic }
                    NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: rootWindow.animNormal; easing.type: Easing.OutCubic }
                }
            }
            exit: Transition {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: rootWindow.animFast; easing.type: Easing.InCubic }
            }

            contentItem: ColumnLayout {
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Label {
                            text: "Команды"
                            color: rootWindow.textCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(1.2, 18)
                            font.bold: true
                        }
                        Label {
                            text: "Страницы, настройки и быстрые действия"
                            color: rootWindow.mutedCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(0.78, 11)
                        }
                    }

                    Rectangle {
                        implicitWidth: 62
                        implicitHeight: 26
                        radius: 8
                        color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.12)
                        border.width: 1
                        border.color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.34)
                        Label {
                            anchors.centerIn: parent
                            text: "CTRL K"
                            color: rootWindow.accentCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(0.72, 10)
                            font.bold: true
                        }
                    }
                }

                TouchField {
                    id: commandSearchField
                    Layout.fillWidth: true
                    placeholderText: "Найти команду или настройку…"
                    text: rootWindow.commandQuery
                    onTextChanged: {
                        rootWindow.commandQuery = text
                        commandList.currentIndex = 0
                    }
                    Keys.onPressed: function(event) {
                        if (event.key === Qt.Key_Down) {
                            commandList.currentIndex = Math.min(commandList.count - 1, commandList.currentIndex + 1)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Up) {
                            commandList.currentIndex = Math.max(0, commandList.currentIndex - 1)
                            event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            if (commandList.count > 0 && commandList.currentIndex >= 0) {
                                const command = commandList.model[commandList.currentIndex]
                                if (command) rootWindow.runCommand(command.id)
                            }
                            event.accepted = true
                        }
                    }
                }

                ListView {
                    id: commandList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 4
                    model: rootWindow.matchingCommands(rootWindow.commandQuery)
                    currentIndex: count > 0 ? 0 : -1
                    highlightFollowsCurrentItem: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    onCurrentIndexChanged: {
                        if (currentIndex >= 0 && currentIndex < count)
                            positionViewAtIndex(currentIndex, ListView.Contain)
                    }

                    delegate: ItemDelegate {
                        id: commandDelegate
                        required property var modelData
                        required property int index
                        width: commandList.width
                        height: 58
                        highlighted: ListView.isCurrentItem
                        background: Rectangle {
                            radius: 11
                            color: commandDelegate.highlighted
                                   ? Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.16)
                                   : (commandDelegate.hovered ? rootWindow.pillBgCol : "transparent")
                            border.width: commandDelegate.highlighted ? 1 : 0
                            border.color: rootWindow.accentCol
                            Behavior on color { ColorAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }
                        }
                        contentItem: ColumnLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 1
                            Label {
                                text: commandDelegate.modelData.title
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.94, 14)
                                font.bold: true
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                            Label {
                                text: commandDelegate.modelData.description
                                color: rootWindow.mutedCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.78, 11)
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        onHoveredChanged: function() {
                            if (hovered) commandList.currentIndex = index
                        }
                        onClicked: rootWindow.runCommand(commandDelegate.modelData.id)
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: commandList.count === 0
                        text: "Команды не найдены"
                        color: rootWindow.mutedCol
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.92, 13)
                    }
                }

                Label {
                    text: "↑ ↓ выбор    Enter запуск    Esc закрыть"
                    color: rootWindow.mutedCol
                    font.family: rootWindow.fontFam
                    font.pixelSize: rootWindow.uiPx(0.76, 11)
                    Layout.fillWidth: true
                }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 16
            anchors.bottomMargin: 16
            anchors.leftMargin: rootWindow.sidebarWidth + 32
            anchors.rightMargin: 16
            spacing: rootWindow.isLandscape ? 10 : 12
            visible: rootWindow.authUnlocked && !rootWindow.viewerOpen

            // ---- Compact app and window controls ----
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: rootWindow.designTokens.radiusCard
                color: rootWindow.secondaryBgCol
                border.width: 1
                border.color: rootWindow.strokeCol

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 10
                    spacing: 8

                    Label {
                        text: rootWindow.activePageTitle
                        color: rootWindow.textCol
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(1.16, 17)
                        font.bold: true
                        Layout.preferredWidth: 136
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }

                    Rectangle {
                        visible: !Boolean(rootWindow.readProp("settingsManager", "hideStatusLabel", false))
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        radius: rootWindow.designTokens.radiusControl
                        color: rootWindow.pillBgCol

                        Label {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            text: rootWindow.statusText
                            color: rootWindow.mutedCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(0.86, 12)
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Item {
                        visible: Boolean(rootWindow.readProp("settingsManager", "hideStatusLabel", false))
                        Layout.fillWidth: true
                    }

                    Rorno.IconButton {
                        tokens: rootWindow.designTokens
                        iconName: "gear"
                        tooltipText: "Быстрые настройки"
                        accessibleLabel: tooltipText
                        bg: rootWindow.pillBgCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: settingsPopover.open()
                    }

                    Rorno.IconButton {
                        tokens: rootWindow.designTokens
                        iconName: "help"
                        tooltipText: "Справка и управление"
                        accessibleLabel: tooltipText
                        bg: rootWindow.pillBgCol
                        iconColor: rootWindow.accentCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: {
                            const helpTxt = String(rootWindow.callMethod("hotkeysManager", "helpSectionText", []) || "")
                            const cachePath = String(rootWindow.readProp("appController", "cacheRootPath", ""))
                            const dlPath = String(rootWindow.readProp("appController", "downloadsPath", ""))
                            infoPopup.dialogTitle = "Справка и управление"
                            infoPopup.dialogBody = helpTxt
                                    + "\n\nКэш: " + cachePath
                                    + "\nЗагрузки: " + dlPath
                            infoPopup.open()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 24
                        color: rootWindow.strokeCol
                    }

                    Rorno.IconButton {
                        tokens: rootWindow.designTokens
                        iconName: "minimize"
                        tooltipText: "Свернуть"
                        accessibleLabel: tooltipText
                        bg: rootWindow.pillBgCol
                        iconColor: rootWindow.mutedCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: rootWindow.visibility = Window.Minimized
                    }

                    Rorno.IconButton {
                        tokens: rootWindow.designTokens
                        iconName: rootWindow.visibility === Window.Windowed ? "maximize" : "restore"
                        tooltipText: rootWindow.visibility === Window.Windowed ? "Развернуть" : "Восстановить"
                        accessibleLabel: tooltipText
                        bg: rootWindow.pillBgCol
                        iconColor: rootWindow.mutedCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: rootWindow.visibility = rootWindow.visibility === Window.Windowed
                            ? Window.Maximized : Window.Windowed
                    }

                    Rorno.IconButton {
                        tokens: rootWindow.designTokens
                        iconName: rootWindow.visibility === Window.FullScreen ? "restore" : "fullscreen"
                        tooltipText: rootWindow.visibility === Window.FullScreen ? "Оконный режим" : "Полный экран"
                        accessibleLabel: tooltipText
                        bg: rootWindow.pillBgCol
                        iconColor: rootWindow.mutedCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: rootWindow.visibility = rootWindow.visibility === Window.FullScreen
                            ? Window.Windowed : Window.FullScreen
                    }

                    Rorno.IconButton {
                        id: closeWindowButton
                        tokens: rootWindow.designTokens
                        iconName: "close"
                        tooltipText: "Закрыть Rorno"
                        accessibleLabel: tooltipText
                        bg: hovered ? Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                             rootWindow.accentCol.b, 0.20) : rootWindow.pillBgCol
                        iconColor: hovered ? rootWindow.accentCol : rootWindow.mutedCol
                        implicitWidth: 40
                        implicitHeight: 40
                        onClicked: rootWindow.close()
                    }
                }
            }

            StackLayout {
                id: mainStack
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: rootWindow.currentTab
                scale: 1.0

                // ===== 0. Feed =====
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rorno.SearchField {
                                id: quickSearchField
                                tokens: rootWindow.designTokens
                                placeholderText: "Теги через пробел, _ для слов, - исключить"
                                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                                text: rootWindow.activeTags
                                Layout.fillWidth: true
                                EnterKey.type: Qt.EnterKeySearch
                                onAccepted: {
                                    appRoot.forceActiveFocus()
                                    rootWindow.triggerSearch(text, 0)
                                }
                            }

                            TouchButton {
                                text: "Найти"
                                bg: rootWindow.accentCol
                                fg: "#FFFFFF"
                                bold: true
                                implicitWidth: 92
                                onClicked: {
                                    appRoot.forceActiveFocus()
                                    rootWindow.triggerSearch(quickSearchField.text, 0)
                                }
                            }
                        }

                        Item {
                            id: feedArea
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property bool fabVisible: true
                            readonly property bool isRefreshing: Boolean(rootWindow.readProp("rule34Client", "busy", false))

                            GridView {
                                id: feedGrid
                                anchors.fill: parent
                                clip: true
                                flickDeceleration: 1200
                                maximumFlickVelocity: 2400
                                readonly property int cols: Math.max(2, Math.floor(width / 280))
                                readonly property real gap: Number(rootWindow.readProp("settingsManager", "gridSpacing", 12))
                                readonly property real safeGridWidth: width > 0 ? width : Math.max(120, rootWindow.width - 24)
                                cellWidth: Math.max(120, Math.floor((safeGridWidth + gap) / cols))
                                cellHeight: Math.round((cellWidth - gap) * 1.28) + gap
                                currentIndex: rootWindow.currentIndex
                                model: rootWindow.filteredPosts
                                boundsBehavior: Flickable.DragAndOvershootBounds
                                ScrollBar.vertical: ScrollBar {
                                    id: feedScrollBar
                                    policy: ScrollBar.AsNeeded
                                    interactive: true
                                    hoverEnabled: true
                                    width: 12
                                    background: Rectangle { radius: 6; color: Qt.rgba(rootWindow.textCol.r, rootWindow.textCol.g, rootWindow.textCol.b, 0.08) }
                                    contentItem: Rectangle {
                                        implicitWidth: 6
                                        radius: 3
                                        color: feedScrollBar.pressed || feedScrollBar.hovered ? rootWindow.accentCol : rootWindow.mutedCol
                                        opacity: feedScrollBar.active ? 0.95 : 0.55
                                        Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }
                                    }
                                }

                                property real pullStartY: 0
                                property bool pullTriggered: false
                                readonly property bool pullReady: (contentY < -75 && pullStartY <= 5) || feedArea.isRefreshing

                                onFlickStarted: {
                                    pullStartY = contentY
                                    pullTriggered = false
                                }

                                onDraggingChanged: {
                                    if (dragging && contentY <= 5) {
                                        pullStartY = contentY
                                    }
                                    if (!dragging && !pullTriggered && contentY < -75 && pullStartY <= 5) {
                                        pullTriggered = true
                                        rootWindow.triggerSearch(rootWindow.activeTags, 0)
                                    }
                                }

                                onContentYChanged: {
                                    if (contentY >= -2 && pullTriggered && !feedArea.isRefreshing) {
                                        pullTriggered = false
                                    }
                                    if (contentY > 120 && !dragging) {
                                        feedArea.fabVisible = false
                                    } else if (contentY <= 60) {
                                        feedArea.fabVisible = true
                                    }
                                }

                                onMovementEnded: {
                                    if (!pullTriggered && contentY < -75 && pullStartY <= 5) {
                                        pullTriggered = true
                                        rootWindow.triggerSearch(rootWindow.activeTags, 0)
                                    }
                                    feedArea.fabVisible = true
                                }

                                onCurrentIndexChanged: {
                                    if (currentIndex >= 0
                                            && currentIndex !== rootWindow.currentIndex
                                            && currentIndex < rootWindow.filteredPosts.length) {
                                        rootWindow.currentIndex = currentIndex
                                        rootWindow.updateStatusSummary()
                                    }
                                }

                                delegate: Item {
                                    id: cardCell
                                    required property var modelData
                                    required property int index
                                    width: feedGrid.cellWidth
                                    readonly property real ratio: {
                                        if (!rootWindow.staggeredMode || !cardCell.modelData) return 1.28
                                        const w = Number(cardCell.modelData.width)
                                        const h = Number(cardCell.modelData.height)
                                        if (isFinite(w) && isFinite(h) && w > 0 && h > 0) {
                                            return Math.max(0.75, Math.min(1.75, h / w))
                                        }
                                        return 1.28
                                    }
                                    height: rootWindow.staggeredMode
                                            ? (Math.round((width - feedGrid.gap) * ratio) + feedGrid.gap)
                                            : feedGrid.cellHeight

                                    readonly property bool isCurrent: rootWindow.currentIndex === cardCell.index
                                    readonly property bool isFav: cardCell.modelData
                                        ? rootWindow.isFavoriteId(cardCell.modelData.id)
                                        : false
                                    property bool cardPressed: false

                                    Rectangle {
                                        id: cardBox
                                        property bool hovered: false
                                        anchors.fill: parent
                                        anchors.rightMargin: feedGrid.gap
                                        anchors.bottomMargin: feedGrid.gap
                                        radius: Number(rootWindow.readProp("settingsManager", "cardRadius", 16))
                                        color: rootWindow.surfaceCol
                                        clip: true

                                        HoverHandler {
                                            onHoveredChanged: function() { cardBox.hovered = hovered }
                                        }

                                        TapHandler {
                                            acceptedButtons: Qt.RightButton
                                            onTapped: function() { cardContextMenu.popup() }
                                        }

                                        Menu {
                                            id: cardContextMenu
                                            MenuItem {
                                                text: cardCell.isFav ? "Убрать из избранного" : "В избранное"
                                                onTriggered: function() { rootWindow.togglePostFavorite(cardCell.modelData) }
                                            }
                                            MenuItem {
                                                text: "Скачать"
                                                onTriggered: function() {
                                                    if (cardCell.modelData) {
                                                        rootWindow.callMethod("appController", "saveMediaToDownloads",
                                                                             [cardCell.modelData.fileUrl || cardCell.modelData.previewUrl,
                                                                              String(cardCell.modelData.id || "")])
                                                    }
                                                }
                                            }
                                            MenuItem {
                                                text: "Открыть"
                                                onTriggered: function() { rootWindow.openViewerFromFeed(cardCell.index) }
                                            }
                                        }
                                        border.width: cardCell.isCurrent ? 2 : 1
                                        border.color: cardCell.isCurrent
                                                      ? rootWindow.accentCol
                                                      : rootWindow.strokeCol
                                        opacity: 0.0
                                        scale: cardCell.cardPressed ? 0.96 : (cardBox.hovered ? 1.015 : 1.0)

                                        Behavior on scale {
                                            NumberAnimation {
                                                duration: cardCell.cardPressed ? 90 : rootWindow.animFast
                                                easing.type: Easing.OutQuad
                                            }
                                        }

                                        ParallelAnimation {
                                            id: cardAppearAnim
                                            running: true
                                            PauseAnimation { duration: Math.min(cardCell.index, 12) * 30 }
                                            NumberAnimation {
                                                target: cardBox
                                                property: "opacity"
                                                from: 0.0
                                                to: 1.0
                                                duration: 220
                                                easing.type: rootWindow.easingOut
                                            }
                                            NumberAnimation {
                                                target: cardBox
                                                property: "scale"
                                                from: 0.94
                                                to: 1.0
                                                duration: 220
                                                easing.type: rootWindow.easingOut
                                            }
                                        }

                                        Rectangle {
                                            id: skeletonPulse
                                            anchors.fill: parent
                                            color: Qt.rgba(rootWindow.textCol.r, rootWindow.textCol.g, rootWindow.textCol.b, 0.08)
                                            visible: thumbImg.mediaStatus !== Image.Ready
                                            opacity: 0.65

                                            SequentialAnimation on opacity {
                                                loops: Animation.Infinite
                                                running: skeletonPulse.visible
                                                NumberAnimation { from: 0.52; to: 0.85; duration: 900; easing.type: rootWindow.easingInOut }
                                                NumberAnimation { from: 0.85; to: 0.52; duration: 900; easing.type: rootWindow.easingInOut }
                                            }
                                        }

                                        BlurrableThumb {
                                            id: thumbImg
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.top: parent.top
                                            height: Math.max(1, parent.height - 78)
                                            source: {
                                                if (!cardCell.modelData) return ""
                                                const rawUrl = cardCell.modelData.previewUrl || cardCell.modelData.fileUrl || ""
                                                return rootWindow.mediaSourceForUrl(rawUrl)
                                            }
                                        }

                                        Rectangle {
                                            id: vidBadge
                                            visible: cardCell.modelData ? Boolean(cardCell.modelData.isVideo) : false
                                            anchors.top: parent.top
                                            anchors.left: parent.left
                                            anchors.margins: 8
                                            radius: 10
                                            color: "#E6FF7900"
                                            width: vidRow.implicitWidth + 14
                                            height: 28

                                            RowLayout {
                                                id: vidRow
                                                anchors.centerIn: parent
                                                spacing: 4

                                                Rorno.VectorIcon {
                                                    kind: "play"
                                                    iconColor: "#FFFFFF"
                                                    Layout.preferredWidth: 12
                                                    Layout.preferredHeight: 12
                                                }

                                                Label {
                                                    text: "ВИДЕО"
                                                    color: "#FFFFFF"
                                                    font.family: rootWindow.fontFam
                                                    font.pixelSize: rootWindow.uiPx(0.8, 12)
                                                    font.bold: true
                                                }
                                            }
                                        }

                                        TouchButton {
                                            id: cardDownloadBtn
                                            visible: cardBox.hovered
                                            anchors.top: parent.top
                                            anchors.right: parent.right
                                            anchors.topMargin: 56
                                            anchors.rightMargin: 4
                                            implicitWidth: 42
                                            implicitHeight: 42
                                            radiusSize: 21
                                            text: "↓"
                                            bg: "#99000000"
                                            fg: "#FFFFFF"
                                            Accessible.name: "Скачать пост"
                                            onClicked: {
                                                if (cardCell.modelData) {
                                                    rootWindow.callMethod("appController", "saveMediaToDownloads",
                                                                         [cardCell.modelData.fileUrl || cardCell.modelData.previewUrl,
                                                                          String(cardCell.modelData.id || "")])
                                                }
                                            }
                                        }

                                        TouchButton {
                                            id: cardFavBtn
                                            anchors.top: parent.top
                                            anchors.right: parent.right
                                            anchors.margins: 4
                                            implicitWidth: 48
                                            implicitHeight: 48
                                            radiusSize: 24
                                            bg: cardCell.isFav ? "#E6FF7900" : "#99000000"
                                            fg: "#FFFFFF"
                                            Accessible.name: cardCell.isFav
                                                             ? "Убрать из избранного"
                                                             : "Добавить в избранное"

                                            SequentialAnimation {
                                                id: favPopAnim
                                                NumberAnimation { target: cardFavBtn; property: "scale"; from: 1.0; to: 1.35; duration: 130; easing.type: Easing.OutBack }
                                                NumberAnimation { target: cardFavBtn; property: "scale"; from: 1.35; to: 1.0; duration: 130; easing.type: Easing.OutBack }
                                            }

                                            contentItem: VectorIcon {
                                                anchors.centerIn: parent
                                                kind: "heart"
                                                iconColor: cardCell.isFav ? "#FFFFFF" : rootWindow.textCol
                                                width: 20
                                                height: 20
                                            }

                                            onClicked: {
                                                rootWindow.currentIndex = cardCell.index
                                                rootWindow.updateStatusSummary()
                                                if (cardCell.modelData) {
                                                    const willBeFav = !cardCell.isFav
                                                    rootWindow.togglePostFavorite(cardCell.modelData)
                                                    if (willBeFav) favPopAnim.restart()
                                                }
                                            }
                                        }

                                        Rectangle {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.bottom: parent.bottom
                                            height: 78
                                            color: rootWindow.surfacePalette
                                            border.color: rootWindow.strokeCol
                                            border.width: 0

                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 12
                                                anchors.topMargin: 8
                                                anchors.bottomMargin: 8
                                                spacing: 3

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    Label {
                                                        text: cardCell.modelData && cardCell.modelData.id
                                                              ? "POST " + String(cardCell.modelData.id)
                                                              : "МЕДИАФАЙЛ"
                                                        color: rootWindow.textCol
                                                        font.family: rootWindow.fontFam
                                                        font.pixelSize: rootWindow.uiPx(0.84, 12)
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                        Layout.fillWidth: true
                                                    }
                                                    Label {
                                                        visible: cardCell.modelData && Number(cardCell.modelData.score) !== 0
                                                        text: cardCell.modelData ? "★ " + String(cardCell.modelData.score) : ""
                                                        color: rootWindow.accentCol
                                                        font.family: rootWindow.fontFam
                                                        font.pixelSize: rootWindow.uiPx(0.8, 11)
                                                        font.bold: true
                                                    }
                                                }

                                                Label {
                                                    Layout.fillWidth: true
                                                    text: {
                                                        if (!cardCell.modelData) return ""
                                                        const fmt = rootWindow.callMethod("textWindow", "formatPostTags", [cardCell.modelData.tags])
                                                        return (fmt !== undefined && fmt !== null)
                                                                ? String(fmt)
                                                                : String(cardCell.modelData.tags || "")
                                                    }
                                                    color: rootWindow.mutedCol
                                                    font.family: rootWindow.fontFam
                                                    font.pixelSize: rootWindow.uiPx(0.78, 11)
                                                    elide: Text.ElideRight
                                                    maximumLineCount: 1
                                                }
                                            }
                                        }

                                        TapHandler {
                                            onPressedChanged: {
                                                cardCell.cardPressed = pressed
                                            }
                                            onTapped: {
                                                rootWindow.openViewerFromFeed(cardCell.index)
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                id: ptrDrop
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: 12
                                width: 44
                                height: 44
                                radius: 22
                                color: rootWindow.surfaceCol
                                border.width: 2
                                border.color: rootWindow.accentCol
                                opacity: (feedGrid.contentY < -20 || feedArea.isRefreshing) ? 1.0 : 0.0
                                scale: feedGrid.pullReady ? 1.0 : (0.65 + 0.35 * Math.min(1.0, Math.max(0.0, -feedGrid.contentY / 75.0)))

                                Behavior on opacity { NumberAnimation { duration: 150; easing.type: rootWindow.easingOut } }
                                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

                                Rorno.VectorIcon {
                                    id: ptrIcon
                                    anchors.centerIn: parent
                                    kind: "refresh"
                                    iconColor: rootWindow.accentCol
                                    width: 22
                                    height: 22

                                    RotationAnimator on rotation {
                                        from: 0
                                        to: 360
                                        duration: 850
                                        loops: Animation.Infinite
                                        running: feedArea.isRefreshing || feedGrid.pullReady
                                    }
                                }
                            }

                            SectionCard {
                                cardIndex: 0
                                anchors.centerIn: parent
                                width: Math.min(parent.width - 24, 380)
                                visible: rootWindow.errorMessage.length > 0
                                         && !Boolean(rootWindow.readProp("rule34Client", "busy", false))

                                Label {
                                    text: "Ошибка загрузки"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.12, 17)
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                Label {
                                    text: rootWindow.errorMessage
                                    color: "#FB7185"
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.95, 14)
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                Label {
                                    visible: rootWindow.errorHint.length > 0
                                    text: rootWindow.errorHint
                                    color: rootWindow.mutedCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.88, 13)
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                TouchButton {
                                    text: "Повторить"
                                    bg: rootWindow.accentCol
                                    fg: "#FFFFFF"
                                    bold: true
                                    Layout.fillWidth: true
                                    onClicked: rootWindow.triggerSearch(rootWindow.activeTags, rootWindow.currentPage)
                                }
                            }

                            SectionCard {
                                cardIndex: 0
                                anchors.centerIn: parent
                                width: Math.min(parent.width - 24, 380)
                                visible: rootWindow.filteredPosts.length === 0
                                         && rootWindow.errorMessage.length === 0
                                         && !Boolean(rootWindow.readProp("rule34Client", "busy", false))

                                Rectangle {
                                    Layout.alignment: Qt.AlignHCenter
                                    width: 54
                                    height: 54
                                    radius: 16
                                    color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.16)

                                    Rorno.VectorIcon {
                                        anchors.centerIn: parent
                                        kind: "search"
                                        iconColor: rootWindow.accentCol
                                        width: 26
                                        height: 26
                                    }
                                }

                                Label {
                                    text: "Ничего не найдено"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.12, 17)
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                Label {
                                    text: "Попробуйте другие теги или сбросьте фильтры и чёрный список."
                                    color: rootWindow.mutedCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.92, 14)
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                TouchButton {
                                    text: "Сбросить фильтры"
                                    bg: rootWindow.accentCol
                                    fg: "#FFFFFF"
                                    bold: true
                                    Layout.fillWidth: true
                                    onClicked: rootWindow.resetAllFilters()
                                }
                            }

                            Item {
                                id: fabContainer
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 8
                                width: fabBox.width + 12
                                height: fabBox.height + 12
                                opacity: feedArea.fabVisible ? 1.0 : 0.0
                                transform: Translate {
                                    id: fabTranslate
                                    y: feedArea.fabVisible ? 0 : 80
                                    Behavior on y { NumberAnimation { duration: 220; easing.type: rootWindow.easingOut } }
                                }
                                Behavior on opacity { NumberAnimation { duration: 220; easing.type: rootWindow.easingOut } }

                                Canvas {
                                    id: busyRing
                                    anchors.fill: parent
                                    visible: Boolean(rootWindow.readProp("rule34Client", "busy", false))
                                    onPaint: {
                                        const ctx = getContext("2d")
                                        ctx.clearRect(0, 0, width, height)
                                        ctx.lineWidth = 3
                                        ctx.strokeStyle = rootWindow.accentCol
                                        ctx.lineCap = "round"
                                        ctx.beginPath()
                                        ctx.arc(width / 2, height / 2, Math.min(width, height) / 2 - 3, 0, Math.PI * 1.35)
                                        ctx.stroke()
                                    }
                                    RotationAnimator on rotation {
                                        from: 0
                                        to: 360
                                        duration: 1200
                                        loops: Animation.Infinite
                                        running: busyRing.visible
                                    }
                                }

                                Rectangle {
                                    id: fabBox
                                    anchors.centerIn: parent
                                    radius: 26
                                    color: Qt.rgba(rootWindow.surfaceCol.r, rootWindow.surfaceCol.g, rootWindow.surfaceCol.b, 0.96)
                                    border.width: 1
                                    border.color: rootWindow.strokeCol
                                    width: fabRow.implicitWidth + 14
                                    height: 56

                                    RowLayout {
                                        id: fabRow
                                        anchors.centerIn: parent
                                        spacing: 6

                                        TouchButton {
                                            id: prevPageBtn
                                            bold: true
                                            radiusSize: 22
                                            implicitWidth: 48
                                            implicitHeight: 48
                                            bg: rootWindow.pillBgCol
                                            enabled: rootWindow.currentPage > 0
                                                     && !Boolean(rootWindow.readProp("rule34Client", "busy", false))
                                            Accessible.name: "Предыдущая страница"
                                            contentItem: VectorIcon {
                                                anchors.centerIn: parent
                                                kind: "prev"
                                                iconColor: prevPageBtn.enabled ? rootWindow.textCol : rootWindow.mutedCol
                                                width: 20
                                                height: 20
                                            }
                                            onClicked: {
                                                pageStepPop.restart()
                                                rootWindow.triggerSearch(rootWindow.activeTags, rootWindow.currentPage - 1)
                                            }
                                        }

                                        Label {
                                            id: pageNumLabel
                                            text: "Стр. " + (rootWindow.currentPage + 1)
                                            color: rootWindow.textCol
                                            font.family: rootWindow.fontFam
                                            font.pixelSize: rootWindow.uiPx(0.95, 14)
                                            font.bold: true
                                            leftPadding: 6
                                            rightPadding: 6

                                            SequentialAnimation {
                                                id: pageNumAnim
                                                NumberAnimation { target: pageNumLabel; property: "opacity"; from: 1.0; to: 0.4; duration: 100; easing.type: rootWindow.easingInOut }
                                                NumberAnimation { target: pageNumLabel; property: "opacity"; from: 0.4; to: 1.0; duration: 100; easing.type: rootWindow.easingInOut }
                                            }
                                            SequentialAnimation {
                                                id: pageScaleAnim
                                                NumberAnimation { target: pageNumLabel; property: "scale"; from: 1.0; to: 1.06; duration: 100; easing.type: rootWindow.easingOut }
                                                NumberAnimation { target: pageNumLabel; property: "scale"; from: 1.06; to: 1.0; duration: 100; easing.type: rootWindow.easingOut }
                                            }
                                        }

                                        Connections {
                                            target: rootWindow
                                            function onCurrentPageChanged() {
                                                pageNumAnim.restart()
                                                pageScaleAnim.restart()
                                            }
                                        }

                                        SequentialAnimation {
                                            id: pageStepPop
                                            NumberAnimation { target: fabBox; property: "scale"; from: 1.0; to: 0.92; duration: 70; easing.type: Easing.OutQuad }
                                            NumberAnimation { target: fabBox; property: "scale"; from: 0.92; to: 1.0; duration: 70; easing.type: Easing.OutQuad }
                                        }

                                        TouchButton {
                                            id: nextPageBtn
                                            bold: true
                                            radiusSize: 22
                                            implicitWidth: 48
                                            implicitHeight: 48
                                            bg: rootWindow.accentCol
                                            fg: "#FFFFFF"
                                            enabled: !Boolean(rootWindow.readProp("rule34Client", "busy", false))
                                            Accessible.name: "Следующая страница"
                                            contentItem: VectorIcon {
                                                anchors.centerIn: parent
                                                kind: "next"
                                                iconColor: "#FFFFFF"
                                                width: 20
                                                height: 20
                                            }
                                            onClicked: {
                                                pageStepPop.restart()
                                                rootWindow.triggerSearch(rootWindow.activeTags, rootWindow.currentPage + 1)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ===== 1. Favorites =====
                ColumnLayout {
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Label {
                            text: "Избранное"
                            color: rootWindow.textCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(1.25, 19)
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            id: favBadge
                            radius: 12
                            color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.18)
                            Layout.preferredWidth: favCountLbl.implicitWidth + 18
                            Layout.preferredHeight: 30

                            SequentialAnimation {
                                id: favBadgeBounce
                                NumberAnimation { target: favBadge; property: "scale"; from: 1.0; to: 1.2; duration: 130; easing.type: Easing.OutBack }
                                NumberAnimation { target: favBadge; property: "scale"; from: 1.2; to: 1.0; duration: 130; easing.type: Easing.OutBack }
                            }

                            Label {
                                id: favCountLbl
                                anchors.centerIn: parent
                                text: rootWindow.filteredFavoritesList.length + "/" + rootWindow.favoritesList.length
                                color: rootWindow.accentCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.92, 13)
                                font.bold: true
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { title: "Все", mode: 0 },
                                { title: "Фото", mode: 1 },
                                { title: "Видео", mode: 2 }
                            ]
                            delegate: TouchButton {
                                id: favFilterBtn
                                required property var modelData
                                readonly property bool activeMode: rootWindow.favMediaFilter === favFilterBtn.modelData.mode
                                Layout.fillWidth: true
                                implicitHeight: 40
                                radiusSize: 12
                                fontScale: 0.9
                                minPx: 13
                                bold: activeMode
                                text: favFilterBtn.modelData.title
                                bg: activeMode ? rootWindow.accentCol : rootWindow.pillBgCol
                                fg: activeMode ? "#FFFFFF" : rootWindow.textCol
                                onClicked: {
                                    rootWindow.favMediaFilter = favFilterBtn.modelData.mode
                                    rootWindow.rebuildFilteredFavorites()
                                }
                            }
                        }
                    }

                    TouchField {
                        id: favSearchField
                        Layout.fillWidth: true
                        implicitHeight: 46
                        placeholderText: "Фильтр по тегам или #id в избранном..."
                        text: rootWindow.favTagFilter
                        onTextChanged: {
                            rootWindow.favTagFilter = text
                            rootWindow.rebuildFilteredFavorites()
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        GridView {
                            id: favGrid
                            anchors.fill: parent
                            clip: true
                            flickDeceleration: 1200
                            maximumFlickVelocity: 2400
                            readonly property int cols: Math.max(2, Math.floor(width / 280))
                            readonly property real gap: Number(rootWindow.readProp("settingsManager", "gridSpacing", 12))
                            readonly property real safeWidth: width > 0 ? width : Math.max(120, rootWindow.width - 24)
                            cellWidth: Math.max(120, Math.floor((safeWidth + gap) / cols))
                            cellHeight: Math.round((cellWidth - gap) * 1.44) + gap
                            model: rootWindow.filteredFavoritesList
                            boundsBehavior: Flickable.StopAtBounds
                            ScrollBar.vertical: ScrollBar {
                                id: favoritesScrollBar
                                policy: ScrollBar.AsNeeded
                                interactive: true
                                hoverEnabled: true
                                width: 12
                                background: Rectangle { radius: 6; color: Qt.rgba(rootWindow.textCol.r, rootWindow.textCol.g, rootWindow.textCol.b, 0.08) }
                                contentItem: Rectangle {
                                    implicitWidth: 6
                                    radius: 3
                                    color: favoritesScrollBar.pressed || favoritesScrollBar.hovered ? rootWindow.accentCol : rootWindow.mutedCol
                                    opacity: favoritesScrollBar.active ? 0.95 : 0.55
                                    Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }
                                }
                            }

                            delegate: Item {
                                id: favCard
                                required property string modelData
                                required property int index
                                width: favGrid.cellWidth
                                height: favGrid.cellHeight

                                readonly property var metaObj: rootWindow.findFavMeta(favCard.modelData)
                                property real swipeDx: 0
                                property bool removing: false

                                ParallelAnimation {
                                    id: favRemoveAnim
                                    onFinished: rootWindow.removeFavoriteWithUndo(favCard.modelData)
                                    NumberAnimation { target: favCard; property: "swipeDx"; to: -120; duration: 220; easing.type: rootWindow.easingOut }
                                    NumberAnimation { target: favBox; property: "opacity"; to: 0.0; duration: 220; easing.type: rootWindow.easingOut }
                                }

                                function triggerRemove() {
                                    if (favCard.removing) return
                                    favCard.removing = true
                                    favRemoveAnim.start()
                                }

                                Rectangle {
                                    id: favBox
                                    property bool hovered: false
                                    anchors.fill: parent
                                    anchors.rightMargin: favGrid.gap
                                    anchors.bottomMargin: favGrid.gap
                                    x: favCard.swipeDx
                                    radius: Number(rootWindow.readProp("settingsManager", "cardRadius", 16))
                                    color: rootWindow.surfaceCol
                                    border.width: 1
                                    border.color: rootWindow.strokeCol
                                    clip: true
                                    scale: hovered ? 1.015 : 1.0
                                    Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutQuad } }

                                    HoverHandler {
                                        onHoveredChanged: function() { favBox.hovered = hovered }
                                    }
                                    TapHandler {
                                        acceptedButtons: Qt.RightButton
                                        onTapped: function() { favoriteContextMenu.popup() }
                                    }
                                    Menu {
                                        id: favoriteContextMenu
                                        MenuItem {
                                            text: "Убрать из избранного"
                                            onTriggered: function() { favCard.triggerRemove() }
                                        }
                                        MenuItem {
                                            text: "Скачать"
                                            onTriggered: function() {
                                                if (favCard.metaObj) {
                                                    rootWindow.callMethod("appController", "saveMediaToDownloads",
                                                                         [favCard.metaObj.fileUrl || favCard.metaObj.previewUrl,
                                                                          String(favCard.metaObj.id || favCard.modelData)])
                                                }
                                            }
                                        }
                                        MenuItem {
                                            text: "Открыть"
                                            onTriggered: function() { rootWindow.openViewerFromFilteredFavorites(favCard.index) }
                                        }
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        spacing: 0

                                        Item {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            clip: true

                                            BlurrableThumb {
                                                anchors.fill: parent
                                                source: {
                                                    const raw = favCard.metaObj
                                                            ? (favCard.metaObj.previewUrl || favCard.metaObj.fileUrl || "")
                                                            : ""
                                                    return rootWindow.mediaSourceForUrl(raw)
                                                }
                                            }

                                            Rectangle {
                                                visible: favCard.metaObj ? Boolean(favCard.metaObj.isVideo) : false
                                                anchors.top: parent.top
                                                anchors.left: parent.left
                                                anchors.margins: 8
                                                radius: 8
                                                color: "#E6FF7900"
                                                width: favVidRow.implicitWidth + 12
                                                height: 26

                                                RowLayout {
                                                    id: favVidRow
                                                    anchors.centerIn: parent
                                                    spacing: 4

                                                    Rorno.VectorIcon {
                                                        kind: "play"
                                                        iconColor: "#FFFFFF"
                                                        Layout.preferredWidth: 11
                                                        Layout.preferredHeight: 11
                                                    }

                                                    Label {
                                                        text: "ВИДЕО"
                                                        color: "#FFFFFF"
                                                        font.family: rootWindow.fontFam
                                                        font.pixelSize: rootWindow.uiPx(0.76, 11)
                                                        font.bold: true
                                                    }
                                                }
                                            }

                                            TapHandler {
                                                onTapped: {
                                                    rootWindow.openViewerFromFilteredFavorites(favCard.index)
                                                }
                                            }

                                            DragHandler {
                                                target: null
                                                yAxis.enabled: false
                                                onTranslationChanged: {
                                                    if (!favCard.removing && translation.x < 0) favCard.swipeDx = translation.x
                                                }
                                                onActiveChanged: {
                                                    if (!active && !favCard.removing) {
                                                        if (favCard.swipeDx <= -90) {
                                                            favCard.triggerRemove()
                                                        } else {
                                                            favCard.swipeDx = 0
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Layout.leftMargin: 8
                                            Layout.rightMargin: 6
                                            Layout.topMargin: 6
                                            Layout.bottomMargin: 6
                                            spacing: 4

                                            Label {
                                                text: "#" + favCard.modelData
                                                color: rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.86, 13)
                                                font.bold: true
                                                wrapMode: Text.NoWrap
                                                Layout.fillWidth: true
                                            }

                                            TouchButton {
                                                text: "Скачать"
                                                fontScale: 0.78
                                                minPx: 12
                                                leftPadding: 8
                                                rightPadding: 8
                                                radiusSize: 10
                                                implicitHeight: 40
                                                bg: rootWindow.pillBgCol
                                                onClicked: {
                                                    if (favCard.metaObj) {
                                                        rootWindow.callMethod("appController", "saveMediaToDownloads",
                                                                             [favCard.metaObj.fileUrl || favCard.metaObj.previewUrl,
                                                                              String(favCard.metaObj.id || favCard.modelData)])
                                                    }
                                                }
                                            }

                                            TouchButton {
                                                text: "Ориг."
                                                fontScale: 0.78
                                                minPx: 12
                                                leftPadding: 8
                                                rightPadding: 8
                                                radiusSize: 10
                                                implicitHeight: 40
                                                bg: rootWindow.accentCol
                                                fg: "#FFFFFF"
                                                onClicked: {
                                                    rootWindow.currentTab = 0
                                                    rootWindow.triggerSearch("id:" + favCard.modelData, 0)
                                                }
                                            }

                                            TouchButton {
                                                radiusSize: 10
                                                implicitWidth: 40
                                                implicitHeight: 40
                                                bg: Qt.rgba(0.88, 0.11, 0.28, 0.22)
                                                fg: "#FB7185"
                                                Accessible.name: "Удалить из избранного"
                                                contentItem: VectorIcon {
                                                    anchors.centerIn: parent
                                                    kind: "close"
                                                    iconColor: "#FB7185"
                                                    width: 16
                                                    height: 16
                                                }
                                                onClicked: favCard.triggerRemove()
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Label {
                            anchors.centerIn: parent
                            visible: rootWindow.filteredFavoritesList.length === 0
                            text: rootWindow.favoritesList.length === 0
                                  ? "Список избранного пока пуст"
                                  : "Нет записей по текущему фильтру"
                            color: rootWindow.mutedCol
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(1.0, 15)
                        }
                    }
                }

                // ===== 2. Search =====
                Flickable {
                    id: searchFlickable
                    contentWidth: width
                    contentHeight: searchCol.implicitHeight + 16
                    clip: true
                    flickDeceleration: 1200
                    maximumFlickVelocity: 2400
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {
                        id: searchScrollBar
                        policy: ScrollBar.AsNeeded
                        interactive: true
                        hoverEnabled: true
                        width: 12
                        background: Rectangle { radius: 6; color: Qt.rgba(rootWindow.textCol.r, rootWindow.textCol.g, rootWindow.textCol.b, 0.08) }
                        contentItem: Rectangle {
                            implicitWidth: 6
                            radius: 3
                            color: searchScrollBar.pressed || searchScrollBar.hovered ? rootWindow.accentCol : rootWindow.mutedCol
                            opacity: searchScrollBar.active ? 0.95 : 0.55
                            Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }
                        }
                    }

                    ColumnLayout {
                        id: searchCol
                        width: parent.width
                        spacing: 12

                        SectionCard {
                            cardIndex: 0
                            sectionTitle: "Теги запроса"

                            RowLayout {
                                Layout.fillWidth: true

                                Item { Layout.fillWidth: true }

                                TouchButton {
                                    text: "?"
                                    bold: true
                                    implicitWidth: 48
                                    bg: rootWindow.searchHelpOpen ? rootWindow.accentCol : rootWindow.pillBgCol
                                    fg: rootWindow.searchHelpOpen ? "#FFFFFF" : rootWindow.accentCol
                                    Accessible.name: "Подсказка по мульти-поиску"
                                    onClicked: function() { rootWindow.searchHelpOpen = !rootWindow.searchHelpOpen }
                                }

                                TouchButton {
                                    text: "Сбросить всё"
                                    fontScale: 0.88
                                    minPx: 13
                                    bg: rootWindow.pillBgCol
                                    fg: rootWindow.mutedCol
                                    onClicked: function() { resetAllChipsAnim.start() }
                                }
                            }

                            Rectangle {
                                visible: rootWindow.searchHelpOpen
                                Layout.fillWidth: true
                                radius: 14
                                color: rootWindow.pillBgCol
                                border.width: 1
                                border.color: rootWindow.strokeCol
                                implicitHeight: searchHelpCol.implicitHeight + 20

                                ColumnLayout {
                                    id: searchHelpCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 10
                                    spacing: 4

                                    Label {
                                        text: "Как искать по нескольким тегам:"
                                        color: rootWindow.textCol
                                        font.family: rootWindow.fontFam
                                        font.pixelSize: rootWindow.uiPx(0.92, 14)
                                        font.bold: true
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        wrapMode: Text.WordWrap
                                        color: rootWindow.mutedCol
                                        font.family: rootWindow.fontFam
                                        font.pixelSize: rootWindow.uiPx(0.86, 13)
                                        text: "• Несколько тегов через пробел или запятую работают как И: cat blue_hair\n• Составные слова соединяйте нижним подчёркиванием: high_res\n• Чтобы исключить тег, поставьте дефис перед ним: -sketch"
                                    }
                                }
                            }

                            ParallelAnimation {
                                id: resetAllChipsAnim
                                onFinished: rootWindow.resetAllFilters()
                                NumberAnimation { target: tagFlow; property: "scale"; to: 0.8; duration: 180; easing.type: rootWindow.easingOut }
                                NumberAnimation { target: tagFlow; property: "opacity"; to: 0.0; duration: 180; easing.type: rootWindow.easingOut }
                                NumberAnimation { target: blFlow; property: "scale"; to: 0.8; duration: 180; easing.type: rootWindow.easingOut }
                                NumberAnimation { target: blFlow; property: "opacity"; to: 0.0; duration: 180; easing.type: rootWindow.easingOut }
                            }

                            TouchField {
                                id: tagChipInput
                                placeholderText: "Теги через пробел, _ для слов, - исключить + Enter..."
                                Layout.fillWidth: true
                                EnterKey.type: Qt.EnterKeyDone
                                onAccepted: function() {
                                    rootWindow.addTagChip(text)
                                    text = ""
                                    rootWindow.tagSuggestions = []
                                }
                                onTextChanged: function() {
                                    const parts = text.trim().split(/\s+/)
                                    const prefix = parts.length > 0 ? parts[parts.length - 1] : ""
                                    if (prefix.length >= 2) tagAutocompleteTimer.restart()
                                    else rootWindow.tagSuggestions = []
                                }
                            }

                            Timer {
                                id: tagAutocompleteTimer
                                interval: 220
                                repeat: false
                                onTriggered: function() {
                                    const parts = tagChipInput.text.trim().split(/\s+/)
                                    const prefix = parts.length > 0 ? parts[parts.length - 1] : ""
                                    if (prefix.length >= 2) rootWindow.callMethod("rule34Client", "fetchTagSuggestions", [prefix])
                                }
                            }

                            Flow {
                                id: suggestionFlow
                                Layout.fillWidth: true
                                spacing: 6
                                visible: rootWindow.tagSuggestions.length > 0
                                Repeater {
                                    model: rootWindow.tagSuggestions
                                    delegate: TouchButton {
                                        required property var modelData
                                        text: String(modelData.label || modelData.value || "")
                                        fontScale: 0.88
                                        minPx: 12
                                        radiusSize: 10
                                        implicitHeight: 36
                                        bg: rootWindow.pillBgCol
                                        fg: rootWindow.accentCol
                                        onClicked: function() {
                                            const value = String(modelData.value || modelData.label || "")
                                            const current = tagChipInput.text.trim()
                                            const parts = current.length > 0 ? current.split(/\s+/) : []
                                            if (parts.length > 0) parts[parts.length - 1] = value
                                            else parts.push(value)
                                            tagChipInput.text = parts.join(" ") + " "
                                            rootWindow.tagSuggestions = []
                                            tagChipInput.forceActiveFocus()
                                        }
                                    }
                                }
                            }

                            Label {
                                text: "Типы медиа"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.bold: true
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [
                                        { key: "photo", title: "Фото" },
                                        { key: "video", title: "Видео" },
                                        { key: "gif", title: "GIF" }
                                    ]
                                    delegate: TouchButton {
                                        required property var modelData
                                        readonly property bool selected: rootWindow.searchMediaTypes.indexOf(modelData.key) >= 0
                                        Layout.fillWidth: true
                                        implicitHeight: 40
                                        radiusSize: 10
                                        text: modelData.title
                                        bg: selected ? rootWindow.accentCol : rootWindow.pillBgCol
                                        fg: selected ? "#FFFFFF" : rootWindow.textCol
                                        onClicked: function() {
                                            const sm = rootWindow.resolveCtx("settingsManager")
                                            if (!sm) return
                                            const types = rootWindow.normalizePosts(sm.searchMediaTypes)
                                            const index = types.indexOf(modelData.key)
                                            if (index >= 0) types.splice(index, 1)
                                            else types.push(modelData.key)
                                            sm.searchMediaTypes = types
                                        }
                                    }
                                }
                            }

                            Label {
                                text: "Сортировка"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.bold: true
                            }
                            Flow {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [
                                        { key: "top", title: "Топ" },
                                        { key: "best", title: "Лучшее" },
                                        { key: "viewed", title: "Просматриваемые" },
                                        { key: "newest", title: "Новые" }
                                    ]
                                    delegate: TouchButton {
                                        required property var modelData
                                        readonly property bool selected: String(rootWindow.readProp("settingsManager", "searchSortMode", "top")) === modelData.key
                                        implicitHeight: 38
                                        radiusSize: 10
                                        text: modelData.title
                                        bg: selected ? rootWindow.accentCol : rootWindow.pillBgCol
                                        fg: selected ? "#FFFFFF" : rootWindow.textCol
                                        onClicked: function() {
                                            const sm = rootWindow.resolveCtx("settingsManager")
                                            if (sm) sm.searchSortMode = modelData.key
                                        }
                                    }
                                }
                            }

                            Flow {
                                id: tagFlow
                                Layout.fillWidth: true
                                spacing: 8
                                visible: rootWindow.tagChips.length > 0

                                Repeater {
                                    model: rootWindow.tagChips
                                    delegate: Rectangle {
                                        id: tagChipItem
                                        required property string modelData
                                        height: 48
                                        width: chipRow.implicitWidth + 16
                                        radius: 14
                                        color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.18)
                                        border.width: 1
                                        border.color: rootWindow.accentCol
                                        opacity: 0.0
                                        scale: 0.8

                                        ParallelAnimation {
                                            running: true
                                            NumberAnimation { target: tagChipItem; property: "opacity"; from: 0.0; to: 1.0; duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
                                            NumberAnimation { target: tagChipItem; property: "scale"; from: 0.8; to: 1.0; duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
                                        }

                                        ParallelAnimation {
                                            id: removeTagChipAnim
                                            onFinished: rootWindow.removeTagChip(tagChipItem.modelData)
                                            NumberAnimation { target: tagChipItem; property: "scale"; to: 0.7; duration: 160; easing.type: rootWindow.easingOut }
                                            NumberAnimation { target: tagChipItem; property: "opacity"; to: 0.0; duration: 160; easing.type: rootWindow.easingOut }
                                        }

                                        RowLayout {
                                            id: chipRow
                                            anchors.centerIn: parent
                                            spacing: 6

                                            Label {
                                                text: tagChipItem.modelData
                                                color: rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.95, 14)
                                                font.bold: true
                                            }

                                            Item {
                                                Layout.preferredWidth: 48
                                                Layout.preferredHeight: 48

                                                Rorno.VectorIcon {
                                                    id: tagCloseIcon
                                                    anchors.centerIn: parent
                                                    kind: "close"
                                                    iconColor: rootWindow.accentCol
                                                    width: 18
                                                    height: 18
                                                    rotation: 0
                                                    Behavior on rotation { NumberAnimation { duration: 180; easing.type: rootWindow.easingOut } }
                                                }

                                                TapHandler {
                                                    onTapped: function() {
                                                        tagCloseIcon.rotation = 90
                                                        removeTagChipAnim.start()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            TouchButton {
                                text: "Применить и открыть ленту"
                                Layout.fillWidth: true
                                bg: rootWindow.accentCol
                                fg: "#FFFFFF"
                                bold: true
                                onClicked: function() {
                                    if (tagChipInput.text.trim().length > 0) {
                                        rootWindow.addTagChip(tagChipInput.text)
                                        tagChipInput.text = ""
                                    }
                                    rootWindow.currentTab = 0
                                    rootWindow.triggerSearch(rootWindow.activeTags, 0)
                                }
                            }
                        }

                        SectionCard {
                            cardIndex: 1
                            sectionTitle: "Чёрный список тегов"
                            visible: !Boolean(rootWindow.readProp("settingsManager", "hideBlacklistPanel", false))

                            TouchField {
                                id: blacklistChipInput
                                placeholderText: "Тег чёрного списка + Enter..."
                                Layout.fillWidth: true
                                EnterKey.type: Qt.EnterKeyDone
                                onAccepted: {
                                    rootWindow.addBlacklistChip(text)
                                    text = ""
                                }
                            }

                            Flow {
                                id: blFlow
                                Layout.fillWidth: true
                                spacing: 8
                                visible: rootWindow.blacklistChips.length > 0

                                Repeater {
                                    model: rootWindow.blacklistChips
                                    delegate: Rectangle {
                                        id: blChipItem
                                        required property string modelData
                                        height: 48
                                        width: blRow.implicitWidth + 16
                                        radius: 14
                                        color: Qt.rgba(0.88, 0.11, 0.28, 0.16)
                                        border.width: 1
                                        border.color: "#FB7185"
                                        opacity: 0.0
                                        scale: 0.8

                                        ParallelAnimation {
                                            running: true
                                            NumberAnimation { target: blChipItem; property: "opacity"; from: 0.0; to: 1.0; duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
                                            NumberAnimation { target: blChipItem; property: "scale"; from: 0.8; to: 1.0; duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
                                        }

                                        ParallelAnimation {
                                            id: removeBlChipAnim
                                            onFinished: rootWindow.removeBlacklistChip(blChipItem.modelData)
                                            NumberAnimation { target: blChipItem; property: "scale"; to: 0.7; duration: 160; easing.type: rootWindow.easingOut }
                                            NumberAnimation { target: blChipItem; property: "opacity"; to: 0.0; duration: 160; easing.type: rootWindow.easingOut }
                                        }

                                        RowLayout {
                                            id: blRow
                                            anchors.centerIn: parent
                                            spacing: 6

                                            Label {
                                                text: blChipItem.modelData
                                                color: rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.95, 14)
                                            }

                                            Item {
                                                Layout.preferredWidth: 48
                                                Layout.preferredHeight: 48

                                                Rorno.VectorIcon {
                                                    id: blCloseIcon
                                                    anchors.centerIn: parent
                                                    kind: "close"
                                                    iconColor: "#FB7185"
                                                    width: 18
                                                    height: 18
                                                    rotation: 0
                                                    Behavior on rotation { NumberAnimation { duration: 180; easing.type: rootWindow.easingOut } }
                                                }

                                                TapHandler {
                                                    onTapped: function() {
                                                        blCloseIcon.rotation = 90
                                                        removeBlChipAnim.start()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        SectionCard {
                            cardIndex: 2
                            sectionTitle: "История поиска"

                            RowLayout {
                                Layout.fillWidth: true

                                Item { Layout.fillWidth: true }

                                TouchButton {
                                    text: "Очистить"
                                    bg: rootWindow.pillBgCol
                                    fg: rootWindow.mutedCol
                                    enabled: rootWindow.historyList.length > 0
                                    onClicked: function() { rootWindow.clearSearchHistoryNow() }
                                }
                            }

                            Label {
                                visible: rootWindow.historyList.length === 0
                                text: "История запросов пуста"
                                color: rootWindow.mutedCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.95, 14)
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 8
                                visible: rootWindow.historyList.length > 0

                                Repeater {
                                    model: rootWindow.historyList
                                    delegate: TouchButton {
                                        id: histChip
                                        required property string modelData
                                        required property int index
                                        text: histChip.modelData
                                        bg: rootWindow.pillBgCol
                                        opacity: 0.0
                                        Accessible.name: "Запрос из истории: " + histChip.modelData

                                        SequentialAnimation {
                                            running: true
                                            PauseAnimation { duration: Math.min(histChip.index, 12) * 20 }
                                            NumberAnimation { target: histChip; property: "opacity"; from: 0.0; to: 1.0; duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
                                        }

                                        onClicked: function() {
                                            rootWindow.activeTags = histChip.modelData
                                            rootWindow.tagChips = rootWindow.splitTokens(histChip.modelData)
                                            quickSearchField.text = histChip.modelData
                                            rootWindow.currentTab = 0
                                            rootWindow.triggerSearch(histChip.modelData, 0)
                                        }
                                        onPressAndHold: {
                                            rootWindow.historyList = rootWindow.historyList.filter(function(h) {
                                                return h !== histChip.modelData
                                            })
                                            const sm = rootWindow.resolveCtx("settingsManager")
                                            if (sm) sm.searchHistory = rootWindow.historyList
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ===== 3. Settings =====
                Flickable {
                    id: settingsFlickable
                    contentWidth: width
                    contentHeight: settingsCol.implicitHeight + 24
                    clip: true
                    flickDeceleration: 1200
                    maximumFlickVelocity: 2400
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {
                        id: settingsScrollBar
                        policy: ScrollBar.AsNeeded
                        interactive: true
                        hoverEnabled: true
                        width: 12
                        background: Rectangle { radius: 6; color: Qt.rgba(rootWindow.textCol.r, rootWindow.textCol.g, rootWindow.textCol.b, 0.08) }
                        contentItem: Rectangle {
                            implicitWidth: 6
                            radius: 3
                            color: settingsScrollBar.pressed || settingsScrollBar.hovered ? rootWindow.accentCol : rootWindow.mutedCol
                            opacity: settingsScrollBar.active ? 0.95 : 0.55
                            Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }
                        }
                    }

                    function scrollToCard(targetItem) {
                        if (!targetItem) return
                        const posInContent = targetItem.mapToItem(settingsCol, 0, 0)
                        const topBarOffset = quickAnchorBar.height + 12
                        const desiredY = Math.max(0, Math.min(Math.max(0, contentHeight - height), posInContent.y - topBarOffset))
                        scrollToYAnim.stop()
                        scrollToYAnim.to = desiredY
                        scrollToYAnim.start()
                    }

                    NumberAnimation {
                        id: scrollToYAnim
                        target: settingsFlickable
                        property: "contentY"
                        duration: 240
                        easing.type: rootWindow.easingOut
                    }

                    ColumnLayout {
                        id: settingsCol
                        width: parent.width
                        spacing: 12

                        // Quick section anchors bar
                        Rectangle {
                            id: quickAnchorBar
                            Layout.fillWidth: true
                            implicitHeight: 50
                            radius: 16
                            color: rootWindow.surfaceCol
                            border.width: 1
                            border.color: rootWindow.strokeCol

                            Flickable {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                contentWidth: anchorRow.implicitWidth
                                contentHeight: height
                                clip: true
                                flickDeceleration: 1200
                                boundsBehavior: Flickable.StopAtBounds

                                Row {
                                    id: anchorRow
                                    height: parent.height
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { label: "Приватность", target: privacySectionCard },
                                            { label: "Внешний вид", target: appearanceSectionCard },
                                            { label: "Плеер и HUD", target: playerSectionCard },
                                            { label: "Клавиши", target: hotkeysSectionCard },
                                            { label: "Папки и кэш", target: storageSectionCard }
                                        ]
                                        delegate: TouchButton {
                                            id: anchorChip
                                            required property var modelData
                                            anchors.verticalCenter: parent.verticalCenter
                                            implicitHeight: 36
                                            radiusSize: 12
                                            fontScale: 0.88
                                            minPx: 13
                                            bold: true
                                            text: anchorChip.modelData.label
                                            bg: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g, rootWindow.accentCol.b, 0.14)
                                            fg: rootWindow.accentCol
                                            onClicked: settingsFlickable.scrollToCard(anchorChip.modelData.target)
                                        }
                                    }
                                }
                            }
                        }

                        // 1. Безопасность и приватность
                        SectionCard {
                            id: privacySectionCard
                            cardIndex: 0
                            sectionTitle: "Блокировка"
                            sectionSubtitle: "PIN-код и блокировка приложения"

                            Label {
                                text: "PIN-код приложения"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(1.0, 15)
                                font.bold: true
                            }

                            TouchField {
                                id: currentPinInputField
                                placeholderText: "Текущий PIN-код (4 цифры)"
                                echoMode: TextInput.Password
                                maximumLength: 4
                                inputMethodHints: Qt.ImhDialableCharactersOnly
                                validator: RegularExpressionValidator { regularExpression: /\d{0,4}/ }
                                Layout.fillWidth: true
                            }

                            TouchField {
                                id: nextPinInputField
                                placeholderText: "Новый PIN-код (4 цифры)"
                                echoMode: TextInput.Password
                                maximumLength: 4
                                inputMethodHints: Qt.ImhDialableCharactersOnly
                                validator: RegularExpressionValidator { regularExpression: /\d{0,4}/ }
                                Layout.fillWidth: true
                            }

                            TouchField {
                                id: confirmPinInputField
                                placeholderText: "Повторите новый PIN-код"
                                echoMode: TextInput.Password
                                maximumLength: 4
                                inputMethodHints: Qt.ImhDialableCharactersOnly
                                validator: RegularExpressionValidator { regularExpression: /\d{0,4}/ }
                                Layout.fillWidth: true
                            }

                            Label {
                                visible: rootWindow.pinSettingsStatus.length > 0
                                text: rootWindow.pinSettingsStatus
                                color: "#FB7185"
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.92, 14)
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            TouchButton {
                                text: "Сохранить PIN-код"
                                Layout.fillWidth: true
                                bg: rootWindow.accentCol
                                fg: "#FFFFFF"
                                bold: true
                                onClicked: {
                                    const ok = rootWindow.changeAppPin(
                                                currentPinInputField.text,
                                                nextPinInputField.text,
                                                confirmPinInputField.text)
                                    if (ok) {
                                        currentPinInputField.text = ""
                                        nextPinInputField.text = ""
                                        confirmPinInputField.text = ""
                                    }
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Использовать эффекты блюра"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "blurEnabled", true))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm) sm.blurEnabled = checked
                                }
                            }

                            TouchSwitch {
                                text: "Блюр превью в ленте"
                                Layout.fillWidth: true
                                checked: rootWindow.blurPreviewsEnabled
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.blurFeedPreviews !== undefined) sm.blurFeedPreviews = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Размывает карточки в ленте и избранном до открытия просмотра."
                            }

                            RowLayout {
                                visible: rootWindow.blurPreviewsEnabled
                                Layout.fillWidth: true
                                spacing: 10

                                Label {
                                    text: "Сила блюра: " + Math.round(rootWindow.previewBlurStrength * 100) + "%"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.95, 14)
                                }

                                TouchSlider {
                                    id: blurStrengthSlider
                                    Layout.fillWidth: true
                                    implicitHeight: rootWindow.touchMin
                                    from: 0.10
                                    to: 1.00
                                    stepSize: 0.05
                                    value: rootWindow.previewBlurStrength
                                    Accessible.role: Accessible.Slider
                                    Accessible.name: "Сила размытия превью"
                                    handle: Rectangle {
                                        x: blurStrengthSlider.leftPadding + blurStrengthSlider.visualPosition * (blurStrengthSlider.availableWidth - width)
                                        y: blurStrengthSlider.topPadding + (blurStrengthSlider.availableHeight - height) / 2
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: rootWindow.accentCol
                                        border.width: 2
                                        border.color: "#FFFFFF"
                                        scale: blurStrengthSlider.pressed ? 1.25 : 1.0
                                        Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutQuad } }
                                    }
                                    onMoved: {
                                        const v = Number(value.toFixed(2))
                                        rootWindow.previewBlurStrength = v
                                        const sm = rootWindow.resolveCtx("settingsManager")
                                        if (sm && sm.blurStrength !== undefined) sm.blurStrength = v
                                    }
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Блокировать при запуске"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "lockOnStartup", false))
                                onToggled: {
                                    const manager = rootWindow.resolveCtx("settingsManager")
                                    if (manager) manager.lockOnStartup = checked
                                }
                            }

                            TouchSwitch {
                                text: "Автоблокировка при сворачивании"
                                Layout.fillWidth: true
                                checked: rootWindow.autoLockEnabled
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.autoLockOnMinimize !== undefined) sm.autoLockOnMinimize = checked
                                }
                            }

                            Label {
                                text: "Блокировать при простое"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [0, 1, 5, 15]
                                    delegate: TouchButton {
                                        required property int modelData
                                        Layout.fillWidth: true
                                        implicitHeight: 40
                                        radiusSize: 10
                                        text: modelData === 0 ? "Выкл." : modelData + " мин"
                                        bg: Number(rootWindow.readProp("settingsManager", "idleLockMinutes", 0)) === modelData
                                            ? rootWindow.accentCol
                                            : rootWindow.pillBgCol
                                        fg: Number(rootWindow.readProp("settingsManager", "idleLockMinutes", 0)) === modelData
                                            ? "#FFFFFF"
                                            : rootWindow.textCol
                                        onClicked: {
                                            const sm = rootWindow.resolveCtx("settingsManager")
                                            if (sm) sm.idleLockMinutes = modelData
                                        }
                                    }
                                }
                            }
                            SettingHintLabel {
                                hintText: "Блокирует приложение после периода без ввода с клавиатуры или мыши."
                            }

                            SettingHintLabel {
                                hintText: "Закрывает просмотрщик и снова запрашивает PIN при возврате в приложение."
                            }

                            TouchSwitch {
                                text: "Автоочистка истории поиска при сворачивании"
                                Layout.fillWidth: true
                                checked: rootWindow.clearHistoryOnMinimizeEnabled
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.clearHistoryOnMinimize !== undefined) sm.clearHistoryOnMinimize = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Стирает сохранённые поисковые запросы при уходе в фон."
                            }
                        }

                        // 2. Внешний вид и сетка
                        SectionCard {
                            id: appearanceSectionCard
                            cardIndex: 1
                            sectionTitle: "Внешний вид и сетка"
                            sectionSubtitle: "Цветовая палитра, размер шрифта, геометрия ленты и стартовый экран"

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 8
                                rowSpacing: 8

                                Repeater {
                                    model: [
                                        { id: "Rorno", title: "Rorno", dark: true, bg: "#0B0B0D", surf: "#18181D", acc: "#FF7900" },
                                        { id: "AMOLED", title: "AMOLED", dark: true, bg: "#000000", surf: "#111114", acc: "#FF9A32" },
                                        { id: "Light", title: "Light", dark: false, bg: "#F8FAFC", surf: "#E2E8F0", acc: "#FF7900" },
                                        { id: "System", title: "System", dark: true, bg: "#111114", surf: "#18181D", acc: "#FF7900" }
                                    ]

                                    delegate: Rectangle {
                                        id: themeCard
                                        required property var modelData
                                        readonly property bool isSel:
                                            rootWindow.currentTheme.toLowerCase() === themeCard.modelData.id.toLowerCase()
                                        Layout.fillWidth: true
                                        implicitHeight: themeCardCol.implicitHeight + 20
                                        radius: 16
                                        color: rootWindow.pillBgCol
                                        border.width: isSel ? 2 : 1
                                        border.color: isSel ? rootWindow.accentCol : rootWindow.strokeCol
                                        Behavior on border.width { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }

                                        SequentialAnimation {
                                            id: themeTapPop
                                            NumberAnimation { target: themeCard; property: "scale"; from: 1.0; to: 0.96; duration: 70; easing.type: Easing.OutQuad }
                                            NumberAnimation { target: themeCard; property: "scale"; from: 0.96; to: 1.0; duration: 70; easing.type: Easing.OutQuad }
                                        }

                                        ColumnLayout {
                                            id: themeCardCol
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.top: parent.top
                                            anchors.margins: 10
                                            spacing: 8

                                            RowLayout {
                                                Layout.fillWidth: true
                                                spacing: 6

                                                Rectangle { Layout.preferredWidth: 18; Layout.preferredHeight: 18; radius: 9; color: themeCard.modelData.bg; border.width: 1; border.color: rootWindow.strokeCol }
                                                Rectangle { Layout.preferredWidth: 18; Layout.preferredHeight: 18; radius: 9; color: themeCard.modelData.surf; border.width: 1; border.color: rootWindow.strokeCol }
                                                Rectangle { Layout.preferredWidth: 18; Layout.preferredHeight: 18; radius: 9; color: themeCard.modelData.acc }
                                            }

                                            Label {
                                                text: themeCard.modelData.title
                                                color: themeCard.isSel ? rootWindow.accentCol : rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.98, 15)
                                                font.bold: themeCard.isSel
                                                Layout.fillWidth: true
                                            }

                                            Label {
                                                visible: themeCard.isSel
                                                text: "АКТИВНАЯ ТЕМА"
                                                color: rootWindow.accentCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.72, 10)
                                                font.bold: true
                                            }
                                        }

                                        TapHandler {
                                            onTapped: function() {
                                                themeTapPop.restart()
                                                rootWindow.callMethod("settingsManager", "setThemeAndDark",
                                                                      [themeCard.modelData.id, themeCard.modelData.dark])
                                            }
                                        }
                                    }
                                }
                            }

                            SettingDivider {}

                            Label {
                                text: "Акцентный цвет (HEX)"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.98, 15)
                            }
                            TouchField {
                                id: accentColorField
                                text: String(rootWindow.readProp("settingsManager", "accentColor", "#FF7900"))
                                placeholderText: "#FF7900"
                                maximumLength: 7
                                Layout.fillWidth: true
                                onEditingFinished: function() {
                                    const manager = rootWindow.resolveCtx("settingsManager")
                                    if (manager && manager.accentColor !== undefined) manager.accentColor = text
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Прозрачность панелей"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchSlider {
                                    id: panelOpacitySlider
                                    Layout.fillWidth: true
                                    from: 0.4
                                    to: 1.0
                                    stepSize: 0.05
                                    value: rootWindow.panelOpacity
                                    onMoved: function() {
                                        const manager = rootWindow.resolveCtx("settingsManager")
                                        if (manager) manager.panelOpacity = value
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Радиус блюра"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchSlider {
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 64
                                    stepSize: 1
                                    value: Number(rootWindow.readProp("settingsManager", "blurRadius", 36))
                                    onMoved: function() {
                                        const manager = rootWindow.resolveCtx("settingsManager")
                                        if (manager) manager.blurRadius = Math.round(value)
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Скругление карточек"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchSlider {
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 32
                                    stepSize: 1
                                    value: Number(rootWindow.readProp("settingsManager", "cardRadius", 16))
                                    onMoved: function() {
                                        const manager = rootWindow.resolveCtx("settingsManager")
                                        if (manager) manager.cardRadius = Math.round(value)
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Отступы сетки"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchSlider {
                                    Layout.fillWidth: true
                                    from: 4
                                    to: 32
                                    stepSize: 1
                                    value: Number(rootWindow.readProp("settingsManager", "gridSpacing", 12))
                                    onMoved: function() {
                                        const manager = rootWindow.resolveCtx("settingsManager")
                                        if (manager) manager.gridSpacing = Math.round(value)
                                    }
                                }
                            }
                            TouchSwitch {
                                text: "Снижение анимаций / Производительность"
                                Layout.fillWidth: true
                                checked: rootWindow.performanceMode
                                onToggled: function() {
                                    const manager = rootWindow.resolveCtx("settingsManager")
                                    if (manager) manager.reduceMotion = checked
                                }
                            }

                            SettingDivider {}

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Label {
                                    text: "Шрифт: " + rootWindow.basePt + " pt"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.98, 15)
                                }

                                TouchSlider {
                                    id: fontSizeSlider
                                    Layout.fillWidth: true
                                    implicitHeight: rootWindow.touchMin
                                    from: 10
                                    to: 24
                                    stepSize: 1
                                    value: rootWindow.basePt
                                    Accessible.role: Accessible.Slider
                                    Accessible.name: "Размер шрифта"
                                    handle: Rectangle {
                                        x: fontSizeSlider.leftPadding + fontSizeSlider.visualPosition * (fontSizeSlider.availableWidth - width)
                                        y: fontSizeSlider.topPadding + (fontSizeSlider.availableHeight - height) / 2
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: rootWindow.accentCol
                                        border.width: 2
                                        border.color: "#FFFFFF"
                                        scale: fontSizeSlider.pressed ? 1.25 : 1.0
                                        Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutQuad } }
                                    }
                                    onMoved: {
                                        const sm = rootWindow.resolveCtx("settingsManager")
                                        if (sm && sm.fontSizePt !== undefined) sm.fontSizePt = Math.round(value)
                                    }
                                }

                                Label {
                                    text: "Aa"
                                    color: rootWindow.accentCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.12, 17)
                                    font.bold: true
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Каскадная сетка (оригинальные пропорции)"
                                Layout.fillWidth: true
                                checked: rootWindow.staggeredMode
                                onToggled: function() {
                                    rootWindow.staggeredMode = checked
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.staggeredMode !== undefined) sm.staggeredMode = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Подстраивает высоту карточек в ленте под пропорции каждого поста."
                            }

                            TouchSwitch {
                                text: "Пропускать экран приветствия"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "skipWelcomeScreen", false))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.skipWelcomeScreen !== undefined) sm.skipWelcomeScreen = checked
                                    rootWindow.welcomeDismissed = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Открывает приложение сразу в основном интерфейсе без приветствия."
                            }
                        }

                        // 3. Лента и поиск
                        SectionCard {
                            id: feedSearchSectionCard
                            cardIndex: 2
                            sectionTitle: "Лента и поиск"
                            sectionSubtitle: "Объём выдачи, режим запуска и скрытие служебных панелей"

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Label {
                                    text: "Лимит: " + Math.round(pageLimitSlider.value)
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.98, 15)
                                }

                                TouchSlider {
                                    id: pageLimitSlider
                                    Layout.fillWidth: true
                                    implicitHeight: rootWindow.touchMin
                                    from: 10
                                    to: 100
                                    stepSize: 5
                                    value: Number(rootWindow.readProp("settingsManager", "pageLimit", 40)) || 40
                                    Accessible.role: Accessible.Slider
                                    Accessible.name: "Постов на странице"
                                    handle: Rectangle {
                                        x: pageLimitSlider.leftPadding + pageLimitSlider.visualPosition * (pageLimitSlider.availableWidth - width)
                                        y: pageLimitSlider.topPadding + (pageLimitSlider.availableHeight - height) / 2
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: rootWindow.accentCol
                                        border.width: 2
                                        border.color: "#FFFFFF"
                                        scale: pageLimitSlider.pressed ? 1.25 : 1.0
                                        Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutQuad } }
                                    }
                                    onMoved: {
                                        const sm = rootWindow.resolveCtx("settingsManager")
                                        if (sm && sm.pageLimit !== undefined) sm.pageLimit = Math.round(value)
                                    }
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Запускать сразу во вкладке «Поиск»"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "startInSearchMode", false))
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.startInSearchMode !== undefined) sm.startInSearchMode = checked
                                }
                            }

                            TouchSwitch {
                                text: "Скрывать строку состояния в шапке"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "hideStatusLabel", false))
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.hideStatusLabel !== undefined) sm.hideStatusLabel = checked
                                }
                            }

                            TouchSwitch {
                                text: "Скрывать панель чёрного списка"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "hideBlacklistPanel", false))
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.hideBlacklistPanel !== undefined) sm.hideBlacklistPanel = checked
                                }
                            }

                            TouchSwitch {
                                text: "Скрывать блок учётных данных API"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "hideCredsPanel", false))
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.hideCredsPanel !== undefined) sm.hideCredsPanel = checked
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                visible: !Boolean(rootWindow.readProp("settingsManager", "hideCredsPanel", false))

                                SettingDivider {}

                                Label {
                                    text: "Учётные данные API"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.0, 15)
                                    font.bold: true
                                }

                                TouchField {
                                    id: apiKeyField
                                    placeholderText: "API Key"
                                    echoMode: TextInput.Password
                                    Layout.fillWidth: true
                                }

                                TouchField {
                                    id: userIdField
                                    placeholderText: "User ID"
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    id: saveCredsFlash
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 50
                                    radius: 14
                                    color: "transparent"

                                    SequentialAnimation {
                                        id: saveCredsAnim
                                        ColorAnimation { target: saveCredsFlash; property: "color"; from: rootWindow.accentCol; to: "transparent"; duration: rootWindow.animNormal; easing.type: rootWindow.easingInOut }
                                    }

                                    TouchButton {
                                        anchors.fill: parent
                                        text: "Сохранить ключи"
                                        bg: rootWindow.accentCol
                                        fg: "#FFFFFF"
                                        bold: true
                                        onClicked: {
                                            rootWindow.callMethod("appController", "setCredentials",
                                                                  [apiKeyField.text, userIdField.text])
                                            rootWindow.statusText = "Ключи сохранены"
                                            saveCredsAnim.restart()
                                        }
                                    }
                                }
                            }
                        }

                        // 4. Видеоплеер и воспроизведение
                        SectionCard {
                            id: playerSectionCard
                            cardIndex: 3
                            sectionTitle: "Видеоплеер и воспроизведение"
                            sectionSubtitle: "Автозапуск, цикл, звук, поведение в фоне и шаг перемотки"

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: "Шаг перемотки видео: " + rootWindow.seekStepSec + " сек"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.98, 15)
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Repeater {
                                        model: [5, 10, 15]
                                        delegate: TouchButton {
                                            id: stepBtn
                                            required property int modelData
                                            readonly property bool sel: rootWindow.seekStepSec === stepBtn.modelData
                                            Layout.fillWidth: true
                                            implicitHeight: 42
                                            text: stepBtn.modelData + " сек"
                                            bold: sel
                                            bg: sel ? rootWindow.accentCol : rootWindow.pillBgCol
                                            fg: sel ? "#FFFFFF" : rootWindow.textCol
                                            onClicked: function() {
                                                const sm = rootWindow.resolveCtx("settingsManager")
                                                if (sm && sm.seekStepSeconds !== undefined) sm.seekStepSeconds = stepBtn.modelData
                                            }
                                        }
                                    }
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Автоплей в полноэкранном режиме"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "fullscreenAutoplay", true))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.fullscreenAutoplay !== undefined) sm.fullscreenAutoplay = checked
                                }
                            }

                            TouchSwitch {
                                text: "Зацикливать видео"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "loopVideos", true))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.loopVideos !== undefined) sm.loopVideos = checked
                                }
                            }

                            TouchSwitch {
                                text: "Запуск видео без звука (Mute)"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "startMuted", false))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.startMuted !== undefined) sm.startMuted = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Включает беззвучный старт; звук можно переключить кнопкой в плеере."
                            }

                            TouchSwitch {
                                text: "Автопауза при сворачивании"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "autoPauseOnMinimize", true))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.autoPauseOnMinimize !== undefined) sm.autoPauseOnMinimize = checked
                                }
                            }

                            SettingDivider {}
                            Label {
                                text: "Кнопки HUD"
                                color: rootWindow.textCol
                                font.family: rootWindow.fontFam
                                font.bold: true
                            }
                            Repeater {
                                model: [
                                    { key: "download", label: "Скачать" },
                                    { key: "favorite", label: "Избранное" },
                                    { key: "rotate", label: "Поворот" },
                                    { key: "speed", label: "Скорость" },
                                    { key: "tags", label: "Информация / теги" },
                                    { key: "fullscreen", label: "Полный экран" }
                                ]
                                delegate: TouchSwitch {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    text: modelData.label
                                    checked: rootWindow.hudButtonVisible(modelData.key)
                                    onToggled: function() {
                                        rootWindow.callMethod("settingsManager", "setHudButtonVisible",
                                                              [modelData.key, checked])
                                    }
                                }
                            }
                        }

                        SectionCard {
                            id: hotkeysSectionCard
                            cardIndex: 4
                            sectionTitle: "Горячие клавиши"
                            sectionSubtitle: "Измените сочетания; альтернативы воспроизведения перечисляйте через точку с запятой"

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 10
                                rowSpacing: 8

                                Label { text: "Пауза / воспроизведение"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: playbackShortcutField
                                    text: rootWindow.shortcutSequence("playback", "Space; J; О; K")
                                    onEditingFinished: rootWindow.setShortcut("playback", playbackShortcutField,
                                                                              "Space; J; О; K")
                                }
                                Label { text: "Поиск"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: findShortcutField
                                    text: rootWindow.shortcutSequence("find", "Ctrl+F")
                                    onEditingFinished: rootWindow.setShortcut("find", findShortcutField, "Ctrl+F")
                                }
                                Label { text: "Лента"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: tab1ShortcutField
                                    text: rootWindow.shortcutSequence("tab1", "Ctrl+1")
                                    onEditingFinished: rootWindow.setShortcut("tab1", tab1ShortcutField, "Ctrl+1")
                                }
                                Label { text: "Избранное"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: tab2ShortcutField
                                    text: rootWindow.shortcutSequence("tab2", "Ctrl+2")
                                    onEditingFinished: rootWindow.setShortcut("tab2", tab2ShortcutField, "Ctrl+2")
                                }
                                Label { text: "Свернуть Sidebar"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: sidebarShortcutField
                                    text: rootWindow.shortcutSequence("sidebar", "Ctrl+B")
                                    onEditingFinished: rootWindow.setShortcut("sidebar", sidebarShortcutField, "Ctrl+B")
                                }
                                Label { text: "Блокировка"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: lockShortcutField
                                    text: rootWindow.shortcutSequence("lock", "Ctrl+L")
                                    onEditingFinished: rootWindow.setShortcut("lock", lockShortcutField, "Ctrl+L")
                                }
                                Label { text: "Обновить ленту"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: refreshShortcutField
                                    text: rootWindow.shortcutSequence("refresh", "F5")
                                    onEditingFinished: rootWindow.setShortcut("refresh", refreshShortcutField, "F5")
                                }
                                Label { text: "Полный экран"; color: rootWindow.textCol; font.family: rootWindow.fontFam }
                                TouchField {
                                    id: fullscreenShortcutField
                                    text: rootWindow.shortcutSequence("fullscreen", "F11")
                                    onEditingFinished: rootWindow.setShortcut("fullscreen", fullscreenShortcutField, "F11")
                                }
                            }

                            Label {
                                text: "F1 / ? — справка; Esc — назад; Space, J/О и K управляют воспроизведением; остальные сочетания — в справке."
                                color: rootWindow.mutedCol
                                font.family: rootWindow.fontFam
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }

                        // 5. Хранилище, пути и резервная копия
                        SectionCard {
                            id: storageSectionCard
                            cardIndex: 5
                            sectionTitle: "Хранилище, пути и резервная копия"
                            sectionSubtitle: "Папки медиа, локальное избранное, экспорт/импорт JSON и кэш"

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: "Папка скачивания медиа"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.0, 15)
                                    font.bold: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Item {
                                        Layout.fillWidth: true
                                        implicitHeight: dlPathLabel.implicitHeight
                                        clip: true

                                        Label {
                                            id: dlPathLabel
                                            width: parent.width
                                            text: "Путь: " + rootWindow.currentDownloadDir
                                            color: rootWindow.mutedCol
                                            font.family: rootWindow.fontFam
                                            font.pixelSize: rootWindow.uiPx(0.88, 13)
                                            wrapMode: Text.WrapAnywhere
                                            maximumLineCount: 2
                                            elide: Text.ElideMiddle
                                        }

                                        TapHandler {
                                            onLongPressed: {
                                                infoPopup.dialogTitle = "Путь скачивания медиа"
                                                infoPopup.dialogBody = rootWindow.currentDownloadDir
                                                infoPopup.open()
                                            }
                                        }
                                    }

                                    TouchButton {
                                        radiusSize: 12
                                        implicitWidth: 48
                                        implicitHeight: 48
                                        bg: rootWindow.pillBgCol
                                        fg: rootWindow.mutedCol
                                        Accessible.name: "Сбросить путь скачивания по умолчанию"
                                        contentItem: VectorIcon {
                                            anchors.centerIn: parent
                                            kind: "reset"
                                            iconColor: rootWindow.mutedCol
                                            width: 18
                                            height: 18
                                        }
                                        onClicked: rootWindow.resetPathToDefault("downloadDir")
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TouchButton {
                                        text: "Изменить"
                                        Layout.fillWidth: true
                                        bg: rootWindow.accentCol
                                        fg: "#FFFFFF"
                                        bold: true
                                        onClicked: rootWindow.openFolderPicker("downloadDir", rootWindow.currentDownloadDir)
                                    }

                                    TouchButton {
                                        text: "Открыть"
                                        Layout.fillWidth: true
                                        bg: rootWindow.pillBgCol
                                        onClicked: rootWindow.openPathExternally(rootWindow.currentDownloadDir)
                                    }
                                }
                            }

                            SettingDivider {}

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: "Папка локального избранного"
                                    color: rootWindow.textCol
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.0, 15)
                                    font.bold: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Item {
                                        Layout.fillWidth: true
                                        implicitHeight: favPathLabel.implicitHeight
                                        clip: true

                                        Label {
                                            id: favPathLabel
                                            width: parent.width
                                            text: "Путь: " + rootWindow.currentFavoritesMediaDir
                                            color: rootWindow.mutedCol
                                            font.family: rootWindow.fontFam
                                            font.pixelSize: rootWindow.uiPx(0.88, 13)
                                            wrapMode: Text.WrapAnywhere
                                            maximumLineCount: 2
                                            elide: Text.ElideMiddle
                                        }

                                        TapHandler {
                                            onLongPressed: {
                                                infoPopup.dialogTitle = "Путь локального избранного"
                                                infoPopup.dialogBody = rootWindow.currentFavoritesMediaDir
                                                infoPopup.open()
                                            }
                                        }
                                    }

                                    TouchButton {
                                        radiusSize: 12
                                        implicitWidth: 48
                                        implicitHeight: 48
                                        bg: rootWindow.pillBgCol
                                        fg: rootWindow.mutedCol
                                        Accessible.name: "Сбросить путь локального избранного по умолчанию"
                                        contentItem: VectorIcon {
                                            anchors.centerIn: parent
                                            kind: "reset"
                                            iconColor: rootWindow.mutedCol
                                            width: 18
                                            height: 18
                                        }
                                        onClicked: rootWindow.resetPathToDefault("favoritesMediaDir")
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TouchButton {
                                        text: "Изменить"
                                        Layout.fillWidth: true
                                        bg: rootWindow.accentCol
                                        fg: "#FFFFFF"
                                        bold: true
                                        onClicked: rootWindow.openFolderPicker("favoritesMediaDir", rootWindow.currentFavoritesMediaDir)
                                    }

                                    TouchButton {
                                        text: "Открыть"
                                        Layout.fillWidth: true
                                        bg: rootWindow.pillBgCol
                                        onClicked: rootWindow.openPathExternally(rootWindow.currentFavoritesMediaDir)
                                    }
                                }
                            }

                            SettingDivider {}

                            TouchSwitch {
                                text: "Мгновенное сохранение без диалога"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "instantSaveWithoutDialog", false))
                                onToggled: {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.instantSaveWithoutDialog !== undefined) sm.instantSaveWithoutDialog = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Сохраняет файл напрямую в выбранную папку без лишних подтверждений."
                            }

                            TouchSwitch {
                                text: "Сохранять медиа избранного локально"
                                Layout.fillWidth: true
                                checked: Boolean(rootWindow.readProp("settingsManager", "saveFavoritesLocalMedia", false))
                                onToggled: function() {
                                    const sm = rootWindow.resolveCtx("settingsManager")
                                    if (sm && sm.saveFavoritesLocalMedia !== undefined) sm.saveFavoritesLocalMedia = checked
                                }
                            }

                            SettingHintLabel {
                                hintText: "Копирует файлы добавленных в избранное постов в локальную папку."
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                TouchButton {
                                    text: "Экспорт (JSON)"
                                    Layout.fillWidth: true
                                    fontScale: 0.88
                                    minPx: 13
                                    bg: rootWindow.pillBgCol
                                    onClicked: exportFavoritesDialog.open()
                                }

                                TouchButton {
                                    text: "Импорт (JSON)"
                                    Layout.fillWidth: true
                                    fontScale: 0.88
                                    minPx: 13
                                    bg: rootWindow.pillBgCol
                                    onClicked: importFavoritesDialog.open()
                                }
                            }

                            SettingDivider {}

                            Rectangle {
                                id: cacheInfoCard
                                Layout.fillWidth: true
                                radius: 16
                                color: rootWindow.secondaryBgCol
                                border.width: 1
                                border.color: rootWindow.strokeCol
                                implicitHeight: cacheInfoColumn.implicitHeight + 28

                                ColumnLayout {
                                    id: cacheInfoColumn
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    spacing: 12

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 10

                                        Rectangle {
                                            Layout.preferredWidth: 10
                                            Layout.preferredHeight: 10
                                            radius: 5
                                            color: String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) === "error"
                                                   ? "#FB7185"
                                                   : (String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) === "checking"
                                                      || String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) === "clearing"
                                                      ? rootWindow.accentCol
                                                      : (Boolean(rootWindow.readProp("mediaCache", "cacheAvailable", false)) ? "#4ADE80" : rootWindow.mutedCol))
                                            opacity: 0.9
                                        }

                                        Label {
                                            text: rootWindow.cacheStatusLabel()
                                            color: rootWindow.textCol
                                            font.family: rootWindow.fontFam
                                            font.pixelSize: rootWindow.uiPx(1.0, 15)
                                            font.bold: true
                                            Layout.fillWidth: true
                                        }

                                        Rorno.LoadingIndicator {
                                            tokens: rootWindow.designTokens
                                            running: String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) === "checking"
                                                     || String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) === "clearing"
                                            visible: running
                                            implicitWidth: 24
                                            implicitHeight: 24
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 12

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 3
                                            Label {
                                                text: rootWindow.formatCacheSize(rootWindow.readProp("mediaCache", "totalSizeBytes", 0))
                                                color: rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(1.45, 22)
                                                font.bold: true
                                            }
                                            Label {
                                                text: "ЗАНЯТО НА ДИСКЕ"
                                                color: rootWindow.mutedCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.72, 10)
                                                font.bold: true
                                            }
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 1
                                            Layout.preferredHeight: 42
                                            color: rootWindow.strokeCol
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 3
                                            Label {
                                                text: String(rootWindow.readProp("mediaCache", "cachedFileCount", 0))
                                                color: rootWindow.textCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(1.45, 22)
                                                font.bold: true
                                            }
                                            Label {
                                                text: "ФАЙЛОВ"
                                                color: rootWindow.mutedCol
                                                font.family: rootWindow.fontFam
                                                font.pixelSize: rootWindow.uiPx(0.72, 10)
                                                font.bold: true
                                            }
                                        }
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: String(rootWindow.readProp("mediaCache", "rootDir", ""))
                                        color: rootWindow.mutedCol
                                        font.family: rootWindow.fontFam
                                        font.pixelSize: rootWindow.uiPx(0.8, 11)
                                        elide: Text.ElideMiddle
                                        wrapMode: Text.NoWrap
                                        Accessible.name: "Расположение кэша"
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        TouchButton {
                                            text: "Обновить"
                                            Layout.fillWidth: true
                                            bg: rootWindow.pillBgCol
                                            enabled: String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) !== "checking"
                                                     && String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) !== "clearing"
                                            onClicked: rootWindow.callMethod("mediaCache", "refresh", [])
                                        }

                                        TouchButton {
                                            text: "Очистить кэш"
                                            Layout.fillWidth: true
                                            bg: rootWindow.accentCol
                                            fg: "#FFFFFF"
                                            enabled: String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) !== "checking"
                                                     && String(rootWindow.readProp("mediaCache", "cacheStatus", "checking")) !== "clearing"
                                            onClicked: rootWindow.callMethod("mediaCache", "clearCache", [])
                                        }
                                    }
                                }
                            }

                            Timer {
                                interval: 8000
                                repeat: true
                                running: rootWindow.currentTab === 3
                                onTriggered: rootWindow.callMethod("mediaCache", "refresh", [])
                            }
                        }

                        // 6. О приложении
                        SectionCard {
                            id: aboutSectionCard
                            cardIndex: 6
                            sectionTitle: "О приложении"
                            sectionSubtitle: "Версия, лицензия и быстрые ссылки"

                            Label {
                                text: "Rorno (Rule34App) • Клиент для rule34.xxx\nПлатформа: Qt Quick / QML • Лицензия: MIT"
                                color: rootWindow.mutedCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.94, 14)
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                TouchButton {
                                    text: "rule34.xxx"
                                    Layout.fillWidth: true
                                    bg: rootWindow.pillBgCol
                                    onClicked: Qt.openUrlExternally("https://rule34.xxx")
                                }

                                TouchButton {
                                    text: "GitHub"
                                    Layout.fillWidth: true
                                    bg: rootWindow.pillBgCol
                                    onClicked: Qt.openUrlExternally("https://github.com")
                                }
                            }
                        }
                    }
                }

                Rorno.Dashboard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    tokens: rootWindow.designTokens
                    recentMedia: rootWindow.dashboardRecentMedia
                    recentActions: rootWindow.dashboardRecentActions
                    lastPlayback: rootWindow.dashboardLastPlayback
                    hiddenWidgets: rootWindow.dashboardHiddenWidgets
                    favoriteCount: rootWindow.favoritesList.length
                    cacheFileCount: Number(rootWindow.readProp("mediaCache", "cachedFileCount", 0))
                    cacheSizeText: rootWindow.formatCacheSize(rootWindow.readProp("mediaCache", "totalSizeBytes", 0))
                    cacheStatusText: rootWindow.cacheStatusLabel()
                    cacheBusy: ["checking", "clearing"].indexOf(String(rootWindow.readProp("mediaCache", "cacheStatus", "checking"))) >= 0
                    programStatusText: rootWindow.dashboardProgramStatus
                    programStatusColor: rootWindow.dashboardProgramStatusColor
                    onNavigationRequested: function(tab) { rootWindow.currentTab = tab }
                    onSearchRequested: function(query) {
                        rootWindow.triggerSearch(query, 0)
                        rootWindow.currentTab = 0
                        appRoot.forceActiveFocus()
                    }
                    onMediaRequested: function(media, positionMs) {
                        rootWindow.openDashboardMedia(media, positionMs)
                    }
                    onActionRequested: function(action) {
                        if (action.kind === "search") {
                            rootWindow.triggerSearch(action.query || "", 0)
                            rootWindow.currentTab = 0
                        } else if (action.kind === "favorite") {
                            rootWindow.currentTab = 1
                        }
                    }
                    onCacheRefreshRequested: rootWindow.callMethod("mediaCache", "refresh", [])
                    onWidgetVisibilityRequested: function(widget, visible) {
                        rootWindow.callMethod("settingsManager", "setDashboardWidgetVisible", [widget, visible])
                    }
                }
            }

            Connections {
                target: rootWindow
                function onCurrentTabChanged() {
                    tabSwitchAnim.restart()
                }
            }

            ParallelAnimation {
                id: tabSwitchAnim
                NumberAnimation {
                    target: mainStack
                    property: "opacity"
                    from: 0.0
                    to: 1.0
                    duration: rootWindow.animNormal
                    easing.type: rootWindow.easingOut
                }
                NumberAnimation {
                    target: mainStack
                    property: "scale"
                    from: 0.985
                    to: 1.0
                    duration: rootWindow.animNormal
                    easing.type: rootWindow.easingOut
                }
            }
        }

        Rectangle {
            id: desktopSidebar
            z: 10
            visible: rootWindow.authUnlocked && rootWindow.welcomeDismissed && !rootWindow.viewerOpen
            x: 16
            y: 16
            width: rootWindow.sidebarWidth
            height: parent.height - 32
            radius: rootWindow.designTokens.radiusCard
            color: rootWindow.secondaryBgCol
            border.width: 1
            border.color: rootWindow.strokeCol
            clip: true
            Behavior on width {
                NumberAnimation { duration: rootWindow.animNormal; easing.type: rootWindow.easingOut }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    Rectangle {
                        id: appLogoBadge
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        radius: 14
                        color: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                       rootWindow.accentCol.b, 0.12)
                        clip: true

                        Image {
                            anchors.centerIn: parent
                            source: "qrc:/qt/qml/Rule34App/assets/Rorno.png"
                            sourceSize.width: 40
                            sourceSize.height: 40
                            width: 40
                            height: 40
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }
                    }

                    Label {
                        visible: !rootWindow.effectiveSidebarCompact
                        text: "Rorno"
                        color: rootWindow.textCol
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(1.16, 17)
                        font.bold: true
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: rootWindow.strokeCol
                    opacity: 0.7
                }

                Repeater {
                    model: rootWindow.navigationItems
                    delegate: TouchButton {
                        id: sidebarNavButton
                        required property var modelData
                        readonly property bool selected: rootWindow.currentTab === sidebarNavButton.modelData.idx
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radiusSize: 13
                        leftPadding: rootWindow.effectiveSidebarCompact ? 0 : 12
                        rightPadding: rootWindow.effectiveSidebarCompact ? 0 : 10
                        bg: sidebarNavButton.selected
                            ? Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                      rootWindow.accentCol.b, 0.13)
                            : (sidebarNavButton.hovered ? rootWindow.pillBgCol : "transparent")
                        borderColor: sidebarNavButton.selected
                            ? Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                      rootWindow.accentCol.b, 0.22) : "transparent"
                        Accessible.name: sidebarNavButton.modelData.label
                        ToolTip.visible: hovered && rootWindow.effectiveSidebarCompact
                        ToolTip.text: sidebarNavButton.modelData.label
                        onClicked: rootWindow.currentTab = sidebarNavButton.modelData.idx

                        contentItem: RowLayout {
                            spacing: rootWindow.effectiveSidebarCompact ? 0 : 12

                            Item {
                                visible: rootWindow.effectiveSidebarCompact
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.preferredWidth: 3
                                Layout.preferredHeight: 26
                                radius: width / 2
                                color: sidebarNavButton.selected ? rootWindow.accentCol : "transparent"
                            }

                            Rorno.VectorIcon {
                                kind: sidebarNavButton.modelData.iconKind
                                iconColor: sidebarNavButton.selected ? rootWindow.accentCol : rootWindow.mutedCol
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Label {
                                visible: !rootWindow.effectiveSidebarCompact
                                text: sidebarNavButton.modelData.label
                                color: sidebarNavButton.selected ? rootWindow.textCol : rootWindow.mutedCol
                                font.family: rootWindow.fontFam
                                font.pixelSize: rootWindow.uiPx(0.94, 14)
                                font.bold: sidebarNavButton.selected
                                Layout.fillWidth: true
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            Item {
                                visible: rootWindow.effectiveSidebarCompact
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                TouchButton {
                    visible: !rootWindow.effectiveSidebarCompact
                    text: "Свернуть меню"
                    Layout.fillWidth: true
                    implicitHeight: 42
                    bg: rootWindow.pillBgCol
                    Accessible.name: "Свернуть или развернуть меню"
                    onClicked: rootWindow.toggleSidebar()
                }
                Rorno.IconButton {
                    visible: rootWindow.effectiveSidebarCompact
                    Layout.alignment: Qt.AlignHCenter
                    tokens: rootWindow.designTokens
                    iconName: "next"
                    tooltipText: "Развернуть меню"
                    accessibleLabel: tooltipText
                    bg: rootWindow.pillBgCol
                    implicitWidth: 42
                    implicitHeight: 42
                    onClicked: rootWindow.toggleSidebar()
                }

                TouchButton {
                    visible: !rootWindow.effectiveSidebarCompact
                    text: "Заблокировать"
                    Layout.fillWidth: true
                    implicitHeight: 42
                    bg: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                rootWindow.accentCol.b, 0.16)
                    Accessible.name: "Заблокировать приложение"
                    onClicked: rootWindow.lockAppNow()
                }
                Rorno.IconButton {
                    visible: rootWindow.effectiveSidebarCompact
                    Layout.alignment: Qt.AlignHCenter
                    tokens: rootWindow.designTokens
                    iconName: "lock"
                    tooltipText: "Заблокировать приложение"
                    accessibleLabel: tooltipText
                    bg: Qt.rgba(rootWindow.accentCol.r, rootWindow.accentCol.g,
                                rootWindow.accentCol.b, 0.16)
                    implicitWidth: 42
                    implicitHeight: 42
                    onClicked: rootWindow.lockAppNow()
                }
            }
        }

        // ---------- Fullscreen viewer ----------
        Rectangle {
            id: fullViewerOverlay
            anchors.fill: parent
            z: 50
            visible: rootWindow.viewerOpen
            color: "#000000"
            clip: true

            HoverHandler {
                enabled: rootWindow.viewerOpen && !rootWindow.viewerScreenLocked
                onPointChanged: {
                    rootWindow.hudVisible = true
                    const timeoutMs = Number(rootWindow.readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
                    rootWindow.callMethod("animationController", "startHudTimer", [timeoutMs])
                }
            }

            opacity: rootWindow.viewerOpen ? 1.0 : 0.0
            scale: rootWindow.viewerOpen ? 1.0 : 0.96

            Behavior on opacity {
                NumberAnimation {
                    duration: rootWindow.viewerOpen ? 240 : 180
                    easing.type: rootWindow.viewerOpen ? rootWindow.easingOut : Easing.InQuad
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: rootWindow.viewerOpen ? 240 : 180
                    easing.type: rootWindow.viewerOpen ? rootWindow.easingOut : Easing.InQuad
                }
            }

            ParallelAnimation {
                id: viewerSlideAnim
                property int direction: 1
                NumberAnimation {
                    target: viewerContentTranslate
                    property: "x"
                    from: viewerSlideAnim.direction * 40
                    to: 0
                    duration: 220
                    easing.type: rootWindow.easingOut
                }
                NumberAnimation {
                    target: viewerContentWrap
                    property: "opacity"
                    from: 0.5
                    to: 1.0
                    duration: 220
                    easing.type: rootWindow.easingOut
                }
            }

            Item {
                id: viewerContentWrap
                anchors.fill: parent
                transform: Translate { id: viewerContentTranslate; x: 0 }

                Item {
                    id: photoStage
                    anchors.fill: parent
                    visible: rootWindow.viewerHasImage
                    readonly property bool isZoomed: viewerImage.scale > 1.04 || scaleAnim.running

                    function clampPan() {
                        const s = viewerImage.scale
                        if (s <= 1.005) {
                            viewerImage.x = 0
                            viewerImage.y = 0
                            return
                        }
                        const maxX = Math.max(0, (photoStage.width * s - photoStage.width) * 0.5)
                        const maxY = Math.max(0, (photoStage.height * s - photoStage.height) * 0.5)
                        viewerImage.x = Math.max(-maxX, Math.min(maxX, viewerImage.x))
                        viewerImage.y = Math.max(-maxY, Math.min(maxY, viewerImage.y))
                    }

                    function animateTo(targetScale, targetX, targetY) {
                        scaleAnim.stop()
                        panXAnim.stop()
                        panYAnim.stop()
                        scaleAnim.to = targetScale
                        panXAnim.to = targetX
                        panYAnim.to = targetY
                        scaleAnim.start()
                        panXAnim.start()
                        panYAnim.start()
                    }

                    function resetPhotoTransform() {
                        scaleAnim.stop()
                        panXAnim.stop()
                        panYAnim.stop()
                        viewerImage.scale = 1.0
                        viewerImage.x = 0
                        viewerImage.y = 0
                    }

                    NumberAnimation {
                        id: scaleAnim
                        target: viewerImage
                        property: "scale"
                        duration: 220
                        easing.type: rootWindow.easingOut
                        onFinished: {
                            if (viewerImage.scale <= 1.04) {
                                viewerImage.scale = 1.0
                                viewerImage.x = 0
                                viewerImage.y = 0
                            }
                        }
                    }

                    NumberAnimation {
                        id: panXAnim
                        target: viewerImage
                        property: "x"
                        duration: 220
                        easing.type: rootWindow.easingOut
                    }

                    NumberAnimation {
                        id: panYAnim
                        target: viewerImage
                        property: "y"
                        duration: 220
                        easing.type: rootWindow.easingOut
                    }

                    AnimatedImage {
                        id: viewerImage
                        width: photoStage.width
                        height: photoStage.height
                        x: 0
                        y: 0
                        rotation: rootWindow.viewerRotation
                        source: rootWindow.viewerHasImage
                            ? rootWindow.mediaSourceForUrl(rootWindow.viewerMediaUrl)
                            : ""
                        fillMode: Image.PreserveAspectFit
                        playing: rootWindow.viewerIsGif && rootWindow.viewerOpen
                                 && !rootWindow.viewerScreenLocked && !rootWindow.viewerMediaPaused
                        onStatusChanged: {
                            if (status === Image.Error) {
                                rootWindow.viewerImageError = "Не удалось загрузить GIF-файл."
                            } else if (status === Image.Ready) {
                                rootWindow.viewerImageError = ""
                            }
                        }
                        loops: rootWindow.viewerIsGif
                               && Boolean(rootWindow.readProp("settingsManager", "loopVideos", true))
                               ? Animation.Infinite : 1
                        asynchronous: true
                        cache: true
                        sourceSize.width: 2048
                        sourceSize.height: 2048
                        transformOrigin: Item.Center
                        scale: 1.0
                    }

                    PinchHandler {
                        id: photoPinch
                        target: null
                        enabled: !rootWindow.viewerScreenLocked
                        minimumScale: 1.0
                        maximumScale: 4.0
                        property real startScale: 1.0
                        property real startX: 0
                        property real startY: 0

                        onActiveChanged: {
                            if (active) {
                                scaleAnim.stop()
                                panXAnim.stop()
                                panYAnim.stop()
                                startScale = viewerImage.scale
                                startX = viewerImage.x
                                startY = viewerImage.y
                            } else {
                                if (viewerImage.scale <= 1.04) {
                                    photoStage.resetPhotoTransform()
                                } else {
                                    const clampedS = Math.max(1.0, Math.min(4.0, viewerImage.scale))
                                    const maxX = Math.max(0, (photoStage.width * clampedS - photoStage.width) * 0.5)
                                    const maxY = Math.max(0, (photoStage.height * clampedS - photoStage.height) * 0.5)
                                    const clampedX = Math.max(-maxX, Math.min(maxX, viewerImage.x))
                                    const clampedY = Math.max(-maxY, Math.min(maxY, viewerImage.y))
                                    photoStage.animateTo(clampedS, clampedX, clampedY)
                                }
                            }
                        }

                        onActiveScaleChanged: {
                            if (!active) return
                            const rawScale = startScale * activeScale
                            const nextS = Math.max(1.0, Math.min(4.0, rawScale))
                            viewerImage.scale = nextS
                            if (nextS <= 1.04) {
                                viewerImage.x = 0
                                viewerImage.y = 0
                            } else {
                                viewerImage.x = startX + translation.x
                                viewerImage.y = startY + translation.y
                                photoStage.clampPan()
                            }
                        }

                        onTranslationChanged: {
                            if (!active || viewerImage.scale <= 1.04) return
                            viewerImage.x = startX + translation.x
                            viewerImage.y = startY + translation.y
                            photoStage.clampPan()
                        }
                    }

                    DragHandler {
                        id: photoPanDrag
                        target: null
                        enabled: !rootWindow.viewerScreenLocked && photoStage.isZoomed && !photoPinch.active
                        property real panOriginX: 0
                        property real panOriginY: 0

                        onActiveChanged: {
                            if (active) {
                                panXAnim.stop()
                                panYAnim.stop()
                                panOriginX = viewerImage.x
                                panOriginY = viewerImage.y
                            } else {
                                photoStage.clampPan()
                            }
                        }

                        onTranslationChanged: {
                            if (active) {
                                viewerImage.x = panOriginX + translation.x
                                viewerImage.y = panOriginY + translation.y
                                photoStage.clampPan()
                            }
                        }
                    }

                    Connections {
                        target: rootWindow
                        function onViewerZoomStepRequested(factor) {
                            const nextScale = Math.max(1.0, Math.min(4.0, viewerImage.scale * factor))
                            if (nextScale <= 1.04) photoStage.resetPhotoTransform()
                            else photoStage.animateTo(nextScale, viewerImage.x, viewerImage.y)
                        }
                        function onViewerZoomResetRequested() {
                            photoStage.resetPhotoTransform()
                        }
                    }

                    WheelHandler {
                        enabled: !rootWindow.viewerScreenLocked
                        onWheel: function(event) {
                            const factor = event.angleDelta.y > 0 ? 1.18 : 0.84
                            const nextS = viewerImage.scale * factor
                            if (nextS <= 1.04) {
                                photoStage.resetPhotoTransform()
                            } else {
                                const clampedS = Math.max(1.0, Math.min(4.0, nextS))
                                scaleAnim.stop()
                                viewerImage.scale = clampedS
                                photoStage.clampPan()
                            }
                        }
                    }

                    TapHandler {
                        enabled: !rootWindow.viewerScreenLocked
                        onSingleTapped: rootWindow.toggleHud()
                        onDoubleTapped: function(eventPoint) {
                            if (photoStage.isZoomed) {
                                photoStage.resetPhotoTransform()
                            } else {
                                const targetS = 2.2
                                const cx = photoStage.width * 0.5
                                const cy = photoStage.height * 0.5
                                const rawX = (cx - eventPoint.position.x) * (targetS - 1.0)
                                const rawY = (cy - eventPoint.position.y) * (targetS - 1.0)
                                const maxX = Math.max(0, (photoStage.width * targetS - photoStage.width) * 0.5)
                                const maxY = Math.max(0, (photoStage.height * targetS - photoStage.height) * 0.5)
                                const targetX = Math.max(-maxX, Math.min(maxX, rawX))
                                const targetY = Math.max(-maxY, Math.min(maxY, rawY))
                                photoStage.animateTo(targetS, targetX, targetY)
                            }
                        }
                    }
                }

                Loader {
                    id: videoLoader
                    anchors.fill: parent
                    active: rootWindow.viewerOpen
                            && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                            && rootWindow.viewerHasMedia

                    sourceComponent: Item {
                        id: videoStage
                        property alias player: mediaPlayer
                        property alias audioOut: playerAudioOut
                        property bool fastForwardHeld: false
                        property string mediaError: ""
                        Component.onCompleted: {
                            rootWindow.activeVideoPlayer = mediaPlayer
                            rootWindow.activeVideoAudioOut = playerAudioOut
                        }
                        onFastForwardHeldChanged: rootWindow.fastForwardActive = fastForwardHeld

                        Connections {
                            target: rootWindow
                            function onReleaseVideoFastForwardRequested() {
                                videoStage.releaseFastForward()
                            }
                        }

                        readonly property string currentSource: {
                            if (!rootWindow.viewerPost
                                    || (!rootWindow.viewerIsVideo && !rootWindow.viewerIsAudio)) return ""
                            const rawUrl = rootWindow.viewerPost.fileUrl || ""
                            return rootWindow.mediaSourceForUrl(rawUrl)
                        }
                        readonly property bool autoplayEnabled: Boolean(
                            rootWindow.readProp("settingsManager", "fullscreenAutoplay", true)
                        )
                        readonly property int seekStepMs: rootWindow.seekStepSec * 1000
                        property string pendingAutoplaySource: ""

                        function setFastForward(activeHold) {
                            const wasFastForward = videoStage.fastForwardHeld
                            if (activeHold) {
                                if (rootWindow.viewerScreenLocked) return
                                videoStage.fastForwardHeld = true
                                mediaPlayer.playbackRate = 2.0
                                if (mediaPlayer.playbackState !== MediaPlayer.PlayingState) {
                                    mediaPlayer.play()
                                }
                                rootWindow.showViewerOsd("Скорость 2×")
                            } else {
                                videoStage.fastForwardHeld = false
                                mediaPlayer.playbackRate = 1.0
                                if (wasFastForward && rootWindow.viewerOpen) {
                                    rootWindow.showViewerOsd("Скорость 1×")
                                }
                            }
                        }

                        function releaseFastForward() {
                            setFastForward(false)
                        }

                        function startIfAutoplayAllowed() {
                            if (!rootWindow.viewerOpen
                                    || (!rootWindow.viewerIsVideo && !rootWindow.viewerIsAudio)
                                    || !rootWindow.authUnlocked) return
                            if (!videoStage.autoplayEnabled) return
                            if (currentSource.length === 0) return
                            if (mediaPlayer.playbackState !== MediaPlayer.PlayingState) {
                                mediaPlayer.play()
                            }
                        }

                        onCurrentSourceChanged: {
                            releaseFastForward()
                            mediaError = ""
                            autoplayRetryTimer.stop()
                            mediaPlayer.stop()
                            seekSlider.value = 0
                            pendingAutoplaySource = currentSource
                            if (currentSource.length > 0 && videoStage.autoplayEnabled) {
                                autoplayRetryTimer.restart()
                            }
                        }

                        Timer {
                            id: autoplayRetryTimer
                            interval: 90
                            repeat: false
                            onTriggered: {
                                if (videoStage.pendingAutoplaySource === videoStage.currentSource
                                        && videoStage.currentSource.length > 0) {
                                    videoStage.startIfAutoplayAllowed()
                                }
                            }
                        }

                        MediaPlayer {
                            id: mediaPlayer
                            source: videoStage.currentSource
                            playbackRate: videoStage.fastForwardHeld ? 2.0 : rootWindow.videoSpeedRate
                            loops: rootWindow.viewerIsVideo
                                   && Boolean(rootWindow.readProp("settingsManager", "loopVideos", true))
                                   ? MediaPlayer.Infinite
                                   : 1

                            onMediaStatusChanged: {
                                if (mediaStatus === MediaPlayer.InvalidMedia) {
                                    videoStage.mediaError = errorString.length > 0
                                        ? errorString : "Не удалось открыть медиафайл."
                                }
                                if (mediaStatus === MediaPlayer.EndOfMedia
                                        && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)) {
                                    const stored = rootWindow.dashboardLastPlayback
                                    const currentId = String(rootWindow.viewerPost.id || rootWindow.viewerPost.fileUrl || "")
                                    if (String(stored.id || "") === currentId) {
                                        const manager = rootWindow.resolveCtx("settingsManager")
                                        if (manager) manager.dashboardLastPlayback = ({})
                                    }
                                }
                                if (mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia) {
                                    if (rootWindow.pendingPlaybackPositionMs > 0
                                            && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)) {
                                        const resumePosition = rootWindow.pendingPlaybackPositionMs
                                        const seekLimit = duration > 0 ? Math.max(0, duration - 1000) : resumePosition
                                        mediaPlayer.setPosition(Math.min(resumePosition, seekLimit))
                                        rootWindow.pendingPlaybackPositionMs = 0
                                    }
                                }
                                if ((mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia)
                                        && videoStage.autoplayEnabled
                                        && videoStage.pendingAutoplaySource === videoStage.currentSource
                                        && rootWindow.viewerOpen
                                        && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                                        && rootWindow.authUnlocked) {
                                    autoplayRetryTimer.stop()
                                    videoStage.startIfAutoplayAllowed()
                                }
                            }
                            onErrorOccurred: function(error, errorString) {
                                videoStage.mediaError = String(errorString || "Не удалось воспроизвести медиафайл.")
                            }

                            audioOutput: AudioOutput {
                                id: playerAudioOut
                                muted: Boolean(rootWindow.readProp("settingsManager", "startMuted", false))
                                volume: 0.0
                            }

                            onPlaybackStateChanged: function() {
                                if (playbackState === MediaPlayer.PlayingState
                                        && mediaPlayer.hasAudio
                                        && !playerAudioOut.muted) {
                                    audioFadeIn.from = playerAudioOut.volume
                                    audioFadeIn.to = rootWindow.currentVolumePercent / 100.0
                                    audioFadeIn.restart()
                                } else if (playbackState !== MediaPlayer.PlayingState) {
                                    audioFadeIn.stop()
                                    if (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio) {
                                        rootWindow.persistDashboardPlayback(mediaPlayer.position, mediaPlayer.duration)
                                    }
                                }
                            }

                            videoOutput: videoOutputItem

                            Component.onDestruction: {
                                videoStage.releaseFastForward()
                                autoplayRetryTimer.stop()
                                if (rootWindow.activeVideoPlayer === mediaPlayer) {
                                    rootWindow.activeVideoPlayer = null
                                }
                                if (rootWindow.activeVideoAudioOut === playerAudioOut) {
                                    rootWindow.activeVideoAudioOut = null
                                }
                                stop()
                                source = ""
                            }
                        }

                        NumberAnimation {
                            id: audioFadeIn
                            target: playerAudioOut
                            property: "volume"
                            from: 0.0
                            to: rootWindow.currentVolumePercent / 100.0
                            duration: 500
                            easing.type: Easing.OutCubic
                        }

                        VideoOutput {
                            id: videoOutputItem
                            anchors.fill: parent
                            fillMode: VideoOutput.PreserveAspectFit
                            visible: rootWindow.viewerIsVideo
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width - 40, 360)
                            height: audioStatusColumn.implicitHeight + 36
                            radius: 20
                            color: "#D9111114"
                            border.width: 1
                            border.color: "#5529292F"
                            visible: rootWindow.viewerIsAudio && videoStage.mediaError.length === 0

                            Column {
                                id: audioStatusColumn
                                anchors.centerIn: parent
                                width: parent.width - 32
                                spacing: 8

                                Label {
                                    width: parent.width
                                    text: "Аудио"
                                    color: "#FFFFFF"
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(1.3, 21)
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                Label {
                                    width: parent.width
                                    text: mediaPlayer.hasAudio
                                          ? "Аудиодорожка обнаружена"
                                          : (mediaPlayer.mediaStatus === MediaPlayer.LoadedMedia
                                             || mediaPlayer.mediaStatus === MediaPlayer.BufferedMedia
                                             ? "Аудиодорожка не обнаружена"
                                             : "Загрузка аудио...")
                                    color: "#CFFFFFFF"
                                    font.family: rootWindow.fontFam
                                    font.pixelSize: rootWindow.uiPx(0.92, 14)
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.Wrap
                                }
                            }
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width - 40, 520)
                            height: mediaErrorColumn.implicitHeight + 32
                            radius: rootWindow.designTokens.radiusDialog
                            color: rootWindow.designTokens.surface
                            border.width: 1
                            border.color: "#FF6B6B"
                            visible: videoStage.mediaError.length > 0

                            ColumnLayout {
                                id: mediaErrorColumn
                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 10

                                Label {
                                    text: "Не удалось воспроизвести файл"
                                    color: rootWindow.designTokens.textPrimary
                                    font.family: rootWindow.designTokens.fontFamily
                                    font.pixelSize: rootWindow.designTokens.fontSection
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.fillWidth: true
                                }

                                Label {
                                    id: mediaErrorLabel
                                    Layout.fillWidth: true
                                    text: videoStage.mediaError
                                    color: rootWindow.designTokens.textSecondary
                                    font.family: rootWindow.designTokens.fontFamily
                                    font.pixelSize: rootWindow.designTokens.fontBody
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.Wrap
                                }

                                Rorno.SecondaryButton {
                                    Layout.alignment: Qt.AlignHCenter
                                    tokens: rootWindow.designTokens
                                    text: "Повторить"
                                    onClicked: {
                                        videoStage.mediaError = ""
                                        mediaPlayer.stop()
                                        mediaPlayer.play()
                                    }
                                }
                            }
                        }

                        Rorno.VideoSeekOverlay {
                            id: videoSeekOverlay
                            anchors.fill: parent
                            enabled: rootWindow.viewerIsVideo && !rootWindow.viewerScreenLocked
                            seekStepMs: videoStage.seekStepMs
                            currentPositionMs: mediaPlayer.position
                            durationMs: mediaPlayer.duration
                            canSeek: mediaPlayer.seekable
                            onSingleTapRequested: rootWindow.toggleHud()
                            onSeekRequested: function(newPosMs) {
                                mediaPlayer.setPosition(newPosMs)
                                rootWindow.showViewerOsd("Позиция " + rootWindow.formatTime(newPosMs))
                            }
                            onSpeedHoldChanged: function(holding) {
                                videoStage.setFastForward(Boolean(holding))
                            }
                        }

                        Connections {
                            target: rootWindow
                            function onViewerSeekFeedbackRequested(deltaMs) {
                                videoSeekOverlay.showSeekFeedback(deltaMs)
                            }
                            function onViewerVolumeOverrideRequested() {
                                audioFadeIn.stop()
                            }
                        }

                        Rorno.TimelineScrubPreview {
                            id: scrubPreview
                            z: 30
                            videoSource: videoStage.currentSource
                            active: !rootWindow.viewerScreenLocked && (seekSlider.pressed || seekHover.hovered)
                            previewPositionMs: {
                                if (seekSlider.pressed) return Math.round(seekSlider.value)
                                const fraction = Math.max(0, Math.min(1,
                                    (seekHover.point.position.x - seekSlider.leftPadding)
                                    / Math.max(1, seekSlider.availableWidth)))
                                return Math.round(seekSlider.from + fraction * (seekSlider.to - seekSlider.from))
                            }
                            handleX: {
                                const point = seekSlider.mapToItem(videoStage,
                                    seekSlider.leftPadding
                                    + seekSlider.visualPosition * Math.max(0, seekSlider.availableWidth - 22) + 11,
                                    seekSlider.height / 2)
                                return point.x
                            }
                            requestedY: seekSlider.mapToItem(videoStage, 0, 0).y - height - 10
                            surfaceCol: rootWindow.surfaceCol
                            textCol: "#FFFFFF"
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 40, 480)
                    height: gifErrorColumn.implicitHeight + 36
                    radius: rootWindow.designTokens.radiusDialog
                    color: rootWindow.designTokens.surface
                    border.width: 1
                    border.color: "#FF6B6B"
                    visible: rootWindow.viewerOpen && rootWindow.viewerIsGif
                             && rootWindow.viewerImageError.length > 0

                    ColumnLayout {
                        id: gifErrorColumn
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 8

                        Label {
                            text: "Не удалось загрузить файл"
                            color: rootWindow.designTokens.textPrimary
                            font.family: rootWindow.designTokens.fontFamily
                            font.pixelSize: rootWindow.designTokens.fontSection
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            Layout.fillWidth: true
                        }

                        Label {
                            text: rootWindow.viewerImageError
                            color: rootWindow.designTokens.textSecondary
                            font.family: rootWindow.designTokens.fontFamily
                            font.pixelSize: rootWindow.designTokens.fontBody
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 48, 360)
                    visible: rootWindow.viewerOpen && !rootWindow.viewerHasMedia
                    spacing: 8

                    Label {
                        text: "Медиафайл недоступен"
                        color: "#FFFFFF"
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(1.15, 18)
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        Layout.fillWidth: true
                    }

                    Label {
                        text: "У записи отсутствует URL файла."
                        color: "#B8FFFFFF"
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.9, 14)
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                }

                // 2x speed pill badge at top-center while holding video
            Rectangle {
                id: speedBadge
                z: 65
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: rootWindow.hudVisible ? 78 : 18
                height: 36
                width: speedBadgeRow.implicitWidth + 22
                radius: 18
                color: "#D90B0B0D"
                border.width: 1
                border.color: rootWindow.accentCol
                visible: rootWindow.viewerOpen && rootWindow.viewerIsVideo && rootWindow.fastForwardActive && !rootWindow.viewerScreenLocked
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 120; easing.type: rootWindow.easingOut } }

                RowLayout {
                    id: speedBadgeRow
                    anchors.centerIn: parent
                    spacing: 6

                    Label {
                        text: "2x"
                        color: rootWindow.accentCol
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.95, 14)
                        font.bold: true
                    }

                    Label {
                        text: ">>"
                        color: "#FFFFFF"
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.92, 14)
                        font.bold: true
                    }
                }
            }

            Rectangle {
                id: volumeOsd
                z: 75
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: rootWindow.hudVisible ? 118 : 28
                width: 300
                height: 62
                radius: 20
                color: "#E6111114"
                border.width: 1
                border.color: "#5529292F"
                visible: rootWindow.viewerOpen
                         && (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                         && rootWindow.vp !== null
                         && rootWindow.vp.hasAudio
                         && rootWindow.volumeOsdVisible
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutCubic } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Label {
                        text: rootWindow.vAudioOut && rootWindow.vAudioOut.muted ? "Без звука" : "Громкость"
                        color: "#FFFFFF"
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.88, 13)
                        font.bold: true
                    }

                    TouchSlider {
                        id: volumeOsdSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 1
                        stepSize: 0.01
                        value: rootWindow.currentVolumePercent / 100.0
                        Accessible.name: "Громкость"
                        onMoved: function() { rootWindow.setVolumePercent(value * 100) }
                    }

                    Label {
                        text: rootWindow.currentVolumePercent + "%"
                        color: "#FFFFFF"
                        font.family: rootWindow.fontFam
                        font.pixelSize: rootWindow.uiPx(0.9, 14)
                        font.bold: true
                        horizontalAlignment: Text.AlignRight
                        Layout.preferredWidth: 42
                    }
                }
            }

            Rectangle {
                id: viewerOsd
                z: 80
                anchors.centerIn: parent
                width: Math.min(parent.width - 32, viewerOsdLabel.implicitWidth + 44)
                height: 52
                radius: rootWindow.designTokens.radiusPill
                color: "#E6111114"
                border.width: 1
                border.color: Qt.rgba(rootWindow.designTokens.accent.r,
                                      rootWindow.designTokens.accent.g,
                                      rootWindow.designTokens.accent.b, 0.42)
                visible: rootWindow.viewerOpen && rootWindow.viewerOsdVisible
                         && !rootWindow.viewerScreenLocked
                opacity: visible ? 1.0 : 0.0
                scale: visible ? 1.0 : 0.96
                Behavior on opacity { NumberAnimation { duration: rootWindow.animFast; easing.type: rootWindow.easingOut } }
                Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: rootWindow.easingOut } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 4
                        Layout.preferredHeight: 20
                        radius: 2
                        color: rootWindow.designTokens.accent
                    }

                    Label {
                        id: viewerOsdLabel
                        Layout.fillWidth: true
                        text: rootWindow.viewerOsdMessage
                        color: rootWindow.designTokens.textPrimary
                        font.family: rootWindow.designTokens.fontFamily
                        font.pixelSize: rootWindow.designTokens.fontBody
                        font.bold: true
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            Rorno.LoadingIndicator {
                id: vidBusyIndicator
                tokens: rootWindow.designTokens
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -14
                readonly property bool shouldRun: rootWindow.viewerOpen
                        && rootWindow.viewerImageError.length === 0
                        && ((rootWindow.viewerIsGif && viewerImage.status === Image.Loading)
                            || (rootWindow.vp !== null
                                && (rootWindow.vp.mediaStatus === MediaPlayer.LoadingMedia
                                    || rootWindow.vp.mediaStatus === MediaPlayer.BufferingMedia)))
                running: shouldRun
                opacity: shouldRun ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: rootWindow.animNormal; easing.type: rootWindow.easingOut } }
            }

            Label {
                anchors.horizontalCenter: vidBusyIndicator.horizontalCenter
                anchors.top: vidBusyIndicator.bottom
                anchors.topMargin: 8
                visible: vidBusyIndicator.shouldRun
                text: rootWindow.viewerIsGif ? "Загрузка GIF…"
                        : (rootWindow.vp && rootWindow.vp.mediaStatus === MediaPlayer.BufferingMedia
                           ? "Буферизация…" : "Загрузка медиа…")
                color: rootWindow.designTokens.textPrimary
                font.family: rootWindow.designTokens.fontFamily
                font.pixelSize: rootWindow.designTokens.fontBody
            }

            // Navigation swipes in viewer
            DragHandler {
                id: viewerDrag
                target: null
                enabled: rootWindow.viewerOpen
                         && rootWindow.authUnlocked
                         && !rootWindow.viewerScreenLocked
                         && !rootWindow.fastForwardActive
                         && !(seekSlider && seekSlider.pressed)
                         && !photoPinch.active
                         && (rootWindow.viewerIsVideo || !photoStage.isZoomed)
                property real lastDx: 0
                property real lastDy: 0

                onTranslationChanged: {
                    lastDx = translation.x
                    lastDy = translation.y
                }

                onActiveChanged: {
                    if (active) {
                        lastDx = 0
                        lastDy = 0
                        return
                    }
                    const ax = Math.abs(lastDx)
                    const ay = Math.abs(lastDy)
                    if (ax > ay && ax >= 85) {
                        rootWindow.stepViewerPost(lastDx < 0 ? 1 : -1)
                    } else if (ay > ax && lastDy >= 130 && (rootWindow.viewerIsVideo || !photoStage.isZoomed)) {
                        rootWindow.closeViewer()
                    }
                    lastDx = 0
                    lastDy = 0
                }
            }

            // Screen unlock corner button when screen lock is active
            TouchButton {
                id: unlockCornerBtn
                z: 70
                visible: rootWindow.viewerOpen && rootWindow.viewerScreenLocked
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 16
                anchors.rightMargin: 16
                implicitWidth: 52
                implicitHeight: 52
                radiusSize: 26
                bg: "#990B0B0D"
                borderColor: "#5529292F"
                fg: "#FFFFFF"
                Accessible.name: "Разблокировать экран просмотра"
                contentItem: VectorIcon {
                    anchors.centerIn: parent
                    kind: "unlock"
                    iconColor: "#FFFFFF"
                    width: 22
                    height: 22
                }
                onClicked: rootWindow.setScreenLocked(false)
                onPressAndHold: rootWindow.setScreenLocked(false)
            }

            // Top HUD
            Rectangle {
                id: topHud
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 12
                anchors.leftMargin: Math.min(24, Math.max(12, parent.width * 0.025))
                anchors.rightMargin: Math.min(24, Math.max(12, parent.width * 0.025))
                height: 64
                radius: rootWindow.designTokens.radiusDialog
                color: "#D9111114"
                border.width: 1
                border.color: "#5529292F"
                visible: !rootWindow.viewerScreenLocked && opacity > 0.01
                opacity: (rootWindow.hudVisible && !rootWindow.viewerScreenLocked) ? 1.0 : 0.0
                transform: Translate {
                    id: topHudTranslate
                    y: (rootWindow.hudVisible && !rootWindow.viewerScreenLocked) ? 0 : -20
                    Behavior on y {
                        NumberAnimation {
                            duration: rootWindow.hudVisible ? rootWindow.animNormal : 160
                            easing.type: rootWindow.easingOut
                        }
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: rootWindow.hudVisible ? rootWindow.animNormal : 160
                        easing.type: rootWindow.easingOut
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    TouchButton {
                        bold: true
                        radiusSize: 14
                        implicitWidth: 48
                        bg: "#26FFFFFF"
                        fg: "#FFFFFF"
                        Accessible.name: "Закрыть просмотрщик"
                        contentItem: VectorIcon {
                            anchors.centerIn: parent
                            kind: "close"
                            iconColor: "#FFFFFF"
                            width: 18
                            height: 18
                        }
                        onClicked: rootWindow.closeViewer()
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Label {
                            text: rootWindow.viewerFileName()
                            color: rootWindow.designTokens.textPrimary
                            font.family: rootWindow.designTokens.fontFamily
                            font.pixelSize: rootWindow.designTokens.fontBody
                            font.bold: true
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideMiddle
                        }

                        Label {
                            text: rootWindow.viewerFormatLabel() + " • "
                                  + (rootWindow.viewerFromFavorites ? "Избранное • " : "")
                                  + (rootWindow.viewerIndex + 1) + "/" + rootWindow.viewerPosts.length
                            color: rootWindow.designTokens.textSecondary
                            font.family: rootWindow.designTokens.fontFamily
                            font.pixelSize: rootWindow.designTokens.fontCaption
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                        }
                    }

                    TouchButton {
                        id: screenLockBtn
                        radiusSize: 14
                        implicitWidth: 48
                        bg: rootWindow.viewerScreenLocked ? rootWindow.accentCol : "#26FFFFFF"
                        fg: "#FFFFFF"
                        Accessible.name: "Заблокировать экран от нажатий"
                        contentItem: VectorIcon {
                            anchors.centerIn: parent
                            kind: "lock"
                            iconColor: "#FFFFFF"
                            width: 18
                            height: 18
                        }
                        onClicked: rootWindow.setScreenLocked(true)
                    }

                    TouchButton {
                        visible: rootWindow.hudButtonVisible("fullscreen")
                        Accessible.name: rootWindow.visibility === Window.FullScreen ? "Оконный режим" : "Полный экран"
                        radiusSize: 14
                        implicitWidth: 48
                        bg: "#26FFFFFF"
                        fg: "#FFFFFF"
                        contentItem: VectorIcon {
                            anchors.centerIn: parent
                            kind: rootWindow.visibility === Window.FullScreen ? "restore" : "fullscreen"
                            iconColor: "#FFFFFF"
                            width: 20
                            height: 20
                        }
                        onClicked: rootWindow.toggleViewerFullscreen()
                    }

                    TouchButton {
                        visible: rootWindow.hudButtonVisible("tags")
                        text: "Инфо"
                        bold: true
                        radiusSize: 14
                        bg: "#26FFFFFF"
                        fg: "#FFFFFF"
                        onClicked: {
                            if (!rootWindow.viewerPost) return
                            const details = rootWindow.callMethod("textWindow", "buildPostDetailsMap", [rootWindow.viewerPost])
                            infoPopup.dialogTitle = "Информация о посте"
                            infoPopup.dialogBody = (details !== undefined && details !== null && String(details).length > 0)
                                    ? String(details)
                                    : JSON.stringify(rootWindow.viewerPost, null, 2)
                            infoPopup.open()
                        }
                    }
                }
            }

            // Bottom HUD
            Rectangle {
                id: bottomHud
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottomMargin: 12
                anchors.leftMargin: Math.min(24, Math.max(12, parent.width * 0.025))
                anchors.rightMargin: Math.min(24, Math.max(12, parent.width * 0.025))
                height: hudCol.implicitHeight + 16
                radius: rootWindow.designTokens.radiusDialog
                color: "#D9111114"
                border.width: 1
                border.color: "#5529292F"
                visible: !rootWindow.viewerScreenLocked && opacity > 0.01
                opacity: (rootWindow.hudVisible && !rootWindow.viewerScreenLocked) ? 1.0 : 0.0
                transform: Translate {
                    id: bottomHudTranslate
                    y: (rootWindow.hudVisible && !rootWindow.viewerScreenLocked) ? 0 : 20
                    Behavior on y {
                        NumberAnimation {
                            duration: rootWindow.hudVisible ? rootWindow.animNormal : 160
                            easing.type: rootWindow.easingOut
                        }
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: rootWindow.hudVisible ? rootWindow.animNormal : 160
                        easing.type: rootWindow.easingOut
                    }
                }

                ColumnLayout {
                    id: hudCol
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        visible: rootWindow.viewerIsVideo || rootWindow.viewerIsAudio

                        Label {
                            text: rootWindow.formatTime(seekSlider.value)
                            color: "#FFFFFF"
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(0.84, 13)
                            Layout.preferredWidth: 46
                            horizontalAlignment: Text.AlignRight
                        }

                        TouchSlider {
                            id: seekSlider
                            Layout.fillWidth: true
                            implicitHeight: rootWindow.touchMin
                            enabled: rootWindow.vp !== null && rootWindow.vp.seekable
                            live: true
                            from: 0
                            to: (rootWindow.vp && rootWindow.vp.duration > 0)
                                ? rootWindow.vp.duration : 1
                            value: 0
                            Accessible.role: Accessible.Slider
                            Accessible.name: rootWindow.viewerIsAudio ? "Перемотка аудио" : "Перемотка видео"

                            onPressedChanged: function() {
                                if (pressed) {
                                    rootWindow.callMethod("animationController", "stopHudTimer", [])
                                } else {
                                    if (rootWindow.vp && isFinite(value)) {
                                        const dur = rootWindow.vp.duration > 0 ? rootWindow.vp.duration : value
                                        const targetMs = Math.max(0, Math.min(dur, Math.round(value)))
                                        rootWindow.vp.setPosition(targetMs)
                                        rootWindow.showViewerOsd("Позиция " + rootWindow.formatTime(targetMs))
                                    }
                                    const timeoutMs = Number(rootWindow.readProp("settingsManager", "idleHideTimeoutMs", 4500)) || 4500
                                    rootWindow.callMethod("animationController", "startHudTimer", [timeoutMs])
                                }
                            }

                            background: Rectangle {
                                x: seekSlider.leftPadding
                                y: seekSlider.topPadding + (seekSlider.availableHeight - height) / 2
                                width: seekSlider.availableWidth
                                height: 6
                                radius: 3
                                color: Qt.rgba(1, 1, 1, 0.30)

                                Rectangle {
                                    id: seekFillBar
                                    width: isFinite(seekSlider.visualPosition)
                                           ? Math.max(0, Math.min(parent.width, seekSlider.visualPosition * parent.width))
                                           : 0
                                    height: parent.height
                                    radius: 3
                                    color: rootWindow.accentCol
                                    opacity: seekSlider.pressed ? 0.85 : 1.0
                                }
                            }

                            handle: Rectangle {
                                x: seekSlider.leftPadding
                                   + (isFinite(seekSlider.visualPosition)
                                      ? seekSlider.visualPosition * (seekSlider.availableWidth - width)
                                      : 0)
                                y: seekSlider.topPadding + (seekSlider.availableHeight - height) / 2
                                width: 22
                                height: 22
                                radius: 11
                                color: rootWindow.accentCol
                                border.width: 2
                                border.color: "#FFFFFF"
                                scale: seekSlider.pressed ? 1.3 : 1.0
                                Behavior on scale { NumberAnimation { duration: rootWindow.animFast; easing.type: Easing.OutQuad } }
                            }

                            HoverHandler {
                                id: seekHover
                                enabled: rootWindow.viewerIsVideo && !rootWindow.viewerScreenLocked
                            }
                        }

                        Label {
                            text: rootWindow.formatTime(rootWindow.vp ? rootWindow.vp.duration : 0)
                            color: "#FFFFFF"
                            font.family: rootWindow.fontFam
                            font.pixelSize: rootWindow.uiPx(0.84, 13)
                            Layout.preferredWidth: 46
                            horizontalAlignment: Text.AlignLeft
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        readonly property int stepSec: rootWindow.seekStepSec

                        TouchButton {
                            bold: true
                            radiusSize: 14
                            implicitWidth: 48
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            Accessible.name: "Предыдущий пост"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: "prev"
                                iconColor: "#FFFFFF"
                                width: 18
                                height: 18
                            }
                            onClicked: function() { rootWindow.stepViewerPost(-1) }
                        }

                        TouchButton {
                            text: "-" + parent.stepSec + "с"
                            radiusSize: 14
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            visible: rootWindow.viewerIsVideo || rootWindow.viewerIsAudio
                            enabled: rootWindow.vp !== null && rootWindow.vp.seekable
                            onClicked: function() { rootWindow.seekBy(-(parent.stepSec * 1000)) }
                        }

                        TouchButton {
                            id: viewerPlaybackButton
                            readonly property bool playing: rootWindow.viewerIsGif
                                    ? !rootWindow.viewerMediaPaused
                                    : (rootWindow.vp && rootWindow.vp.playbackState === MediaPlayer.PlayingState)
                            radiusSize: 14
                            implicitWidth: 52
                            bg: rootWindow.accentCol
                            fg: "#FFFFFF"
                            visible: rootWindow.viewerIsVideo || rootWindow.viewerIsAudio || rootWindow.viewerIsGif
                            Accessible.name: playing ? "Пауза" : "Воспроизвести"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: viewerPlaybackButton.playing ? "pause" : "play"
                                iconColor: "#FFFFFF"
                                width: 20
                                height: 20
                            }
                            onClicked: rootWindow.toggleViewerPlayback()
                        }

                        TouchButton {
                            text: "+" + parent.stepSec + "с"
                            radiusSize: 14
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            visible: rootWindow.viewerIsVideo || rootWindow.viewerIsAudio
                            enabled: rootWindow.vp !== null && rootWindow.vp.seekable
                            onClicked: function() { rootWindow.seekBy(parent.stepSec * 1000) }
                        }

                        TouchButton {
                            id: muteToggleBtn
                            readonly property bool isMuted: rootWindow.vAudioOut ? Boolean(rootWindow.vAudioOut.muted) : false
                            radiusSize: 14
                            implicitWidth: 48
                            bg: isMuted ? "#E6FF7900" : "#26FFFFFF"
                            fg: "#FFFFFF"
                            visible: (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                                     && rootWindow.vp !== null
                                     && rootWindow.vp.hasAudio
                            Accessible.name: isMuted ? "Включить звук" : "Выключить звук"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: muteToggleBtn.isMuted ? "volume_off" : "volume_on"
                                iconColor: "#FFFFFF"
                                width: 20
                                height: 20
                            }
                            onClicked: function() {
                                rootWindow.toggleMute()
                            }
                        }

                        TouchSlider {
                            visible: (rootWindow.viewerIsVideo || rootWindow.viewerIsAudio)
                                     && rootWindow.vp !== null
                                     && rootWindow.vp.hasAudio
                            Layout.preferredWidth: 110
                            Layout.preferredHeight: rootWindow.touchMin
                            from: 0.0
                            to: 1.0
                            stepSize: 0.05
                            live: true
                            value: rootWindow.currentVolumePercent / 100.0
                            Accessible.name: "Громкость"
                            onMoved: function() {
                                rootWindow.setVolumePercent(value * 100)
                            }
                        }

                        TouchButton {
                            visible: rootWindow.viewerHasImage && rootWindow.hudButtonVisible("rotate")
                            text: "↻"
                            Accessible.name: "Повернуть изображение"
                            radiusSize: 14
                            implicitWidth: 48
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            onClicked: function() {
                                rootWindow.viewerRotation = (rootWindow.viewerRotation + 90) % 360
                                rootWindow.showViewerOsd("Поворот " + rootWindow.viewerRotation + "°")
                            }
                        }

                        TouchButton {
                            visible: rootWindow.viewerIsVideo && rootWindow.hudButtonVisible("speed")
                            text: "×" + rootWindow.videoSpeedRate.toFixed(1)
                            Accessible.name: "Изменить скорость воспроизведения"
                            radiusSize: 14
                            implicitWidth: 56
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            onClicked: function() {
                                rootWindow.videoSpeedRate = rootWindow.videoSpeedRate >= 2.0
                                    ? 1.0 : rootWindow.videoSpeedRate + 0.5
                                rootWindow.showViewerOsd("Скорость " + rootWindow.videoSpeedRate.toFixed(1) + "×")
                            }
                        }

                        Item { Layout.fillWidth: true }

                        TouchButton {
                            visible: rootWindow.hudButtonVisible("favorite")
                            readonly property bool isFav: rootWindow.viewerPost
                                ? rootWindow.isFavoriteId(rootWindow.viewerPost.id)
                                : false
                            radiusSize: 14
                            implicitWidth: 48
                            bg: isFav ? "#FF7900" : "#26FFFFFF"
                            fg: "#FFFFFF"
                            Accessible.name: isFav ? "Убрать из избранного" : "Добавить в избранное"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: "heart"
                                iconColor: "#FFFFFF"
                                width: 20
                                height: 20
                            }
                            onClicked: function() {
                                if (rootWindow.viewerPost) rootWindow.togglePostFavorite(rootWindow.viewerPost)
                            }
                        }

                        TouchButton {
                            visible: rootWindow.hudButtonVisible("download")
                            bold: true
                            radiusSize: 14
                            implicitWidth: 48
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            Accessible.name: "Скачать файл"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: "download"
                                iconColor: "#FFFFFF"
                                width: 20
                                height: 20
                            }
                            onClicked: function() {
                                if (rootWindow.viewerPost) {
                                    rootWindow.callMethod("appController", "saveMediaToDownloads",
                                                          [rootWindow.viewerPost.fileUrl,
                                                           String(rootWindow.viewerPost.id || ""), ""])
                                }
                            }
                        }

                        TouchButton {
                            bold: true
                            radiusSize: 14
                            implicitWidth: 48
                            bg: "#26FFFFFF"
                            fg: "#FFFFFF"
                            Accessible.name: "Следующий пост"
                            contentItem: VectorIcon {
                                anchors.centerIn: parent
                                kind: "next"
                                iconColor: "#FFFFFF"
                                width: 18
                                height: 18
                            }
                            onClicked: function() { rootWindow.stepViewerPost(1) }
                        }
                    }
                }
            }

            Connections {
                target: rootWindow.vp
                function onPositionChanged() {
                    if (!seekSlider.pressed && rootWindow.vp) {
                        seekSlider.value = rootWindow.vp.position
                    }
                }
            }
        }

        Connections {
            target: rootWindow
            function onViewerPostChanged() {
                seekSlider.value = 0
                photoStage.resetPhotoTransform()
            }
        }

        // Toast snackbar for path updates
        Rorno.ToastNotification {
            id: toastSnackbar
            parent: appRoot
            tokens: rootWindow.designTokens
            x: Math.round((parent.width - width) / 2)
            y: parent.height - height - 86
            timeout: 2400
        }

        // Undo snackbar for favorites
        Popup {
            id: undoSnackbar
            parent: appRoot
            x: Math.round((parent.width - width) / 2)
            y: parent.height - height - 86
            width: Math.min(parent.width - 24, 420)
            height: 54
            modal: false
            dim: false
            padding: 8
            closePolicy: Popup.CloseOnEscape

            Timer {
                interval: 4000
                running: undoSnackbar.opened
                onTriggered: undoSnackbar.close()
            }

            background: Rectangle {
                id: undoBg
                radius: 16
                color: rootWindow.surfaceCol
                border.width: 1
                border.color: rootWindow.accentCol
                opacity: undoSnackbar.opened ? 1.0 : 0.0
                transform: Translate {
                    id: undoTranslate
                    y: undoSnackbar.opened ? 0 : 80
                    Behavior on y {
                        NumberAnimation {
                            duration: undoSnackbar.opened ? 240 : 180
                            easing.type: rootWindow.easingOut
                        }
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: undoSnackbar.opened ? 240 : 180
                        easing.type: rootWindow.easingOut
                    }
                }
            }

            RowLayout {
                anchors.fill: parent
                spacing: 8

                Label {
                    text: "Удалено из избранного"
                    color: rootWindow.textCol
                    font.family: rootWindow.fontFam
                    font.pixelSize: rootWindow.uiPx(0.95, 14)
                    Layout.fillWidth: true
                }

                TouchButton {
                    text: "Отменить"
                    fontScale: 0.88
                    minPx: 13
                    implicitHeight: 40
                    bg: rootWindow.accentCol
                    fg: "#FFFFFF"
                    bold: true
                    onClicked: rootWindow.undoRemoveFavorite()
                }
            }
        }

        // Back exit hint
        Rectangle {
            id: exitHintRect
            visible: opacity > 0.01
            z: 200
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 88
            radius: 20
            color: "#E60B0B0D"
            border.width: 1
            border.color: "#5529292F"
            width: exitLabel.implicitWidth + 32
            height: 44
            opacity: rootWindow.exitArmed ? 1.0 : 0.0
            transform: Translate {
                id: exitTranslate
                y: rootWindow.exitArmed ? 0 : 40
                Behavior on y {
                    NumberAnimation {
                        duration: rootWindow.exitArmed ? rootWindow.animNormal : 180
                        easing.type: rootWindow.easingOut
                    }
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: rootWindow.exitArmed ? rootWindow.animNormal : 180
                    easing.type: rootWindow.easingOut
                }
            }

            Label {
                id: exitLabel
                anchors.centerIn: parent
                text: "Нажмите «Назад» ещё раз для выхода"
                color: "#FFFFFF"
                font.family: rootWindow.fontFam
                font.pixelSize: rootWindow.uiPx(0.95, 14)
            }
        }

        Rorno.InfoDialog {
            id: infoPopup
            tokens: rootWindow.designTokens
            bgSurface: rootWindow.surfaceCol
            textPrimary: rootWindow.textCol
            textMuted: rootWindow.mutedCol
            accentPrimary: rootWindow.accentCol
            fontFamily: rootWindow.fontFam
            fontSizePt: rootWindow.basePt
        }
    }
}