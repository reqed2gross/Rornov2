#include "HotkeysManager.h"

#include <QStringList>

HotkeysManager::HotkeysManager(QObject *parent)
    : QObject(parent)
{
}

bool HotkeysManager::matchesPlaybackKey(int key,
                                        int modifiers,
                                        const QString &text,
                                        const QString &configuredKeys) const
{
    constexpr int blockedModifiers = static_cast<int>(Qt::ControlModifier)
                                     | static_cast<int>(Qt::AltModifier)
                                     | static_cast<int>(Qt::MetaModifier);
    if ((modifiers & blockedModifiers) != 0) {
        return false;
    }

    const QString normalizedText = text.toCaseFolded();
    const QStringList aliases = configuredKeys.split(QLatin1Char(';'), Qt::SkipEmptyParts);
    for (const QString &rawAlias : aliases) {
        const QString alias = rawAlias.trimmed().toCaseFolded();
        if (alias.isEmpty()) {
            continue;
        }
        if (alias == QStringLiteral("space") && key == Qt::Key_Space) {
            return true;
        }
        if (alias == QStringLiteral("j")
            && (key == Qt::Key_J || normalizedText == QStringLiteral("j")
                || normalizedText == QStringLiteral("о") || key == 0x041E || key == 0x043E)) {
            return true;
        }
        if (alias == QStringLiteral("о")
            && (normalizedText == QStringLiteral("о") || key == 0x041E || key == 0x043E)) {
            return true;
        }
        if (alias.size() == 1) {
            const QChar character = alias.at(0);
            if (normalizedText == alias || key == character.unicode()
                || key == character.toUpper().unicode()) {
                return true;
            }
        }
    }
    return false;
}

QString HotkeysManager::helpSectionText() const
{
    return QStringLiteral(
        "Клавиатура и мышь:\n"
        "• Ctrl+F или / — перейти к поиску; Ctrl+1–3 — переключить вкладку\n"
        "• Ctrl+B — свернуть боковую панель; Ctrl+L — заблокировать приложение\n"
        "• F5 или Ctrl+R — обновить ленту; F11 — полноэкранный режим\n"
        "• Esc — закрыть просмотр/оверлей или выйти из полноэкранного режима\n"
        "• В просмотрщике: A/D — предыдущий/следующий пост, S — закрыть пост, F — полноэкранный режим\n"
        "• Для медиа: Space, J/О или K — пауза/воспроизведение; эти клавиши настраиваются в параметрах\n"
        "• Для видео: ←/→ — ±5 сек, L — +10 сек; ↑/↓ — громкость, M — звук; Ctrl+S — скачать"
        );
}