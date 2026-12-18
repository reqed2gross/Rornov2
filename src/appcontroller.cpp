#include "appcontroller.h"

#include "MediaCache.h"
#include "PlatformHelper.h"
#include "SettingsManager.h"

#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSharedPointer>
#include <QUrl>

AppController::AppController(SettingsManager *settings,
                             MediaCache *mediaCache,
                             PlatformHelper *platformHelper,
                             QObject *parent)
    : QObject(parent)
    , m_settings(settings)
    , m_mediaCache(mediaCache)
    , m_platformHelper(platformHelper)
{
    loadCredentials();

    if (m_settings) {
        connect(m_settings, &SettingsManager::settingsChanged, this, &AppController::settingsChanged);
        connect(m_settings, &SettingsManager::searchHistoryChanged, this, [this]() {
            emit historyChanged(m_settings->searchHistory());
        });
    }
}

QString AppController::apiKey() const
{
    return m_apiKey;
}

void AppController::setApiKey(const QString &key)
{
    const QString clean = key.trimmed();
    if (m_apiKey == clean) {
        return;
    }
    m_apiKey = clean;
    saveCredentials();
    emit credentialsChanged(m_apiKey, m_userId);
}

QString AppController::userId() const
{
    return m_userId;
}

void AppController::setUserId(const QString &id)
{
    const QString clean = id.trimmed();
    if (m_userId == clean) {
        return;
    }
    m_userId = clean;
    saveCredentials();
    emit credentialsChanged(m_apiKey, m_userId);
}

bool AppController::hasCredentials() const
{
    return !m_apiKey.trimmed().isEmpty() && !m_userId.trimmed().isEmpty();
}

QString AppController::cacheRootPath() const
{
    if (m_mediaCache) {
        return m_mediaCache->rootDir();
    }
    return m_platformHelper ? m_platformHelper->cacheDir() : QString();
}

QString AppController::downloadsPath() const
{
    if (m_settings && !m_settings->downloadDir().trimmed().isEmpty()) {
        return m_settings->downloadDir().trimmed();
    }
    return m_platformHelper ? m_platformHelper->downloadsDir() : QString();
}

bool AppController::darkTheme() const
{
    return m_settings ? m_settings->darkTheme() : true;
}

void AppController::setDarkTheme(bool dark)
{
    if (!m_settings) return;
    m_settings->setThemeAndDark(dark ? QStringLiteral("Dark Slate") : QStringLiteral("Light"), dark);
}

bool AppController::loopVideos() const
{
    return m_settings ? m_settings->loopVideos() : true;
}

void AppController::setLoopVideos(bool loop)
{
    if (!m_settings) return;
    m_settings->setLoopVideos(loop);
}

bool AppController::startMuted() const
{
    return m_settings ? m_settings->startMuted() : false;
}

void AppController::setStartMuted(bool muted)
{
    if (!m_settings) return;
    m_settings->setStartMuted(muted);
}

int AppController::volumePercent() const
{
    return m_settings ? m_settings->lastVolumePercent() : 80;
}

void AppController::setVolumePercent(int vol)
{
    if (!m_settings) return;
    m_settings->setLastVolumePercent(qBound(0, vol, 100));
}

int AppController::pageLimit() const
{
    return m_settings ? m_settings->pageLimit() : 40;
}

void AppController::setPageLimit(int limit)
{
    if (!m_settings) return;
    m_settings->setPageLimit(limit);
}

bool AppController::skipWelcome() const
{
    return m_settings ? m_settings->skipWelcomeScreen() : false;
}

void AppController::setSkipWelcome(bool skip)
{
    if (!m_settings) return;
    m_settings->setSkipWelcomeScreen(skip);
}

QStringList AppController::searchHistory() const
{
    return m_settings ? m_settings->searchHistory() : QStringList();
}

void AppController::setCredentials(const QString &apiKey, const QString &userId)
{
    const QString k = apiKey.trimmed();
    const QString u = userId.trimmed();
    if (m_apiKey == k && m_userId == u) {
        return;
    }
    m_apiKey = k;
    m_userId = u;
    saveCredentials();
    emit credentialsChanged(m_apiKey, m_userId);
}

void AppController::addSearchHistory(const QString &tags)
{
    if (!m_settings) return;
    m_settings->addSearchHistory(tags);
}

void AppController::saveMediaToDownloads(const QString &sourceUrl, const QString &postId, const QString &extHint)
{
    const QString trimmedUrl = sourceUrl.trimmed();
    if (trimmedUrl.isEmpty()) {
        emit mediaSaveFailed(QStringLiteral("Пустой URL медиафайла"));
        return;
    }

    const QString targetDir = downloadsPath();
    if (targetDir.trimmed().isEmpty() || !QDir().mkpath(targetDir)) {
        emit mediaSaveFailed(QStringLiteral("Не удалось создать папку для сохранения: %1").arg(targetDir));
        return;
    }

    const QString suggestedPath = buildTargetFilePath(trimmedUrl, postId, extHint, targetDir);
    if (m_settings && !m_settings->instantSaveWithoutDialog()) {
        emit mediaSaveDialogRequested(trimmedUrl, suggestedPath);
        return;
    }
    saveMediaToPath(trimmedUrl, suggestedPath);
}

