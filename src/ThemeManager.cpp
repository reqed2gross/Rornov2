#include "ThemeManager.h"

#include <QEvent>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QPalette>

namespace {
QString canonicalThemeName(const QString &name)
{
    const QString key = name.trimmed().toLower();
    if (key == QStringLiteral("amoled")) return QStringLiteral("AMOLED");
    if (key == QStringLiteral("light") || key == QStringLiteral("daylight")
        || key == QStringLiteral("светлая")) return QStringLiteral("Light");
    if (key == QStringLiteral("system")) return QStringLiteral("System");
    return QStringLiteral("Rorno");
}
} // namespace

ThemeManager::ThemeManager(QObject *parent)
    : QObject(parent)
{
    m_systemPalette = QGuiApplication::palette();
    m_fontFamily = defaultFontFamily();
    rebuildPalette();
    qApp->installEventFilter(this);
}

QString ThemeManager::defaultFontFamily() const
{
    const QStringList families = QFontDatabase::families();
    for (const QString &family : families) {
        if (family.compare(QStringLiteral("Inter"), Qt::CaseInsensitive) == 0) {
            return family;
        }
    }

    const QString sysFont = QFontDatabase::systemFont(QFontDatabase::GeneralFont).family().trimmed();
    return sysFont.isEmpty() ? QStringLiteral("Segoe UI") : sysFont;
}

QString ThemeManager::themeName() const
{
    return m_themeName;
}

void ThemeManager::setThemeName(const QString &name)
{
    const QString clean = canonicalThemeName(name);
    if (m_themeName == clean) {
        return;
    }
    m_themeName = clean;
    rebuildPalette();
    emit appearanceChanged();
}

QString ThemeManager::fontFamily() const
{
    return m_fontFamily;
}

void ThemeManager::setFontFamily(const QString &family)
{
    const QString clean = family.trimmed().isEmpty() ? defaultFontFamily() : family.trimmed();
    if (m_fontFamily == clean) {
        return;
    }
    m_fontFamily = clean;
    emit appearanceChanged();
}

int ThemeManager::fontSizePt() const
{
    return m_fontSizePt;
}

bool ThemeManager::darkAppearance() const
{
    return m_darkAppearance;
}

void ThemeManager::setFontSizePt(int sizePt)
{
    const int clamped = qBound(10, sizePt, 24);
    if (m_fontSizePt == clamped) {
        return;
    }
    m_fontSizePt = clamped;
    emit appearanceChanged();
}

void ThemeManager::applyAppearance(const QString &themeName, const QString &fontFamily, int fontSizePt)
{
    const QString cleanTheme = canonicalThemeName(themeName);
    const QString cleanFont = fontFamily.trimmed().isEmpty() ? defaultFontFamily() : fontFamily.trimmed();
    const int clampedPt = qBound(10, fontSizePt, 24);

    bool changed = false;
    if (m_themeName != cleanTheme) {
        m_themeName = cleanTheme;
        rebuildPalette();
        changed = true;
    }
    if (m_fontFamily != cleanFont) {
        m_fontFamily = cleanFont;
        changed = true;
    }
    if (m_fontSizePt != clampedPt) {
        m_fontSizePt = clampedPt;
        changed = true;
    }

    if (changed) {
        emit appearanceChanged();
    }
}

QColor ThemeManager::bgColor() const
{
    return m_bgColor;
}

QColor ThemeManager::secondaryBgColor() const
{
    return m_secondaryBgColor;
}

QColor ThemeManager::surfaceColor() const
{
    return m_surfaceColor;
}

QColor ThemeManager::borderColor() const
{
    return m_borderColor;
}

QColor ThemeManager::textColor() const
{
    return m_textColor;
}

QColor ThemeManager::mutedText() const
{
    return m_mutedText;
}

QColor ThemeManager::accentColor() const
{
    return m_accentColor;
}

QColor ThemeManager::accentHoverColor() const
{
    return m_accentHoverColor;
}

bool ThemeManager::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == qApp && event->type() == QEvent::ApplicationPaletteChange && !m_applyingPalette) {
        m_systemPalette = QGuiApplication::palette();
        if (m_themeName.compare(QStringLiteral("System"), Qt::CaseInsensitive) == 0) {
            rebuildPalette();
            emit appearanceChanged();
        }
    }
    return QObject::eventFilter(watched, event);
}

