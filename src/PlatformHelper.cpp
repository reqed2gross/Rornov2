#include "PlatformHelper.h"

#include <QDebug>
#include <QDir>
#include <QStandardPaths>

PlatformHelper::PlatformHelper(QObject *parent)
    : QObject(parent)
{
    const QStringList directories = {appDataDir(), cacheDir(), downloadsDir(), favoritesMediaDir()};
    for (const QString &directory : directories) {
        if (!QDir().mkpath(directory)) {
            qWarning().noquote() << "Unable to create application directory:" << directory;
        }
    }
}

QString PlatformHelper::appDataDir() const
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (base.isEmpty()) {
        base = QDir::homePath() + QStringLiteral("/.rorno");
    }
    return QDir::cleanPath(base);
}

QString PlatformHelper::cacheDir() const
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
    if (base.isEmpty()) {
        base = appDataDir() + QStringLiteral("/cache");
    }
    return QDir::cleanPath(base + QStringLiteral("/media_cache"));
}

QString PlatformHelper::downloadsDir() const
{
    QString downloads = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (downloads.isEmpty()) {
        downloads = QDir::home().filePath(QStringLiteral("Downloads"));
    }
    return QDir::cleanPath(QDir(downloads).filePath(QStringLiteral("Rorno")));
}

QString PlatformHelper::favoritesMediaDir() const
{
    return QDir::cleanPath(QDir(appDataDir()).filePath(QStringLiteral("Favorites")));
}