void AppController::saveMediaToFavorites(const QString &sourceUrl, const QString &postId, const QString &extHint)
{
    const QString targetDir = m_settings && !m_settings->favoritesMediaDir().trimmed().isEmpty()
        ? m_settings->favoritesMediaDir().trimmed()
        : (m_platformHelper ? m_platformHelper->favoritesMediaDir() : QString());
    saveMediaToDirectory(sourceUrl, postId, extHint, targetDir);
}

void AppController::saveMediaToDirectory(const QString &sourceUrl,
                                         const QString &postId,
                                         const QString &extHint,
                                         const QString &targetDir)
{
    if (targetDir.trimmed().isEmpty()) {
        emit mediaSaveFailed(QStringLiteral("Не удалось создать папку для сохранения: %1").arg(targetDir));
        return;
    }
    saveMediaToPath(sourceUrl, buildTargetFilePath(sourceUrl.trimmed(), postId, extHint, targetDir));
}

void AppController::saveMediaToFile(const QString &sourceUrl, const QString &targetPath)
{
    const QString cleanPath = targetPath.trimmed();
    if (cleanPath.isEmpty()) {
        emit mediaSaveFailed(QStringLiteral("Не выбран путь сохранения"));
        return;
    }
    saveMediaToPath(sourceUrl, QFileInfo(cleanPath).absoluteFilePath());
}

void AppController::saveMediaToPath(const QString &sourceUrl, const QString &targetPath)
{
    const QString trimmedUrl = sourceUrl.trimmed();
    if (trimmedUrl.isEmpty()) {
        emit mediaSaveFailed(QStringLiteral("Пустой URL медиафайла"));
        return;
    }

    const QString targetDir = QFileInfo(targetPath).absolutePath();
    if (targetPath.trimmed().isEmpty() || !QDir().mkpath(targetDir)) {
        emit mediaSaveFailed(QStringLiteral("Не удалось создать папку для сохранения: %1").arg(targetDir));
        return;
    }

    if (m_mediaCache && m_mediaCache->contains(trimmedUrl)) {
        finalizeSave(m_mediaCache->pathForUrl(trimmedUrl), targetPath, false);
        return;
    }

    // Потоковая загрузка во временный файл: без накопления всего видео в памяти и без фризов UI.
    const QString tmpPath = targetPath + QStringLiteral(".part");
    auto file = QSharedPointer<QFile>::create(tmpPath);
    if (!file->open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        emit mediaSaveFailed(QStringLiteral("Не удалось открыть файл для записи: %1").arg(tmpPath));
        return;
    }

    QNetworkRequest req((QUrl(trimmedUrl)));
    req.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("Rorno/1.0 (Windows Desktop)"));
    req.setTransferTimeout(30000);

    QNetworkReply *reply = m_nam.get(req);
    auto writeError = QSharedPointer<QString>::create();
    connect(reply, &QNetworkReply::readyRead, this, [reply, file, writeError]() {
        const QByteArray data = reply->readAll();
        if (!writeError->isEmpty()) return;
        if (file->write(data) != data.size()) {
            *writeError = file->errorString();
            reply->abort();
        }
    });
    connect(reply, &QNetworkReply::finished, this, [this, reply, file, writeError, tmpPath, targetPath, trimmedUrl]() {
        const QByteArray remaining = reply->readAll();
        if (writeError->isEmpty() && file->write(remaining) != remaining.size()) {
            *writeError = file->errorString();
        }
        if (writeError->isEmpty() && !file->flush()) {
            *writeError = file->errorString();
        }
        file->close();
        const QNetworkReply::NetworkError err = reply->error();
        const QString errStr = reply->errorString();
        reply->deleteLater();

        if (!writeError->isEmpty()) {
            QFile::remove(tmpPath);
            emit mediaSaveFailed(QStringLiteral("Не удалось записать временный файл: %1").arg(*writeError));
            return;
        }
        if (err != QNetworkReply::NoError) {
            QFile::remove(tmpPath);
            emit mediaSaveFailed(errStr);
            return;
        }
        if (QFileInfo(tmpPath).size() <= 0) {
            QFile::remove(tmpPath);
            emit mediaSaveFailed(QStringLiteral("Файл пуст"));
            return;
        }
        if (m_mediaCache) {
            m_mediaCache->storeFile(trimmedUrl, tmpPath);
        }
        finalizeSave(tmpPath, targetPath, true);
    });
}

