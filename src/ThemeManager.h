#pragma once

#include <QColor>
#include <QObject>
#include <QPalette>
#include <QString>

class ThemeManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString themeName READ themeName WRITE setThemeName NOTIFY appearanceChanged)
    Q_PROPERTY(QString fontFamily READ fontFamily WRITE setFontFamily NOTIFY appearanceChanged)
    Q_PROPERTY(int fontSizePt READ fontSizePt WRITE setFontSizePt NOTIFY appearanceChanged)
    Q_PROPERTY(bool darkAppearance READ darkAppearance NOTIFY appearanceChanged)
    Q_PROPERTY(QColor bgColor READ bgColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor secondaryBgColor READ secondaryBgColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor borderColor READ borderColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor textColor READ textColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor mutedText READ mutedText NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accentColor READ accentColor NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accentHoverColor READ accentHoverColor NOTIFY appearanceChanged)

public:
    explicit ThemeManager(QObject *parent = nullptr);

    Q_INVOKABLE void applyAppearance(const QString &themeName, const QString &fontFamily, int fontSizePt);

    QString themeName() const;
    void setThemeName(const QString &name);

    QString fontFamily() const;
    void setFontFamily(const QString &family);

    int fontSizePt() const;
    void setFontSizePt(int sizePt);
    bool darkAppearance() const;

    QColor bgColor() const;
    QColor secondaryBgColor() const;
    QColor surfaceColor() const;
    QColor borderColor() const;
    QColor textColor() const;
    QColor mutedText() const;
    QColor accentColor() const;
    QColor accentHoverColor() const;
    void setAccentColor(const QString &color);

signals:
    void appearanceChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    QString defaultFontFamily() const;
    void rebuildPalette();

    QString m_themeName = QStringLiteral("Rorno");
    QString m_fontFamily;
    int m_fontSizePt = 12;
    bool m_darkAppearance = true;

    QColor m_bgColor = QColor(QStringLiteral("#0B0B0D"));
    QColor m_secondaryBgColor = QColor(QStringLiteral("#111114"));
    QColor m_surfaceColor = QColor(QStringLiteral("#18181D"));
    QColor m_borderColor = QColor(QStringLiteral("#29292F"));
    QColor m_textColor = QColor(QStringLiteral("#F5F5F5"));
    QColor m_mutedText = QColor(QStringLiteral("#85858F"));
    QColor m_accentColor = QColor(QStringLiteral("#FF7900"));
    QColor m_accentHoverColor = QColor(QStringLiteral("#FF9A32"));
    QColor m_customAccent;
    QPalette m_systemPalette;
    bool m_hasCustomAccent = false;
    bool m_applyingPalette = false;
};