void ThemeManager::setAccentColor(const QString &color)
{
    const QColor parsed(color.trimmed());
    if (!parsed.isValid()) return;
    if (m_hasCustomAccent && m_customAccent == parsed) return;
    m_customAccent = parsed;
    m_hasCustomAccent = true;
    rebuildPalette();
    emit appearanceChanged();
}

void ThemeManager::rebuildPalette()
{
    const QString key = m_themeName.trimmed().toLower();

    if (key == QStringLiteral("light") || key == QStringLiteral("daylight")) {
        m_bgColor = QColor(QStringLiteral("#F8FAFC"));
        m_secondaryBgColor = QColor(QStringLiteral("#F1F1F4"));
        m_surfaceColor = QColor(QStringLiteral("#E2E2E8"));
        m_borderColor = QColor(QStringLiteral("#D0D0D8"));
        m_textColor = QColor(QStringLiteral("#17171B"));
        m_mutedText = QColor(QStringLiteral("#666671"));
        m_accentColor = QColor(QStringLiteral("#FF7900"));
    } else if (key == QStringLiteral("system")) {
        m_bgColor = m_systemPalette.color(QPalette::Window);
        m_secondaryBgColor = m_systemPalette.color(QPalette::AlternateBase);
        m_surfaceColor = m_systemPalette.color(QPalette::Base);
        m_borderColor = m_systemPalette.color(QPalette::Mid);
        m_textColor = m_systemPalette.color(QPalette::WindowText);
        m_mutedText = m_systemPalette.color(QPalette::Mid);
        m_accentColor = QColor(QStringLiteral("#FF7900"));
    } else if (key == QStringLiteral("amoled")) {
        m_bgColor = QColor(QStringLiteral("#000000"));
        m_secondaryBgColor = QColor(QStringLiteral("#0B0B0D"));
        m_surfaceColor = QColor(QStringLiteral("#111114"));
        m_borderColor = QColor(QStringLiteral("#29292F"));
        m_textColor = QColor(QStringLiteral("#F5F5F5"));
        m_mutedText = QColor(QStringLiteral("#85858F"));
        m_accentColor = QColor(QStringLiteral("#FF7900"));
    } else {
        m_bgColor = QColor(QStringLiteral("#0B0B0D"));
        m_secondaryBgColor = QColor(QStringLiteral("#111114"));
        m_surfaceColor = QColor(QStringLiteral("#18181D"));
        m_borderColor = QColor(QStringLiteral("#29292F"));
        m_textColor = QColor(QStringLiteral("#F5F5F5"));
        m_mutedText = QColor(QStringLiteral("#85858F"));
        m_accentColor = QColor(QStringLiteral("#FF7900"));
    }

    m_darkAppearance = m_bgColor.lightnessF() < 0.5;

    if (m_hasCustomAccent) {
        m_accentColor = m_customAccent;
        m_accentHoverColor = m_customAccent.lighter(115);
    } else {
        m_accentHoverColor = QColor(QStringLiteral("#FF9A32"));
    }

    QPalette palette = m_systemPalette;
    if (key != QStringLiteral("system")) {
        palette.setColor(QPalette::Window, m_bgColor);
        palette.setColor(QPalette::WindowText, m_textColor);
        palette.setColor(QPalette::Base, m_surfaceColor);
        palette.setColor(QPalette::AlternateBase, m_secondaryBgColor);
        palette.setColor(QPalette::Text, m_textColor);
        palette.setColor(QPalette::Button, m_surfaceColor);
        palette.setColor(QPalette::ButtonText, m_textColor);
        palette.setColor(QPalette::Mid, m_borderColor);
        palette.setColor(QPalette::HighlightedText, m_textColor);
        palette.setColor(QPalette::PlaceholderText, m_mutedText);
    }
    palette.setColor(QPalette::Highlight, m_accentColor);
    palette.setColor(QPalette::Link, m_accentColor);

    m_applyingPalette = true;
    QGuiApplication::setPalette(palette);
    m_applyingPalette = false;
}