void AppController::finalizeSave(const QString &srcPath, const QString &targetPath, bool removeSource)
{
    const auto reportFailure = [this, &targetPath](const QString &detail) {
        emit mediaSaveFailed(QStringLiteral("Не удалось записать файл %1: %2").arg(targetPath, detail));
    };

    QFile source(srcPath);
    if (!source.open(QIODevice::ReadOnly)) {
        reportFailure(source.errorString());
        return;
    }
    if (source.size() <= 0) {
        reportFailure(QStringLiteral("исходный файл пуст"));
        return;
    }

    QSaveFile target(targetPath);
    target.setDirectWriteFallback(false);
    if (!target.open(QIODevice::WriteOnly)) {
        reportFailure(target.errorString());
        return;
    }

    while (!source.atEnd()) {
        const QByteArray chunk = source.read(64 * 1024);
        if (chunk.isEmpty()) {
            if (source.atEnd()) break;
            const QString error = source.errorString();
            target.cancelWriting();
            reportFailure(error);
            return;
        }
        if (target.write(chunk) != chunk.size()) {
            const QString error = target.errorString();
            target.cancelWriting();
            reportFailure(error);
            return;
        }
    }

    if (source.error() != QFileDevice::NoError) {
        const QString error = source.errorString();
        target.cancelWriting();
        reportFailure(error);
        return;
    }
    if (!target.commit()) {
        reportFailure(target.errorString());
        return;
    }

    source.close();
    if (removeSource && !QFile::remove(srcPath)) {
        qWarning().noquote() << "Unable to remove temporary media file" << srcPath;
    }
    if (m_mediaCache) {
        m_mediaCache->recalculateSize();
    }
    emit mediaSaved(targetPath);
}

void AppController::loadCredentials()
{
    const QString path = credentialsFilePath();
    QFile file(path);
    if (!file.exists()) {
        return;
    }
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning().noquote() << "Unable to read credentials from" << path << file.errorString();
        return;
    }

    QJsonParseError parseError;
    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !doc.isObject()) {
        qWarning().noquote() << "Invalid credentials file" << path << parseError.errorString();
        return;
    }
    const QJsonObject obj = doc.object();
    m_apiKey = obj.value(QStringLiteral("apiKey")).toString().trimmed();
    m_userId = obj.value(QStringLiteral("userId")).toString().trimmed();
}

void AppController::saveCredentials()
{
    const QString path = credentialsFilePath();
    if (!QDir().mkpath(QFileInfo(path).absolutePath())) {
        emit credentialsStorageError(QStringLiteral("Не удалось создать папку для учетных данных: %1").arg(path));
        return;
    }

    QJsonObject obj;
    obj.insert(QStringLiteral("apiKey"), m_apiKey);
    obj.insert(QStringLiteral("userId"), m_userId);

    QSaveFile file(path);
    file.setDirectWriteFallback(false);
    if (!file.open(QIODevice::WriteOnly)) {
        emit credentialsStorageError(QStringLiteral("Не удалось сохранить учетные данные: %1").arg(file.errorString()));
        return;
    }
    const QByteArray data = QJsonDocument(obj).toJson(QJsonDocument::Indented);
    if (file.write(data) != data.size() || !file.commit()) {
        const QString error = file.errorString();
        file.cancelWriting();
        emit credentialsStorageError(QStringLiteral("Не удалось сохранить учетные данные: %1").arg(error));
    }
}

QString AppController::credentialsFilePath() const
{
    const QString base = m_platformHelper ? m_platformHelper->appDataDir() : QDir::currentPath();
    return QDir(base).filePath(QStringLiteral("credentials.json"));
}

QString AppController::buildTargetFilePath(const QString &sourceUrl,
                                            const QString &postId,
                                            const QString &extHint,
                                            const QString &targetDir) const
{
    QString ext = extHint.trimmed().toLower();
    if (!ext.isEmpty() && !ext.startsWith(QLatin1Char('.'))) {
        ext.prepend(QLatin1Char('.'));
    }
    const QRegularExpression validExtension(QStringLiteral("^\\.[a-z0-9]{1,5}$"));
    if (!validExtension.match(ext).hasMatch()) {
        ext.clear();
    }

    if (ext.isEmpty()) {
        const QString urlPath = QUrl(sourceUrl).path().toLower();
        const int dotPos = urlPath.lastIndexOf(QLatin1Char('.'));
        if (dotPos >= 0 && dotPos + 1 < urlPath.size()) {
            const QString candidate = urlPath.mid(dotPos);
            if (validExtension.match(candidate).hasMatch()) {
                ext = candidate;
            }
        }
    }
    if (ext.isEmpty()) {
        ext = QStringLiteral(".jpg");
    }

    QString cleanId = postId.trimmed().isEmpty() ? QStringLiteral("media") : postId.trimmed();
    cleanId.replace(QRegularExpression(QStringLiteral("[^A-Za-z0-9_-]")), QStringLiteral("_"));
    cleanId = cleanId.left(80);
    return QDir(targetDir).filePath(QStringLiteral("rorno_%1%2").arg(cleanId, ext));
}