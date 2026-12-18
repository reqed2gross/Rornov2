#include "MediaCache.h"

#include <QCryptographicHash>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QSaveFile>
#include <QTimer>
#include <QUrl>

MediaCache::MediaCache(const QString &rootDir, QObject *parent)
    : QObject(parent)
    , m_rootDir(QDir::cleanPath(rootDir))
{
    if (!QDir().mkpath(m_rootDir)) {
        m_cacheStatus = QStringLiteral("error");
        emit cacheOperationFailed(QStringLiteral("Не удалось создать каталог кэша: %1").arg(m_rootDir));
        return;
    }
    recalculateSize();
}

QString MediaCache::rootDir() const
{
    return m_rootDir;
}

qint64 MediaCache::totalSizeBytes() const
{
    return m_totalSizeBytes;
}

qint64 MediaCache::cachedFileCount() const
{
    return m_cachedFileCount;
}

QString MediaCache::cacheStatus() const
{
    return m_cacheStatus;
}

bool MediaCache::cacheAvailable() const
{
    return m_cachedFileCount > 0;
}

QString MediaCache::pathForUrl(const QString &url) const
{
    const QByteArray hash = QCryptographicHash::hash(url.toUtf8(), QCryptographicHash::Sha256).toHex();
    const QString pathPart = QUrl(url).path().toLower();
    QString ext;
    const int dotIdx = pathPart.lastIndexOf(QLatin1Char('.'));
    if (dotIdx >= 0 && dotIdx + 1 < pathPart.size()) {
        const QString rawExt = pathPart.mid(dotIdx + 1);
        if (rawExt.size() <= 5 && !rawExt.contains(QLatin1Char('/'))) {
            ext = QLatin1Char('.') + rawExt;
        }
    }
    return QDir(m_rootDir).filePath(QString::fromLatin1(hash) + ext);
}

bool MediaCache::contains(const QString &url) const
{
    if (url.trimmed().isEmpty()) {
        return false;
    }
    const QFileInfo fi(pathForUrl(url));
    return fi.exists() && fi.isFile() && fi.size() > 0;
}

bool MediaCache::storeFile(const QString &url, const QString &sourcePath)
{
    if (url.trimmed().isEmpty() || sourcePath.trimmed().isEmpty()) {
        emit cacheOperationFailed(QStringLiteral("Нельзя добавить в кэш файл без URL или пути"));
        return false;
    }
    if (m_cacheStatus == QStringLiteral("clearing")) {
        emit cacheOperationFailed(QStringLiteral("Кэш очищается; повторите сохранение позже"));
        return false;
    }

    const QFileInfo sourceInfo(sourcePath);
    if (!sourceInfo.exists() || !sourceInfo.isFile() || sourceInfo.size() <= 0) {
        emit cacheOperationFailed(QStringLiteral("Источник кэшируемого файла недоступен: %1").arg(sourcePath));
        return false;
    }

    const QString targetPath = pathForUrl(url);
    if (QFileInfo(targetPath).absoluteFilePath() == sourceInfo.absoluteFilePath()) {
        recalculateSize();
        return true;
    }
    if (!QDir().mkpath(m_rootDir)) {
        emit cacheOperationFailed(QStringLiteral("Не удалось создать каталог кэша: %1").arg(m_rootDir));
        return false;
    }

    QFile source(sourcePath);
    if (!source.open(QIODevice::ReadOnly)) {
        emit cacheOperationFailed(QStringLiteral("Не удалось прочитать файл для кэша: %1").arg(sourcePath));
        return false;
    }

    QSaveFile destination(targetPath);
    if (!destination.open(QIODevice::WriteOnly)) {
        emit cacheOperationFailed(QStringLiteral("Не удалось записать файл кэша: %1").arg(targetPath));
        return false;
    }

    QByteArray buffer(64 * 1024, Qt::Uninitialized);
    while (!source.atEnd()) {
        const qint64 bytesRead = source.read(buffer.data(), buffer.size());
        if (bytesRead < 0 || (bytesRead > 0 && destination.write(buffer.constData(), bytesRead) != bytesRead)) {
            destination.cancelWriting();
            emit cacheOperationFailed(QStringLiteral("Ошибка копирования файла в кэш: %1").arg(targetPath));
            return false;
        }
    }
    if (source.error() != QFileDevice::NoError || !destination.commit()) {
        emit cacheOperationFailed(QStringLiteral("Не удалось завершить запись файла кэша: %1").arg(targetPath));
        return false;
    }

    recalculateSize();
    return true;
}

void MediaCache::refresh()
{
    if (m_cacheStatus == QStringLiteral("clearing") || m_cacheStatus == QStringLiteral("checking")) {
        return;
    }
    m_cacheStatus = QStringLiteral("checking");
    emit cacheInfoChanged();
    QTimer::singleShot(0, this, [this]() { recalculateSize(); });
}

void MediaCache::clearCache()
{
    if (m_cacheStatus == QStringLiteral("clearing")) {
        return;
    }
    m_cacheStatus = QStringLiteral("clearing");
    emit cacheInfoChanged();
    QTimer::singleShot(0, this, [this]() { performClearCache(); });
}

void MediaCache::performClearCache()
{
    QDir cacheDir(m_rootDir);
    if (cacheDir.exists() && !cacheDir.removeRecursively()) {
        m_cacheStatus = QStringLiteral("error");
        emit cacheInfoChanged();
        const QString message = QStringLiteral("Не удалось полностью очистить кэш: %1").arg(m_rootDir);
        emit cacheOperationFailed(message);
        emit cacheOperationFinished(false);
        recalculateSize();
        return;
    }
    if (!QDir().mkpath(m_rootDir)) {
        m_cacheStatus = QStringLiteral("error");
        emit cacheInfoChanged();
        const QString message = QStringLiteral("Не удалось восстановить каталог кэша: %1").arg(m_rootDir);
        emit cacheOperationFailed(message);
        emit cacheOperationFinished(false);
        return;
    }

    recalculateSize();
    emit cacheOperationFinished(m_cacheStatus == QStringLiteral("absent"));
}

void MediaCache::recalculateSize()
{
    const qint64 previousSize = m_totalSizeBytes;
    const qint64 previousCount = m_cachedFileCount;
    const QString previousStatus = m_cacheStatus;

    qint64 total = 0;
    qint64 count = 0;
    const QFileInfo rootInfo(m_rootDir);
    if (!rootInfo.exists() || !rootInfo.isDir()) {
        m_totalSizeBytes = 0;
        m_cachedFileCount = 0;
        m_cacheStatus = QStringLiteral("absent");
    } else if (!rootInfo.isReadable()) {
        m_totalSizeBytes = 0;
        m_cachedFileCount = 0;
        m_cacheStatus = QStringLiteral("error");
        emit cacheOperationFailed(QStringLiteral("Нет доступа для проверки каталога кэша: %1").arg(m_rootDir));
    } else {
        QDirIterator it(m_rootDir, QDir::Files | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);
        while (it.hasNext()) {
            it.next();
            const QFileInfo fileInfo = it.fileInfo();
            if (!fileInfo.isFile()) {
                continue;
            }
            ++count;
            total += fileInfo.size();
        }
        m_totalSizeBytes = total;
        m_cachedFileCount = count;
        m_cacheStatus = count > 0 ? QStringLiteral("available") : QStringLiteral("absent");
    }

    if (previousSize != m_totalSizeBytes) {
        emit cacheChanged(m_totalSizeBytes);
    }
    if (previousCount != m_cachedFileCount || previousStatus != m_cacheStatus) {
        emit cacheInfoChanged();
    }
}
