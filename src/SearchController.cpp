#include "SearchController.h"
#include "MediaType.h"

#include <QDateTime>
#include <QRegularExpression>
#include <QVariantMap>
#include <algorithm>
#include <cmath>

SearchController::SearchController(QObject *parent)
    : QObject(parent)
{
}

QString SearchController::blacklistRaw() const
{
    return m_blacklist.join(QStringLiteral(", "));
}

QStringList SearchController::blacklist() const
{
    return m_blacklist;
}

void SearchController::setBlacklist(const QStringList &tags)
{
    QStringList normalized;
    normalized.reserve(tags.size());
    for (const QString &rawTag : tags) {
        const QString clean = rawTag.trimmed().toLower();
        if (!clean.isEmpty() && !normalized.contains(clean)) {
            normalized.append(clean);
        }
    }

    if (m_blacklist == normalized) {
        return;
    }

    m_blacklist = normalized;
    emit blacklistChanged(m_blacklist);
}

void SearchController::setBlacklistFromRaw(const QString &raw)
{
    setBlacklist(parseTokens(raw));
}

QVariantList SearchController::filterVariantPosts(const QVariantList &source) const
{
    if (m_blacklist.isEmpty()) {
        return source;
    }

    QVariantList result;
    result.reserve(source.size());

    for (const QVariant &item : source) {
        const QVariantMap postMap = item.toMap();
        const QStringList tags = postTagsList(postMap);

        bool blocked = false;
        for (const QString &badTag : m_blacklist) {
            if (tags.contains(badTag)) {
                blocked = true;
                break;
            }
        }

        if (!blocked) {
            result.append(item);
        }
    }

    return result;
}

QVariantList SearchController::filterAndSortPosts(const QVariantList &source,
                                                   const QStringList &mediaTypes,
                                                   const QString &sortMode) const
{
    QVariantList result;
    result.reserve(source.size());
    const QVariantList unblocked = filterVariantPosts(source);

    for (const QVariant &item : unblocked) {
        const QVariantMap post = item.toMap();
        const QString type = MediaType::searchType(MediaType::fromPost(post));
        if (!type.isEmpty() && mediaTypes.contains(type)) {
            result.append(item);
        }
    }

    const QString mode = sortMode == QStringLiteral("best")
                             || sortMode == QStringLiteral("viewed")
                             || sortMode == QStringLiteral("newest")
                         ? sortMode
                         : QStringLiteral("top");
    const auto numericValue = [](const QVariantMap &post, const QString &key) {
        bool ok = false;
        const double value = post.value(key).toDouble(&ok);
        return ok && std::isfinite(value) ? value : 0.0;
    };
    const auto postDate = [](const QVariantMap &post) {
        const QString value = post.value(QStringLiteral("createdAt")).toString();
        QDateTime date = QDateTime::fromString(value, Qt::ISODateWithMs);
        if (!date.isValid()) {
            date = QDateTime::fromString(value, Qt::ISODate);
        }
        return date;
    };

    std::stable_sort(result.begin(), result.end(), [&](const QVariant &leftValue, const QVariant &rightValue) {
        const QVariantMap left = leftValue.toMap();
        const QVariantMap right = rightValue.toMap();
        const double leftScore = numericValue(left, QStringLiteral("score"));
        const double rightScore = numericValue(right, QStringLiteral("score"));
        const double leftViews = numericValue(left, QStringLiteral("viewCount"));
        const double rightViews = numericValue(right, QStringLiteral("viewCount"));

        if (mode == QStringLiteral("newest")) {
            const QDateTime leftDate = postDate(left);
            const QDateTime rightDate = postDate(right);
            if (leftDate.isValid() != rightDate.isValid()) {
                return leftDate.isValid();
            }
            if (leftDate.isValid() && leftDate != rightDate) {
                return leftDate > rightDate;
            }
        } else if (mode == QStringLiteral("viewed") && leftViews != rightViews) {
            return leftViews > rightViews;
        } else if (mode == QStringLiteral("best")) {
            const double leftRatio = leftScore / qMax(1.0, leftViews);
            const double rightRatio = rightScore / qMax(1.0, rightViews);
            if (leftRatio != rightRatio) {
                return leftRatio > rightRatio;
            }
        }

        if (leftScore != rightScore) {
            return leftScore > rightScore;
        }
        if (leftViews != rightViews) {
            return leftViews > rightViews;
        }
        return numericValue(left, QStringLiteral("id")) > numericValue(right, QStringLiteral("id"));
    });
    return result;
}

QStringList SearchController::parseTokens(const QString &raw)
{
    static const QRegularExpression splitter(QStringLiteral("[\\s,]+"));
    const QStringList parts = raw.split(splitter, Qt::SkipEmptyParts);
    QStringList out;
    out.reserve(parts.size());
    for (const QString &p : parts) {
        const QString t = p.trimmed().toLower();
        if (!t.isEmpty() && !out.contains(t)) {
            out.append(t);
        }
    }
    return out;
}

QStringList SearchController::postTagsList(const QVariantMap &postMap)
{
    static const QRegularExpression spaceSplit(QStringLiteral("\\s+"));
    const QVariant rawTags = postMap.value(QStringLiteral("tags"));

    if (rawTags.canConvert<QStringList>()) {
        const QStringList list = rawTags.toStringList();
        if (!list.isEmpty() && !(list.size() == 1 && list.first().contains(spaceSplit))) {
            QStringList out;
            for (const QString &t : list) {
                const QString clean = t.trimmed().toLower();
                if (!clean.isEmpty()) {
                    out.append(clean);
                }
            }
            return out;
        }
    }

    const QString joined = rawTags.toString().trimmed().toLower();
    if (joined.isEmpty()) {
        return {};
    }
    return joined.split(spaceSplit, Qt::SkipEmptyParts);
}