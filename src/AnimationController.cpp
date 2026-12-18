#include "AnimationController.h"

#include <QCoreApplication>

AnimationController::AnimationController(QObject *parent)
    : QObject(parent)
{
    m_frames = {
        QStringLiteral("⠋"),
        QStringLiteral("⠙"),
        QStringLiteral("⠹"),
        QStringLiteral("⠸"),
        QStringLiteral("⠼"),
        QStringLiteral("⠴"),
        QStringLiteral("⠦"),
        QStringLiteral("⠧"),
        QStringLiteral("⠇"),
        QStringLiteral("⠏")
    };

    m_idleTimer.setSingleShot(true);
    connect(&m_idleTimer, &QTimer::timeout, this, &AnimationController::idleTimeout);

    m_inactivityLockTimer.setSingleShot(true);
    connect(&m_inactivityLockTimer, &QTimer::timeout,
            this, &AnimationController::inactivityLockTimeout);
    if (QCoreApplication::instance()) {
        QCoreApplication::instance()->installEventFilter(this);
    }

    m_skeletonTimer.setInterval(120);
    connect(&m_skeletonTimer, &QTimer::timeout, this, &AnimationController::onSkeletonTimerTick);

    m_hudTimer.setSingleShot(true);
    m_hudTimer.setInterval(3000);
    connect(&m_hudTimer, &QTimer::timeout, this, &AnimationController::hudHideTimeout);
}

int AnimationController::idleTimeoutMs() const
{
    return m_idleTimeoutMs;
}

void AnimationController::setIdleTimeoutMs(int timeoutMs)
{
    const int clamped = qMax(500, timeoutMs);
    if (m_idleTimeoutMs == clamped) {
        return;
    }
    m_idleTimeoutMs = clamped;
    m_idleTimer.setInterval(m_idleTimeoutMs);
    emit idleTimeoutChanged(m_idleTimeoutMs);
}

void AnimationController::startIdleTimer(bool active)
{
    if (!active) {
        stopIdleTimer();
        return;
    }
    m_idleTimer.start(m_idleTimeoutMs);
}

void AnimationController::stopIdleTimer()
{
    m_idleTimer.stop();
}

void AnimationController::setInactivityLockTimeoutMs(int timeoutMs)
{
    const int bounded = timeoutMs <= 0 ? 0 : qBound(60000, timeoutMs, 900000);
    if (m_inactivityLockTimeoutMs == bounded) return;
    m_inactivityLockTimeoutMs = bounded;
    if (m_inactivityLockActive && bounded > 0) {
        m_inactivityLockTimer.start(bounded);
    } else {
        m_inactivityLockTimer.stop();
    }
}

void AnimationController::startInactivityLockTimer(bool active)
{
    m_inactivityLockActive = active && m_inactivityLockTimeoutMs > 0;
    if (m_inactivityLockActive) {
        m_inactivityLockTimer.start(m_inactivityLockTimeoutMs);
    } else {
        m_inactivityLockTimer.stop();
    }
}

bool AnimationController::eventFilter(QObject *watched, QEvent *event)
{
    if (m_inactivityLockActive && event) {
        switch (event->type()) {
        case QEvent::KeyPress:
        case QEvent::MouseButtonPress:
        case QEvent::MouseMove:
        case QEvent::Wheel:
        case QEvent::TouchBegin:
        case QEvent::TouchUpdate:
            m_inactivityLockTimer.start(m_inactivityLockTimeoutMs);
            break;
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
}

void AnimationController::startSkeleton(const QString &baseText)
{
    m_baseText = baseText;
    m_frameIndex = 0;
    emit skeletonTick(nextSkeletonFrame());
    m_skeletonTimer.start();
}

void AnimationController::stopSkeleton()
{
    m_skeletonTimer.stop();
}

QString AnimationController::nextSkeletonFrame()
{
    const QString spinner = m_frames.at(m_frameIndex % m_frames.size());
    ++m_frameIndex;
    if (m_baseText.trimmed().isEmpty()) {
        return spinner;
    }
    return QStringLiteral("%1 %2").arg(spinner, m_baseText);
}

void AnimationController::startHudTimer(int customMs)
{
    const int ms = (customMs > 0) ? customMs : 3000;
    m_hudTimer.start(ms);
}

void AnimationController::stopHudTimer()
{
    m_hudTimer.stop();
}

void AnimationController::onSkeletonTimerTick()
{
    emit skeletonTick(nextSkeletonFrame());
}