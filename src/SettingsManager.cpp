#include "SettingsManager.h"

#include <QColor>
#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QKeySequence>
#include <QRegularExpression>
#include <QRandomGenerator>
#include <QStandardPaths>
#include <QSet>
#include <QtMath>
#include <algorithm>

namespace {
QByteArray newPinSalt()
{
    QByteArray salt(16, '\0');
    QRandomGenerator *generator = QRandomGenerator::system();
    for (qsizetype i = 0; i < salt.size(); ++i) {
        salt[i] = static_cast<char>(generator->generate() & 0xFF);
    }
    return salt;
}

QByteArray pinDigest(const QString &pin, const QByteArray &salt)
{
    return QCryptographicHash::hash(salt + pin.toUtf8(), QCryptographicHash::Sha256);
}

bool constantTimeEqual(const QByteArray &left, const QByteArray &right)
{
    if (left.size() != right.size()) return false;
    uchar difference = 0;
    for (qsizetype i = 0; i < left.size(); ++i) {
        difference |= static_cast<uchar>(left.at(i) ^ right.at(i));
    }
    return difference == 0;
}

QString settingsFilePath()
{
    QString configDir = QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation);
    if (configDir.isEmpty()) {
        configDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    }
    if (configDir.isEmpty() || !QDir().mkpath(configDir)) {
        qWarning().noquote() << "Unable to create settings directory:" << configDir;
    }
    return QDir(configDir).filePath(QStringLiteral("settings.ini"));
}

QString canonicalThemeName(const QString &name)
{
    const QString key = name.trimmed().toLower();
    if (key == QStringLiteral("amoled")) return QStringLiteral("AMOLED");
    if (key == QStringLiteral("light") || key == QStringLiteral("daylight")
        || key == QStringLiteral("светлая")) return QStringLiteral("Light");
    if (key == QStringLiteral("system")) return QStringLiteral("System");
    return QStringLiteral("Rorno");
}

QString settingsStatusError(QSettings::Status status)
{
    if (status == QSettings::AccessError) {
        return QStringLiteral("Не удалось записать настройки. Проверьте доступ к файлу настроек.");
    }
    if (status == QSettings::FormatError) {
        return QStringLiteral("Файл настроек повреждён или имеет неверный формат.");
    }
    return {};
}

QString defaultDownloadsPath(const QString &overrideDir, const QString &fallbackAppData)
{
    if (!overrideDir.trimmed().isEmpty()) {
        return QDir::cleanPath(overrideDir.trimmed());
    }
    QString downloads = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (downloads.isEmpty()) {
        downloads = QDir::home().filePath(QStringLiteral("Downloads"));
    }
    Q_UNUSED(fallbackAppData)
    return QDir::cleanPath(QDir(downloads).filePath(QStringLiteral("Rorno")));
}

QString defaultFavoritesMediaPath(const QString &fallbackAppData)
{
    const QString appData = fallbackAppData.trimmed().isEmpty()
                                ? QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
                                : fallbackAppData.trimmed();
    const QString base = appData.isEmpty()
                             ? QDir::home().filePath(QStringLiteral(".rorno"))
                             : appData;
    return QDir::cleanPath(QDir(base).filePath(QStringLiteral("Favorites")));
}

QString defaultCachePath(const QString &overrideCacheDir, const QString &fallbackAppData)
{
    if (!overrideCacheDir.trimmed().isEmpty()) {
        return QDir::cleanPath(overrideCacheDir.trimmed());
    }
    const QString cacheDir = QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
    if (!cacheDir.isEmpty()) {
        return QDir(cacheDir).filePath(QStringLiteral("media_cache"));
    }
    const QString appData = fallbackAppData.trimmed().isEmpty()
                                ? QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
                                : fallbackAppData.trimmed();
    return QDir(appData).filePath(QStringLiteral("cache/media_cache"));
}
} // namespace

SettingsManager::SettingsManager(QObject *parent)
    : QObject(parent)
    , m_settings(settingsFilePath(), QSettings::IniFormat)
{
    initializeDefaultPin();
    migrateLegacyAppearanceDefaults();
}

SettingsManager::SettingsManager(const QString &settingsFilePath, QObject *parent)
    : QObject(parent)
    , m_settings(settingsFilePath, QSettings::IniFormat)
{
    initializeDefaultPin();
    migrateLegacyAppearanceDefaults();
}

SettingsManager::SettingsManager(const QString &appDataDir,
                                 const QString &downloadsDir,
                                 const QString &cacheDir,
                                 QObject *parent)
    : QObject(parent)
    , m_settings(settingsFilePath(), QSettings::IniFormat)
    , m_fallbackAppDataDir(appDataDir)
    , m_fallbackDownloadsDir(downloadsDir)
    , m_fallbackCacheDir(cacheDir)
{
    initializeDefaultPin();
    migrateLegacyAppearanceDefaults();
}

void SettingsManager::initializeDefaultPin()
{
    if (!m_settings.contains(QStringLiteral("security/pinHash"))
        && !m_settings.contains(QStringLiteral("security/appPinCode"))) {
        setAppPinCode(QStringLiteral("5253"));
    }
}

