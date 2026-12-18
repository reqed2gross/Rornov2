#pragma once

#include <QObject>
#include <QEvent>
#include <QString>
#include <QStringList>
#include <QTimer>

class AnimationController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int idleTimeoutMs READ idleTimeoutMs WRITE setIdleTimeoutMs NOTIFY idleTimeoutChanged)

public:
    explicit AnimationController(QObject *parent = nullptr);

    int idleTimeoutMs() const;
    void setIdleTimeoutMs(int timeoutMs);

    Q_INVOKABLE void startIdleTimer(bool active = true);
    Q_INVOKABLE void stopIdleTimer();
    Q_INVOKABLE void setInactivityLockTimeoutMs(int timeoutMs);
    Q_INVOKABLE void startInactivityLockTimer(bool active = true);
    Q_INVOKABLE void startSkeleton(const QString &baseText);
    Q_INVOKABLE void stopSkeleton();
    Q_INVOKABLE QString nextSkeletonFrame();
    Q_INVOKABLE void startHudTimer(int customMs = -1);
    Q_INVOKABLE void stopHudTimer();

signals:
    void idleTimeoutChanged(int timeoutMs);
    void idleTimeout();
    void inactivityLockTimeout();
    void skeletonTick(const QString &frameText);
    void hudHideTimeout();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private slots:
    void onSkeletonTimerTick();

private:
    int m_idleTimeoutMs = 4500;
    int m_inactivityLockTimeoutMs = 0;
    bool m_inactivityLockActive = false;
    int m_frameIndex = 0;
    QString m_baseText;
    QStringList m_frames;
    QTimer m_idleTimer;
    QTimer m_inactivityLockTimer;
    QTimer m_skeletonTimer;
    QTimer m_hudTimer;
};