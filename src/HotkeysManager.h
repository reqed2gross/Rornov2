#pragma once

#include <QObject>
#include <QString>

class HotkeysManager : public QObject
{
    Q_OBJECT

public:
    explicit HotkeysManager(QObject *parent = nullptr);

    Q_INVOKABLE bool matchesPlaybackKey(int key,
                                        int modifiers,
                                        const QString &text,
                                        const QString &configuredKeys) const;
    Q_INVOKABLE QString helpSectionText() const;
};