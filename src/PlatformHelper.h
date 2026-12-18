#pragma once

#include <QObject>
#include <QString>

class PlatformHelper : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString appDataDir READ appDataDir CONSTANT)
    Q_PROPERTY(QString cacheDir READ cacheDir CONSTANT)
    Q_PROPERTY(QString downloadsDir READ downloadsDir CONSTANT)
    Q_PROPERTY(QString favoritesMediaDir READ favoritesMediaDir CONSTANT)

public:
    explicit PlatformHelper(QObject *parent = nullptr);

    QString appDataDir() const;
    QString cacheDir() const;
    QString downloadsDir() const;
    QString favoritesMediaDir() const;
};
