#pragma once

#include <QObject>
#include <QString>

class MediaCache : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString rootDir READ rootDir CONSTANT)
    Q_PROPERTY(qint64 totalSizeBytes READ totalSizeBytes NOTIFY cacheChanged)
    Q_PROPERTY(qint64 cachedFileCount READ cachedFileCount NOTIFY cacheInfoChanged)
    Q_PROPERTY(QString cacheStatus READ cacheStatus NOTIFY cacheInfoChanged)
    Q_PROPERTY(bool cacheAvailable READ cacheAvailable NOTIFY cacheInfoChanged)

public:
    explicit MediaCache(const QString &rootDir, QObject *parent = nullptr);

    QString rootDir() const;
    qint64 totalSizeBytes() const;
    qint64 cachedFileCount() const;
    QString cacheStatus() const;
    bool cacheAvailable() const;

    Q_INVOKABLE QString pathForUrl(const QString &url) const;
    Q_INVOKABLE bool contains(const QString &url) const;
    Q_INVOKABLE bool storeFile(const QString &url, const QString &sourcePath);
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void clearCache();

    void recalculateSize();

signals:
    void cacheChanged(qint64 newSizeBytes);
    void cacheInfoChanged();
    void cacheOperationFailed(const QString &message);
    void cacheOperationFinished(bool success);

private:
    void performClearCache();

    QString m_rootDir;
    QString m_cacheStatus = QStringLiteral("checking");
    qint64 m_totalSizeBytes = 0;
    qint64 m_cachedFileCount = 0;
};