void SettingsManager::migrateLegacyAppearanceDefaults()
{
    const QString themeKey = QStringLiteral("ui/themeName");
    const QString storedTheme = m_settings.value(themeKey, QStringLiteral("Rorno")).toString();
    const QString normalizedTheme = canonicalThemeName(storedTheme);
    if (storedTheme != normalizedTheme) {
        m_settings.setValue(themeKey, normalizedTheme);
    }

    const QString accentKey = QStringLiteral("ui/accentColor");
    if (m_settings.value(accentKey).toString().compare(QStringLiteral("#2563EB"), Qt::CaseInsensitive) == 0) {
        m_settings.setValue(accentKey, QStringLiteral("#FF7900"));
    }
}

QString SettingsManager::normalizeFourDigitPin(const QString &raw, bool allowEmpty) const
{
    const QString trimmed = raw.trimmed();
    if (allowEmpty && trimmed.isEmpty()) {
        return QString();
    }
    static const QRegularExpression re(QStringLiteral("^\\d{4}$"));
    return re.match(trimmed).hasMatch() ? trimmed : QString();
}

QString SettingsManager::themeName() const
{
    return canonicalThemeName(m_settings.value(QStringLiteral("ui/themeName"), QStringLiteral("Rorno")).toString());
}

void SettingsManager::setThemeName(const QString &value)
{
    const QString v = canonicalThemeName(value);
    if (themeName() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/themeName"), v);
    emit themeNameChanged();
    emit settingsChanged();
}

bool SettingsManager::darkMode() const
{
    return m_settings.value(QStringLiteral("ui/darkMode"), true).toBool();
}

void SettingsManager::setDarkMode(bool value)
{
    if (darkMode() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/darkMode"), value);
    emit darkModeChanged();
    emit darkThemeChanged();
    emit settingsChanged();
}

bool SettingsManager::darkTheme() const
{
    return darkMode();
}

void SettingsManager::setDarkTheme(bool value)
{
    setDarkMode(value);
}

QString SettingsManager::fontFamily() const
{
    return m_settings.value(QStringLiteral("ui/fontFamily"), QStringLiteral("Inter")).toString();
}

void SettingsManager::setFontFamily(const QString &value)
{
    const QString v = value.trimmed();
    if (fontFamily() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/fontFamily"), v);
    emit fontFamilyChanged();
    emit settingsChanged();
}

int SettingsManager::fontSizePt() const
{
    const int val = m_settings.value(QStringLiteral("ui/fontSizePt"), 13).toInt();
    return qBound(10, val, 24);
}

void SettingsManager::setFontSizePt(int value)
{
    const int v = qBound(10, value, 24);
    if (fontSizePt() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/fontSizePt"), v);
    emit fontSizePtChanged();
    emit settingsChanged();
}

qreal SettingsManager::panelOpacity() const
{
    const qreal value = m_settings.value(QStringLiteral("ui/panelOpacity"), 0.86).toReal();
    return qBound<qreal>(0.4, value, 1.0);
}

void SettingsManager::setPanelOpacity(qreal value)
{
    if (!qIsFinite(value)) return;
    const qreal bounded = qBound<qreal>(0.4, value, 1.0);
    if (qFuzzyCompare(panelOpacity(), bounded)) return;
    m_settings.setValue(QStringLiteral("ui/panelOpacity"), bounded);
    emit panelOpacityChanged();
    emit settingsChanged();
}

int SettingsManager::blurRadius() const
{
    return qBound(0, m_settings.value(QStringLiteral("ui/blurRadius"), 36).toInt(), 64);
}

void SettingsManager::setBlurRadius(int value)
{
    const int bounded = qBound(0, value, 64);
    if (blurRadius() == bounded) return;
    m_settings.setValue(QStringLiteral("ui/blurRadius"), bounded);
    emit blurRadiusChanged();
    emit settingsChanged();
}

bool SettingsManager::blurEnabled() const
{
    return m_settings.value(QStringLiteral("ui/blurEnabled"), true).toBool();
}

void SettingsManager::setBlurEnabled(bool value)
{
    if (blurEnabled() == value) return;
    m_settings.setValue(QStringLiteral("ui/blurEnabled"), value);
    emit blurEnabledChanged();
    emit settingsChanged();
}

int SettingsManager::cardRadius() const
{
    return qBound(0, m_settings.value(QStringLiteral("ui/cardRadius"), 16).toInt(), 32);
}

void SettingsManager::setCardRadius(int value)
{
    const int bounded = qBound(0, value, 32);
    if (cardRadius() == bounded) return;
    m_settings.setValue(QStringLiteral("ui/cardRadius"), bounded);
    emit cardRadiusChanged();
    emit settingsChanged();
}

int SettingsManager::gridSpacing() const
{
    return qBound(4, m_settings.value(QStringLiteral("ui/gridSpacing"), 12).toInt(), 32);
}

void SettingsManager::setGridSpacing(int value)
{
    const int bounded = qBound(4, value, 32);
    if (gridSpacing() == bounded) return;
    m_settings.setValue(QStringLiteral("ui/gridSpacing"), bounded);
    emit gridSpacingChanged();
    emit settingsChanged();
}

bool SettingsManager::reduceMotion() const
{
    return m_settings.value(QStringLiteral("ui/reduceMotion"), false).toBool();
}

void SettingsManager::setReduceMotion(bool value)
{
    if (reduceMotion() == value) return;
    m_settings.setValue(QStringLiteral("ui/reduceMotion"), value);
    emit reduceMotionChanged();
    emit settingsChanged();
}

QString SettingsManager::accentColor() const
{
    const QString value = m_settings.value(QStringLiteral("ui/accentColor"), QStringLiteral("#FF7900")).toString();
    const QColor color(value);
    return color.isValid() ? color.name(QColor::HexRgb) : QStringLiteral("#FF7900");
}

void SettingsManager::setAccentColor(const QString &value)
{
    const QColor color(value.trimmed());
    if (!color.isValid()) return;
    const QString normalized = color.name(QColor::HexRgb);
    if (accentColor().compare(normalized, Qt::CaseInsensitive) == 0) return;
    m_settings.setValue(QStringLiteral("ui/accentColor"), normalized);
    emit accentColorChanged();
    emit settingsChanged();
}

int SettingsManager::pageLimit() const
{
    const int val = m_settings.value(QStringLiteral("feed/pageLimit"), 40).toInt();
    return qBound(10, val, 100);
}

void SettingsManager::setPageLimit(int value)
{
    const int v = qBound(10, value, 100);
    if (pageLimit() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("feed/pageLimit"), v);
    emit pageLimitChanged();
    emit settingsChanged();
}

int SettingsManager::seekStepSeconds() const
{
    const int val = m_settings.value(QStringLiteral("player/seekStepSeconds"), 5).toInt();
    return (val == 5 || val == 10 || val == 15) ? val : 5;
}

void SettingsManager::setSeekStepSeconds(int value)
{
    const int v = (value == 5 || value == 10 || value == 15) ? value : 5;
    if (seekStepSeconds() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/seekStepSeconds"), v);
    emit seekStepSecondsChanged();
    emit settingsChanged();
}

int SettingsManager::idleHideTimeoutMs() const
{
    const int val = m_settings.value(QStringLiteral("player/idleHideTimeoutMs"), 2500).toInt();
    return qBound(1000, val, 15000);
}

void SettingsManager::setIdleHideTimeoutMs(int value)
{
    const int v = qBound(1000, value, 15000);
    if (idleHideTimeoutMs() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/idleHideTimeoutMs"), v);
    emit idleHideTimeoutMsChanged();
    emit settingsChanged();
}

int SettingsManager::lastVolumePercent() const
{
    const int val = m_settings.value(QStringLiteral("player/lastVolumePercent"), 80).toInt();
    return qBound(0, val, 100);
}

void SettingsManager::setLastVolumePercent(int value)
{
    const int v = qBound(0, value, 100);
    if (lastVolumePercent() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/lastVolumePercent"), v);
    emit lastVolumePercentChanged();
    emit settingsChanged();
}

bool SettingsManager::staggeredMode() const
{
    return m_settings.value(QStringLiteral("feed/staggeredMode"), false).toBool();
}

void SettingsManager::setStaggeredMode(bool value)
{
    if (staggeredMode() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("feed/staggeredMode"), value);
    emit staggeredModeChanged();
    emit settingsChanged();
}

bool SettingsManager::blurFeedPreviews() const
{
    return m_settings.value(QStringLiteral("privacy/blurFeedPreviews"), false).toBool();
}

void SettingsManager::setBlurFeedPreviews(bool value)
{
    if (blurFeedPreviews() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("privacy/blurFeedPreviews"), value);
    emit blurFeedPreviewsChanged();
    emit settingsChanged();
}

qreal SettingsManager::blurStrength() const
{
    bool ok = false;
    const qreal raw = m_settings.value(QStringLiteral("privacy/blurStrength"), 1.0).toReal(&ok);
    if (!ok || !qIsFinite(raw)) {
        return 1.0;
    }
    const qreal norm = raw > 1.0 ? (raw / 100.0) : raw;
    return qBound<qreal>(0.10, norm, 1.00);
}

void SettingsManager::setBlurStrength(qreal value)
{
    if (!qIsFinite(value)) {
        return;
    }
    const qreal norm = value > 1.0 ? (value / 100.0) : value;
    const qreal v = qBound<qreal>(0.10, norm, 1.00);
    if (qFuzzyCompare(blurStrength(), v)) {
        return;
    }
    m_settings.setValue(QStringLiteral("privacy/blurStrength"), v);
    emit blurStrengthChanged();
    emit settingsChanged();
}

bool SettingsManager::autoLockOnMinimize() const
{
    return m_settings.value(QStringLiteral("privacy/autoLockOnMinimize"), false).toBool();
}

void SettingsManager::setAutoLockOnMinimize(bool value)
{
    if (autoLockOnMinimize() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("privacy/autoLockOnMinimize"), value);
    emit autoLockOnMinimizeChanged();
    emit settingsChanged();
}

bool SettingsManager::lockOnStartup() const
{
    return m_settings.value(QStringLiteral("security/lockOnStartup"), false).toBool();
}

void SettingsManager::setLockOnStartup(bool value)
{
    if (lockOnStartup() == value) return;
    m_settings.setValue(QStringLiteral("security/lockOnStartup"), value);
    emit lockOnStartupChanged();
    emit settingsChanged();
}

int SettingsManager::idleLockMinutes() const
{
    const int value = m_settings.value(QStringLiteral("security/idleLockMinutes"), 0).toInt();
    return value == 1 || value == 5 || value == 15 ? value : 0;
}

void SettingsManager::setIdleLockMinutes(int value)
{
    const int choices[] = {0, 1, 5, 15};
    int normalized = choices[0];
    for (const int choice : choices) {
        if (qAbs(value - choice) < qAbs(value - normalized)) normalized = choice;
    }
    if (idleLockMinutes() == normalized) return;
    m_settings.setValue(QStringLiteral("security/idleLockMinutes"), normalized);
    emit idleLockMinutesChanged();
    emit settingsChanged();
}

bool SettingsManager::clearHistoryOnMinimize() const
{
    return m_settings.value(QStringLiteral("privacy/clearHistoryOnMinimize"), false).toBool();
}

void SettingsManager::setClearHistoryOnMinimize(bool value)
{
    if (clearHistoryOnMinimize() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("privacy/clearHistoryOnMinimize"), value);
    emit clearHistoryOnMinimizeChanged();
    emit settingsChanged();
}

bool SettingsManager::fullscreenAutoplay() const
{
    return m_settings.value(QStringLiteral("player/fullscreenAutoplay"), true).toBool();
}

void SettingsManager::setFullscreenAutoplay(bool value)
{
    if (fullscreenAutoplay() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/fullscreenAutoplay"), value);
    emit fullscreenAutoplayChanged();
    emit settingsChanged();
}

bool SettingsManager::loopVideos() const
{
    return m_settings.value(QStringLiteral("player/loopVideos"), true).toBool();
}

void SettingsManager::setLoopVideos(bool value)
{
    if (loopVideos() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/loopVideos"), value);
    emit loopVideosChanged();
    emit settingsChanged();
}

QStringList SettingsManager::hudButtons() const
{
    const QStringList defaults = {
        QStringLiteral("favorite"), QStringLiteral("download"), QStringLiteral("rotate"),
        QStringLiteral("speed"), QStringLiteral("tags"), QStringLiteral("fullscreen")
    };
    return m_settings.value(QStringLiteral("player/hudButtons"), defaults).toStringList();
}

bool SettingsManager::isHudButtonVisible(const QString &button) const
{
    static const QStringList supported = {
        QStringLiteral("favorite"), QStringLiteral("download"), QStringLiteral("rotate"),
        QStringLiteral("speed"), QStringLiteral("tags"), QStringLiteral("fullscreen")
    };
    return supported.contains(button) && hudButtons().contains(button);
}

void SettingsManager::setHudButtonVisible(const QString &button, bool visible)
{
    static const QStringList supported = {
        QStringLiteral("favorite"), QStringLiteral("download"), QStringLiteral("rotate"),
        QStringLiteral("speed"), QStringLiteral("tags"), QStringLiteral("fullscreen")
    };
    if (!supported.contains(button)) return;
    QStringList buttons = hudButtons();
    const bool currentlyVisible = buttons.contains(button);
    if (currentlyVisible == visible) return;
    if (visible) buttons.append(button);
    else buttons.removeAll(button);
    m_settings.setValue(QStringLiteral("player/hudButtons"), buttons);
    emit hudButtonsChanged();
    emit settingsChanged();
}

bool SettingsManager::startMuted() const
{
    return m_settings.value(QStringLiteral("player/startMuted"), false).toBool();
}

void SettingsManager::setStartMuted(bool value)
{
    if (startMuted() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/startMuted"), value);
    emit startMutedChanged();
    emit settingsChanged();
}

bool SettingsManager::skipWelcomeScreen() const
{
    return m_settings.value(QStringLiteral("ui/skipWelcomeScreen"), false).toBool();
}

void SettingsManager::setSkipWelcomeScreen(bool value)
{
    if (skipWelcomeScreen() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/skipWelcomeScreen"), value);
    emit skipWelcomeScreenChanged();
    emit settingsChanged();
}

bool SettingsManager::saveFavoritesLocalMedia() const
{
    return m_settings.value(QStringLiteral("favorites/saveLocalMedia"), false).toBool();
}

void SettingsManager::setSaveFavoritesLocalMedia(bool value)
{
    if (saveFavoritesLocalMedia() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("favorites/saveLocalMedia"), value);
    emit saveFavoritesLocalMediaChanged();
    emit settingsChanged();
}

bool SettingsManager::instantSaveWithoutDialog() const
{
    return m_settings.value(QStringLiteral("downloads/instantSaveWithoutDialog"), false).toBool();
}

void SettingsManager::setInstantSaveWithoutDialog(bool value)
{
    if (instantSaveWithoutDialog() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("downloads/instantSaveWithoutDialog"), value);
    emit instantSaveWithoutDialogChanged();
    emit settingsChanged();
}

bool SettingsManager::autoPauseOnMinimize() const
{
    return m_settings.value(QStringLiteral("player/autoPauseOnMinimize"), true).toBool();
}

void SettingsManager::setAutoPauseOnMinimize(bool value)
{
    if (autoPauseOnMinimize() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("player/autoPauseOnMinimize"), value);
    emit autoPauseOnMinimizeChanged();
    emit settingsChanged();
}

bool SettingsManager::startInSearchMode() const
{
    return m_settings.value(QStringLiteral("ui/startInSearchMode"), false).toBool();
}

void SettingsManager::setStartInSearchMode(bool value)
{
    if (startInSearchMode() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/startInSearchMode"), value);
    emit startInSearchModeChanged();
    emit settingsChanged();
}

bool SettingsManager::hideStatusLabel() const
{
    return m_settings.value(QStringLiteral("ui/hideStatusLabel"), false).toBool();
}

void SettingsManager::setHideStatusLabel(bool value)
{
    if (hideStatusLabel() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/hideStatusLabel"), value);
    emit hideStatusLabelChanged();
    emit settingsChanged();
}

bool SettingsManager::hideBlacklistPanel() const
{
    return m_settings.value(QStringLiteral("ui/hideBlacklistPanel"), false).toBool();
}

void SettingsManager::setHideBlacklistPanel(bool value)
{
    if (hideBlacklistPanel() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/hideBlacklistPanel"), value);
    emit hideBlacklistPanelChanged();
    emit settingsChanged();
}

bool SettingsManager::hideCredsPanel() const
{
    return m_settings.value(QStringLiteral("ui/hideCredsPanel"), false).toBool();
}

void SettingsManager::setHideCredsPanel(bool value)
{
    if (hideCredsPanel() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("ui/hideCredsPanel"), value);
    emit hideCredsPanelChanged();
    emit settingsChanged();
}

QString SettingsManager::downloadDir() const
{
    const QString v = m_settings.value(QStringLiteral("paths/downloadDir")).toString().trimmed();
    return v.isEmpty() ? defaultDownloadsPath(m_fallbackDownloadsDir, m_fallbackAppDataDir) : v;
}

void SettingsManager::setDownloadDir(const QString &value)
{
    const QString v = value.trimmed().isEmpty()
    ? defaultDownloadsPath(m_fallbackDownloadsDir, m_fallbackAppDataDir)
    : value.trimmed();
    if (downloadDir() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("paths/downloadDir"), v);
    emit downloadDirChanged();
    emit settingsChanged();
}

QString SettingsManager::favoritesMediaDir() const
{
    const QString v = m_settings.value(QStringLiteral("paths/favoritesMediaDir")).toString().trimmed();
    return v.isEmpty() ? defaultFavoritesMediaPath(m_fallbackAppDataDir) : v;
}

void SettingsManager::setFavoritesMediaDir(const QString &value)
{
    const QString v = value.trimmed().isEmpty()
    ? defaultFavoritesMediaPath(m_fallbackAppDataDir)
    : value.trimmed();
    if (favoritesMediaDir() == v) {
        return;
    }
    m_settings.setValue(QStringLiteral("paths/favoritesMediaDir"), v);
    emit favoritesMediaDirChanged();
    emit settingsChanged();
}

QString SettingsManager::blacklistRaw() const
{
    return m_settings.value(QStringLiteral("search/blacklistRaw")).toString();
}

void SettingsManager::setBlacklistRaw(const QString &value)
{
    if (blacklistRaw() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("search/blacklistRaw"), value);
    emit blacklistRawChanged();
    emit settingsChanged();
}

QStringList SettingsManager::searchMediaTypes() const
{
    const QStringList supported = {QStringLiteral("photo"), QStringLiteral("video"), QStringLiteral("gif")};
    QStringList stored = m_settings.value(QStringLiteral("search/mediaTypes"), supported).toStringList();
    stored.removeDuplicates();
    stored.erase(std::remove_if(stored.begin(), stored.end(), [&supported](const QString &type) {
        return !supported.contains(type);
    }), stored.end());
    return stored;
}

void SettingsManager::setSearchMediaTypes(const QStringList &value)
{
    const QStringList supported = {QStringLiteral("photo"), QStringLiteral("video"), QStringLiteral("gif")};
    QStringList normalized;
    for (const QString &type : value) {
        if (supported.contains(type) && !normalized.contains(type)) normalized.append(type);
    }
    if (searchMediaTypes() == normalized) return;
    m_settings.setValue(QStringLiteral("search/mediaTypes"), normalized);
    emit searchMediaTypesChanged();
    emit settingsChanged();
}

QString SettingsManager::searchSortMode() const
{
    const QString mode = m_settings.value(QStringLiteral("search/sortMode"), QStringLiteral("top")).toString();
    const QStringList supported = {QStringLiteral("top"), QStringLiteral("best"),
                                   QStringLiteral("viewed"), QStringLiteral("newest")};
    return supported.contains(mode) ? mode : QStringLiteral("top");
}

void SettingsManager::setSearchSortMode(const QString &value)
{
    const QStringList supported = {QStringLiteral("top"), QStringLiteral("best"),
                                   QStringLiteral("viewed"), QStringLiteral("newest")};
    if (!supported.contains(value) || searchSortMode() == value) return;
    m_settings.setValue(QStringLiteral("search/sortMode"), value);
    emit searchSortModeChanged();
    emit settingsChanged();
}

bool SettingsManager::verifyAppPin(const QString &candidate) const
{
    const QString normalized = normalizeFourDigitPin(candidate, false);
    if (normalized.isEmpty()) return false;

    const QByteArray storedHash = QByteArray::fromHex(
        m_settings.value(QStringLiteral("security/pinHash")).toByteArray());
    const QByteArray salt = QByteArray::fromHex(
        m_settings.value(QStringLiteral("security/pinSalt")).toByteArray());
    if (!storedHash.isEmpty() && !salt.isEmpty()) {
        return constantTimeEqual(storedHash, pinDigest(normalized, salt));
    }

    const QString legacyPin = m_settings.value(QStringLiteral("security/appPinCode"),
                                                QStringLiteral("5253")).toString();
    if (normalized != legacyPin) return false;
    return const_cast<SettingsManager *>(this)->setAppPinCode(normalized);
}

bool SettingsManager::setAppPinCode(const QString &value)
{
    const QString normalized = normalizeFourDigitPin(value, false);
    if (normalized.isEmpty()) return false;

    const QByteArray salt = newPinSalt();
    m_settings.setValue(QStringLiteral("security/pinSalt"), salt.toHex());
    m_settings.setValue(QStringLiteral("security/pinHash"), pinDigest(normalized, salt).toHex());
    m_settings.remove(QStringLiteral("security/appPinCode"));
    sync();
    if (m_settings.status() != QSettings::NoError) {
        return false;
    }
    emit appPinCodeChanged();
    emit settingsChanged();
    return true;
}

QString SettingsManager::savedFavoritesJson() const
{
    return m_settings.value(QStringLiteral("favorites/savedIdsJson")).toString();
}

void SettingsManager::setSavedFavoritesJson(const QString &value)
{
    if (savedFavoritesJson() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("favorites/savedIdsJson"), value);
    emit savedFavoritesJsonChanged();
}

QString SettingsManager::savedFavoritePostsJson() const
{
    return m_settings.value(QStringLiteral("favorites/savedPostsJson")).toString();
}

void SettingsManager::setSavedFavoritePostsJson(const QString &value)
{
    if (savedFavoritePostsJson() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("favorites/savedPostsJson"), value);
    emit savedFavoritePostsJsonChanged();
}

QStringList SettingsManager::searchHistory() const
{
    return m_settings.value(QStringLiteral("search/history")).toStringList();
}

QVariantMap SettingsManager::shortcuts() const
{
    QVariantMap result;
    const QStringList allowedActions = {
        QStringLiteral("find"), QStringLiteral("tab1"), QStringLiteral("tab2"),
        QStringLiteral("tab3"), QStringLiteral("sidebar"), QStringLiteral("lock"),
        QStringLiteral("refresh"), QStringLiteral("fullscreen"), QStringLiteral("help"),
        QStringLiteral("playback")
    };
    for (const QString &action : allowedActions) {
        const QString value = m_settings.value(QStringLiteral("shortcuts/") + action).toString();
        if (!value.isEmpty()) result.insert(action, value);
    }
    return result;
}

bool SettingsManager::setShortcut(const QString &action, const QString &sequence)
{
    const QStringList allowedActions = {
        QStringLiteral("find"), QStringLiteral("tab1"), QStringLiteral("tab2"),
        QStringLiteral("tab3"), QStringLiteral("sidebar"), QStringLiteral("lock"),
        QStringLiteral("refresh"), QStringLiteral("fullscreen"), QStringLiteral("help"),
        QStringLiteral("playback")
    };
    const QString cleanAction = action.trimmed();
    const QString cleanSequence = sequence.trimmed();
    if (!allowedActions.contains(cleanAction) || cleanSequence.isEmpty()) {
        return false;
    }

    QString storedSequence = cleanSequence;
    if (cleanAction == QStringLiteral("playback")) {
        if (cleanSequence.size() > 96) {
            return false;
        }
        const QStringList aliases = cleanSequence.split(QLatin1Char(';'), Qt::KeepEmptyParts);
        if (aliases.isEmpty() || aliases.size() > 8) {
            return false;
        }
        QStringList normalizedAliases;
        QStringList cleanedAliases;
        for (const QString &rawAlias : aliases) {
            const QString alias = rawAlias.trimmed();
            if (alias.isEmpty() || alias.contains(QLatin1Char('+'))
                || alias.contains(QLatin1Char(','))) {
                return false;
            }
            const bool isCyrillicO = alias.compare(QStringLiteral("О"), Qt::CaseInsensitive) == 0;
            const QKeySequence parsed = QKeySequence::fromString(alias, QKeySequence::PortableText);
            if (!isCyrillicO && (parsed.isEmpty() || parsed.count() != 1)) {
                return false;
            }
            const QString normalizedAlias = alias.toCaseFolded();
            if (normalizedAliases.contains(normalizedAlias)) {
                return false;
            }
            normalizedAliases.append(normalizedAlias);
            cleanedAliases.append(alias);
        }
        storedSequence = cleanedAliases.join(QStringLiteral("; "));
    } else if (cleanSequence.size() > 32
               || QKeySequence::fromString(cleanSequence, QKeySequence::PortableText).isEmpty()) {
        return false;
    }

    const QString key = QStringLiteral("shortcuts/") + cleanAction;
    if (m_settings.value(key).toString() == storedSequence) return true;
    m_settings.setValue(key, storedSequence);
    emit settingsChanged();
    return true;
}

void SettingsManager::setSearchHistory(const QStringList &value)
{
    if (searchHistory() == value) {
        return;
    }
    m_settings.setValue(QStringLiteral("search/history"), value);
    emit searchHistoryChanged();
}

QVariantList SettingsManager::dashboardRecentMedia() const
{
    return m_settings.value(QStringLiteral("dashboard/recentMedia")).toList();
}

void SettingsManager::setDashboardRecentMedia(const QVariantList &value)
{
    QVariantList entries;
    QSet<QString> seen;
    for (const QVariant &entry : value) {
        if (!entry.canConvert<QVariantMap>()) {
            continue;
        }
        QVariantMap media = entry.toMap();
        const QString fileUrl = media.value(QStringLiteral("fileUrl")).toString().trimmed();
        if (fileUrl.isEmpty()) {
            continue;
        }
        QString key = media.value(QStringLiteral("id")).toString().trimmed();
        if (key.isEmpty()) {
            key = fileUrl;
        }
        if (seen.contains(key)) {
            continue;
        }
        seen.insert(key);
        media.insert(QStringLiteral("id"), key);
        entries.append(media);
        if (entries.size() == 8) {
            break;
        }
    }
    if (dashboardRecentMedia() == entries) {
        return;
    }
    m_settings.setValue(QStringLiteral("dashboard/recentMedia"), entries);
    emit dashboardRecentMediaChanged();
}

QVariantList SettingsManager::dashboardRecentActions() const
{
    return m_settings.value(QStringLiteral("dashboard/recentActions")).toList();
}

void SettingsManager::setDashboardRecentActions(const QVariantList &value)
{
    QVariantList entries;
    for (const QVariant &entry : value) {
        if (!entry.canConvert<QVariantMap>()) {
            continue;
        }
        const QVariantMap action = entry.toMap();
        const QString title = action.value(QStringLiteral("title")).toString().trimmed();
        const QString kind = action.value(QStringLiteral("kind")).toString();
        if (title.isEmpty() || (kind != QStringLiteral("search") && kind != QStringLiteral("favorite"))) {
            continue;
        }
        entries.append(action);
        if (entries.size() == 8) {
            break;
        }
    }
    if (dashboardRecentActions() == entries) {
        return;
    }
    m_settings.setValue(QStringLiteral("dashboard/recentActions"), entries);
    emit dashboardRecentActionsChanged();
}

QVariantMap SettingsManager::dashboardLastPlayback() const
{
    return m_settings.value(QStringLiteral("dashboard/lastPlayback")).toMap();
}

void SettingsManager::setDashboardLastPlayback(const QVariantMap &value)
{
    QVariantMap playback = value;
    if (!playback.isEmpty()) {
        const QString fileUrl = playback.value(QStringLiteral("fileUrl")).toString().trimmed();
        bool positionValid = false;
        bool durationValid = false;
        const qint64 position = playback.value(QStringLiteral("positionMs")).toLongLong(&positionValid);
        const qint64 duration = playback.value(QStringLiteral("durationMs")).toLongLong(&durationValid);
        const bool resumableMedia = playback.value(QStringLiteral("isVideo")).toBool()
                                     || playback.value(QStringLiteral("isAudio")).toBool();
        if (!resumableMedia || fileUrl.isEmpty() || !positionValid || !durationValid
            || position <= 0 || duration <= position) {
            qWarning() << "Ignored invalid Dashboard playback progress";
            return;
        }
    }
    if (dashboardLastPlayback() == playback) {
        return;
    }
    m_settings.setValue(QStringLiteral("dashboard/lastPlayback"), playback);
    emit dashboardLastPlaybackChanged();
}

QStringList SettingsManager::dashboardHiddenWidgets() const
{
    return m_settings.value(QStringLiteral("dashboard/hiddenWidgets")).toStringList();
}

void SettingsManager::setDashboardHiddenWidgets(const QStringList &value)
{
    const QStringList allowed = {
        QStringLiteral("search"), QStringLiteral("recent"), QStringLiteral("continue"),
        QStringLiteral("library"), QStringLiteral("cache"), QStringLiteral("activity"),
        QStringLiteral("status")
    };
    QStringList widgets;
    for (const QString &widget : value) {
        if (allowed.contains(widget) && !widgets.contains(widget)) {
            widgets.append(widget);
        }
    }
    if (dashboardHiddenWidgets() == widgets) {
        return;
    }
    m_settings.setValue(QStringLiteral("dashboard/hiddenWidgets"), widgets);
    emit dashboardHiddenWidgetsChanged();
}

void SettingsManager::recordDashboardMedia(const QVariantMap &media)
{
    if (media.value(QStringLiteral("fileUrl")).toString().trimmed().isEmpty()) {
        qWarning() << "Ignored Dashboard media without a file URL";
        return;
    }
    QVariantList entries;
    entries.append(media);
    entries.append(dashboardRecentMedia());
    setDashboardRecentMedia(entries);
}

void SettingsManager::recordDashboardAction(const QVariantMap &action)
{
    QVariantMap entry = action;
    if (entry.value(QStringLiteral("title")).toString().trimmed().isEmpty()) {
        qWarning() << "Ignored Dashboard action without a title";
        return;
    }
    entry.insert(QStringLiteral("timestamp"), QDateTime::currentMSecsSinceEpoch());
    QVariantList entries;
    entries.append(entry);
    entries.append(dashboardRecentActions());
    setDashboardRecentActions(entries);
}

void SettingsManager::setDashboardWidgetVisible(const QString &widget, bool visible)
{
    const QStringList allowed = {
        QStringLiteral("search"), QStringLiteral("recent"), QStringLiteral("continue"),
        QStringLiteral("library"), QStringLiteral("cache"), QStringLiteral("activity"),
        QStringLiteral("status")
    };
    if (!allowed.contains(widget)) {
        qWarning().noquote() << "Ignored unknown Dashboard widget:" << widget;
        return;
    }
    QStringList hidden = dashboardHiddenWidgets();
    if (visible) {
        hidden.removeAll(widget);
    } else if (!hidden.contains(widget)) {
        hidden.append(widget);
    }
    setDashboardHiddenWidgets(hidden);
}

void SettingsManager::clearDashboardSearchActions()
{
    QVariantList remaining;
    for (const QVariant &entry : dashboardRecentActions()) {
        if (entry.toMap().value(QStringLiteral("kind")).toString() != QStringLiteral("search")) {
            remaining.append(entry);
        }
    }
    setDashboardRecentActions(remaining);
    sync();
}

void SettingsManager::addSearchHistory(const QString &query)
{
    const QString clean = query.trimmed();
    if (clean.isEmpty()) {
        return;
    }
    QStringList list = searchHistory();
    list.removeAll(clean);
    list.prepend(clean);
    while (list.size() > 25) {
        list.removeLast();
    }
    setSearchHistory(list);
}

void SettingsManager::setThemeAndDark(const QString &theme, bool dark)
{
    const QString normalizedTheme = canonicalThemeName(theme);
    const bool normalizedDark = normalizedTheme == QStringLiteral("Light") ? false : dark;
    const bool themeChanged = themeName() != normalizedTheme;
    const bool modeChanged = darkMode() != normalizedDark;
    if (!themeChanged && !modeChanged) {
        sync();
        return;
    }

    if (themeChanged) {
        m_settings.setValue(QStringLiteral("ui/themeName"), normalizedTheme);
    }
    if (modeChanged) {
        m_settings.setValue(QStringLiteral("ui/darkMode"), normalizedDark);
    }

    if (themeChanged) emit themeNameChanged();
    if (modeChanged) {
        emit darkModeChanged();
        emit darkThemeChanged();
    }
    emit settingsChanged();
    sync();
}

void SettingsManager::clearSearchHistory()
{
    m_settings.remove(QStringLiteral("search/history"));
    m_settings.sync();
    emit searchHistoryChanged();
}

void SettingsManager::clearMediaCacheFiles()
{
    QDir cacheDir(defaultCachePath(m_fallbackCacheDir, m_fallbackAppDataDir));
    if (cacheDir.exists()) {
        if (!cacheDir.removeRecursively() || !QDir().mkpath(cacheDir.absolutePath())) {
            qWarning().noquote() << "Unable to clear media cache at" << cacheDir.absolutePath();
        }
    }
}

bool SettingsManager::exportFavoritesToJsonFile(const QString &filePath) const
{
    if (filePath.trimmed().isEmpty()) {
        return false;
    }
    QJsonObject root;
    root.insert(QStringLiteral("favorites"), savedFavoritesJson());
    root.insert(QStringLiteral("favoritePosts"), savedFavoritePostsJson());

    QFile outFile(filePath);
    if (!outFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        return false;
    }
    const QJsonDocument doc(root);
    outFile.write(doc.toJson(QJsonDocument::Indented));
    outFile.close();
    return true;
}

bool SettingsManager::importFavoritesFromJsonFile(const QString &filePath)
{
    if (filePath.trimmed().isEmpty()) {
        return false;
    }
    QFile inFile(filePath);
    if (!inFile.open(QIODevice::ReadOnly)) {
        return false;
    }
    QJsonParseError parseErr{};
    const QJsonDocument doc = QJsonDocument::fromJson(inFile.readAll(), &parseErr);
    inFile.close();
    if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
        return false;
    }
    const QJsonObject root = doc.object();
    if (root.contains(QStringLiteral("favorites")) && root.value(QStringLiteral("favorites")).isString()) {
        setSavedFavoritesJson(root.value(QStringLiteral("favorites")).toString());
    }
    if (root.contains(QStringLiteral("favoritePosts")) && root.value(QStringLiteral("favoritePosts")).isString()) {
        setSavedFavoritePostsJson(root.value(QStringLiteral("favoritePosts")).toString());
    }
    m_settings.sync();
    return true;
}

void SettingsManager::sync()
{
    m_settings.sync();
    const QString error = settingsStatusError(m_settings.status());
    if (!error.isEmpty()) {
        qWarning().noquote() << error;
        emit storageError(error);
    }
}
