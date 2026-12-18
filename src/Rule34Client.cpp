#include "Rule34Client.h"
#include "MediaType.h"

#include <QDebug>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QRegularExpression>
#include <QUrl>
#include <QUrlQuery>

namespace {

QString diagnosticUrl(const QUrl &url)
{
    QUrl safeUrl = url;
    const QUrlQuery query(url);
    QUrlQuery safeQuery;
    const auto items = query.queryItems(QUrl::FullyDecoded);
    for (const auto &item : items) {
        const QString key = item.first;
        const QString value = key.compare(QStringLiteral("api_key"), Qt::CaseInsensitive) == 0
                                  || key.compare(QStringLiteral("user_id"), Qt::CaseInsensitive) == 0
                              ? QStringLiteral("<redacted>")
                              : item.second;
        safeQuery.addQueryItem(key, value);
    }
    safeUrl.setQuery(safeQuery);
    return safeUrl.toString(QUrl::FullyEncoded);
}

QString responseSnippet(const QByteArray &payload)
{
    QString snippet = QString::fromUtf8(payload.left(240));
    snippet.replace(QLatin1Char('\n'), QLatin1Char(' '));
    snippet.replace(QLatin1Char('\r'), QLatin1Char(' '));
    snippet.replace(QLatin1Char('\t'), QLatin1Char(' '));
    return snippet;
}

void logResponseFailure(const char *operation,
                        const QUrl &url,
                        int httpStatus,
                        const QByteArray &payload,
                        const QString &reason)
{
    qWarning().noquote() << "[Rule34Client]" << operation << "failed:" << reason
                         << "HTTP" << httpStatus
                         << "URL" << diagnosticUrl(url)
                         << "response snippet:" << responseSnippet(payload);
}

} // namespace

Rule34Client::Rule34Client(QObject *parent)
    : QObject(parent)
{
    m_nam.setTransferTimeout(15000);
}

bool Rule34Client::busy() const
{
    return m_busy;
}

void Rule34Client::setBusy(bool value)
{
    if (m_busy == value) {
        return;
    }
    m_busy = value;
    emit busyChanged(m_busy);
}

void Rule34Client::setCredentials(const QString &apiKey, const QString &userId)
{
    m_apiKey = apiKey.trimmed();
    m_userId = userId.trimmed();
}

void Rule34Client::cancelRequests()
{
    if (m_activePostsReply) {
        QNetworkReply *r = m_activePostsReply.data();
        m_activePostsReply.clear();
        r->abort();
        r->deleteLater();
    }

    if (m_activeAutocompleteReply) {
        QNetworkReply *r = m_activeAutocompleteReply.data();
        m_activeAutocompleteReply.clear();
        r->abort();
        r->deleteLater();
    }

    m_activeMetaRequests = 0;
    setBusy(false);
}

void Rule34Client::fetchPosts(const QString &tags, int page, int limit)
{
    if (m_activePostsReply) {
        QNetworkReply *prev = m_activePostsReply.data();
        m_activePostsReply.clear();
        prev->abort();
        prev->deleteLater();
    }

    const int safePage = qMax(0, page);
    const int safeLimit = qBound(1, limit, 100);

    QUrl url(QStringLiteral("https://api.rule34.xxx/index.php"));
    QUrlQuery query;
    query.addQueryItem(QStringLiteral("page"), QStringLiteral("dapi"));
    query.addQueryItem(QStringLiteral("s"), QStringLiteral("post"));
    query.addQueryItem(QStringLiteral("q"), QStringLiteral("index"));
    query.addQueryItem(QStringLiteral("json"), QStringLiteral("1"));
    query.addQueryItem(QStringLiteral("pid"), QString::number(safePage));
    query.addQueryItem(QStringLiteral("limit"), QString::number(safeLimit));
    if (!tags.trimmed().isEmpty()) {
        query.addQueryItem(QStringLiteral("tags"), tags.trimmed());
    }
    if (!m_apiKey.isEmpty() && !m_userId.isEmpty()) {
        query.addQueryItem(QStringLiteral("api_key"), m_apiKey);
        query.addQueryItem(QStringLiteral("user_id"), m_userId);
    }
    url.setQuery(query);

    QNetworkRequest req(url);
    req.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("Rule34App-Rorno/1.0"));
    req.setRawHeader("Accept", "application/json, text/plain, */*");

    QNetworkReply *reply = m_nam.get(req);
    m_activePostsReply = reply;
    setBusy(true);

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onPostsReplyFinished(reply);
    });
}

void Rule34Client::fetchPostMeta(const QString &postId)
{
    const QString cleanId = postId.trimmed();
    if (cleanId.isEmpty()) {
        return;
    }

    QUrl url(QStringLiteral("https://api.rule34.xxx/index.php"));
    QUrlQuery query;
    query.addQueryItem(QStringLiteral("page"), QStringLiteral("dapi"));
    query.addQueryItem(QStringLiteral("s"), QStringLiteral("post"));
    query.addQueryItem(QStringLiteral("q"), QStringLiteral("index"));
    query.addQueryItem(QStringLiteral("json"), QStringLiteral("1"));
    query.addQueryItem(QStringLiteral("id"), cleanId);
    if (!m_apiKey.isEmpty() && !m_userId.isEmpty()) {
        query.addQueryItem(QStringLiteral("api_key"), m_apiKey);
        query.addQueryItem(QStringLiteral("user_id"), m_userId);
    }
    url.setQuery(query);

    QNetworkRequest req(url);
    req.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("Rule34App-Rorno/1.0"));
    req.setRawHeader("Accept", "application/json, text/plain, */*");

    ++m_activeMetaRequests;
    QNetworkReply *reply = m_nam.get(req);
    connect(reply, &QNetworkReply::finished, this, [this, reply, cleanId]() {
        onMetaReplyFinished(reply, cleanId);
    });
}

void Rule34Client::fetchTagSuggestions(const QString &prefix)
{
    if (m_activeAutocompleteReply) {
        QNetworkReply *prev = m_activeAutocompleteReply.data();
        m_activeAutocompleteReply.clear();
        prev->abort();
        prev->deleteLater();
    }

    const QString clean = prefix.trimmed();
    if (clean.isEmpty()) {
        emit tagSuggestionsLoaded(QVariantList{});
        return;
    }

    QUrl url(QStringLiteral("https://api.rule34.xxx/autocomplete.php"));
    QUrlQuery query;
    query.addQueryItem(QStringLiteral("q"), clean);
    url.setQuery(query);

    QNetworkRequest req(url);
    req.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("Rule34App-Rorno/1.0"));
    req.setRawHeader("Accept", "application/json, text/plain, */*");

    QNetworkReply *reply = m_nam.get(req);
    m_activeAutocompleteReply = reply;

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onAutocompleteReplyFinished(reply);
    });
}

QString Rule34Client::normalizeMediaUrl(const QString &rawUrl)
{
    QString u = rawUrl.trimmed();
    if (u.startsWith(QStringLiteral("//"))) {
        u.prepend(QStringLiteral("https:"));
    }
    return u;
}

QByteArray Rule34Client::sanitizeJsonPayload(const QByteArray &raw)
{
    QByteArray cleaned = raw;

    if (cleaned.startsWith("\xEF\xBB\xBF")) {
        cleaned.remove(0, 3);
    }

    QByteArray out;
    out.reserve(cleaned.size());
    bool inString = false;
    bool escaped = false;

    for (int i = 0; i < cleaned.size(); ++i) {
        const unsigned char ch = static_cast<unsigned char>(cleaned.at(i));
        if (escaped) {
            out.append(static_cast<char>(ch));
            escaped = false;
            continue;
        }
        if (inString && ch == '\\') {
            out.append('\\');
            escaped = true;
            continue;
        }
        if (ch == '"') {
            inString = !inString;
            out.append('"');
            continue;
        }
        if (inString && ch < 0x20) {
            if (ch == '\n') {
                out.append("\\n");
            } else if (ch == '\r') {
                out.append("\\r");
            } else if (ch == '\t') {
                out.append("\\t");
            } else {
                out.append("\\u00");
                const char hex[] = "0123456789abcdef";
                out.append(hex[(ch >> 4) & 0x0F]);
                out.append(hex[ch & 0x0F]);
            }
            continue;
        }
        out.append(static_cast<char>(ch));
    }

    QString str = QString::fromUtf8(out);
    str.replace(QRegularExpression(QStringLiteral(R"((?<![A-Za-z0-9_\"])-?NaN(?![A-Za-z0-9_\"])|(?<![A-Za-z0-9_\"])[+-]?Infinity(?![A-Za-z0-9_\"]))")),
                QStringLiteral("null"));

    const int arrIdx = str.indexOf(QLatin1Char('['));
    const int objIdx = str.indexOf(QLatin1Char('{'));
    int startIdx = -1;
    if (arrIdx >= 0 && objIdx >= 0) {
        startIdx = qMin(arrIdx, objIdx);
    } else if (arrIdx >= 0) {
        startIdx = arrIdx;
    } else if (objIdx >= 0) {
        startIdx = objIdx;
    }
    if (startIdx > 0) {
        str = str.mid(startIdx);
    }

    return str.trimmed().toUtf8();
}

bool Rule34Client::parseJsonDocumentRobust(const QByteArray &raw, QJsonDocument &outDoc, QJsonParseError &outErr)
{
    const QByteArray trimmed = raw.trimmed();
    if (trimmed.isEmpty()) {
        outErr.offset = 0;
        outErr.error = QJsonParseError::IllegalValue;
        return false;
    }

    outDoc = QJsonDocument::fromJson(trimmed, &outErr);
    if (outErr.error == QJsonParseError::NoError && !outDoc.isNull()) {
        return true;
    }

    const QByteArray sanitized = sanitizeJsonPayload(trimmed);
    if (sanitized.isEmpty()) {
        outErr.offset = 0;
        outErr.error = QJsonParseError::IllegalValue;
        return false;
    }

    QJsonParseError retryErr;
    const QJsonDocument retryDoc = QJsonDocument::fromJson(sanitized, &retryErr);
    if (retryErr.error == QJsonParseError::NoError && !retryDoc.isNull()) {
        outDoc = retryDoc;
        outErr = retryErr;
        return true;
    }

    outErr = retryErr;
    return false;
}

QVariantMap Rule34Client::parsePostElement(const QVariantMap &rawMap) const
{
    const QString idStr = rawMap.value(QStringLiteral("id")).toString().trimmed();
    const QString fileUrl = normalizeMediaUrl(rawMap.value(QStringLiteral("file_url")).toString());
    const QString previewUrl = normalizeMediaUrl(rawMap.value(QStringLiteral("preview_url")).toString());
    const QString sampleUrl = normalizeMediaUrl(rawMap.value(QStringLiteral("sample_url")).toString());
    const QString tags = rawMap.value(QStringLiteral("tags")).toString().trimmed();

    const int width = rawMap.value(QStringLiteral("width")).toInt();
    const int height = rawMap.value(QStringLiteral("height")).toInt();
    const int score = rawMap.value(QStringLiteral("score")).toInt();
    const qint64 viewCount = rawMap.value(QStringLiteral("view_count")).toLongLong();

    const MediaType::Kind mediaKind = MediaType::fromUrl(fileUrl);
    const bool isVideo = mediaKind == MediaType::Kind::Video;
    const bool isGif = mediaKind == MediaType::Kind::Gif;
    const bool isAudio = mediaKind == MediaType::Kind::Audio;

    QVariantMap post;
    post.insert(QStringLiteral("id"), idStr);
    post.insert(QStringLiteral("fileUrl"), fileUrl);
    post.insert(QStringLiteral("previewUrl"), previewUrl.isEmpty() ? sampleUrl : previewUrl);
    post.insert(QStringLiteral("sampleUrl"), sampleUrl.isEmpty() ? fileUrl : sampleUrl);
    post.insert(QStringLiteral("tags"), tags);
    post.insert(QStringLiteral("width"), width);
    post.insert(QStringLiteral("height"), height);
    post.insert(QStringLiteral("score"), score);
    post.insert(QStringLiteral("viewCount"), viewCount);
    post.insert(QStringLiteral("createdAt"), rawMap.value(QStringLiteral("created_at")));
    post.insert(QStringLiteral("isVideo"), isVideo);
    post.insert(QStringLiteral("isGif"), isGif);
    post.insert(QStringLiteral("isAudio"), isAudio);
    return post;
}

void Rule34Client::onPostsReplyFinished(QNetworkReply *reply)
{
    if (!reply) {
        return;
    }

    const bool isCurrent = (m_activePostsReply.data() == reply);
    if (isCurrent) {
        m_activePostsReply.clear();
    }

    const auto err = reply->error();
    const QString errStr = reply->errorString();
    const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    const QUrl responseUrl = reply->url();
    const QByteArray payload = reply->readAll();
    reply->deleteLater();

    if (isCurrent) {
        setBusy(false);
    }

    if (!isCurrent || err == QNetworkReply::OperationCanceledError) {
        return;
    }

    if (err != QNetworkReply::NoError || httpStatus < 200 || httpStatus >= 300) {
        const QString reason = err != QNetworkReply::NoError
                                   ? (errStr.isEmpty() ? QStringLiteral("Ошибка сети") : errStr)
                                   : QStringLiteral("HTTP %1").arg(httpStatus);
        logResponseFailure("posts request", responseUrl, httpStatus, payload, reason);
        emit requestFailed(QStringLiteral("Не удалось загрузить посты: %1").arg(reason));
        return;
    }

    if (payload.trimmed().isEmpty()) {
        const QString reason = QStringLiteral("API вернул пустое тело ответа");
        logResponseFailure("posts request", responseUrl, httpStatus, payload, reason);
        emit requestFailed(QStringLiteral("Пустой ответ API (HTTP %1)").arg(httpStatus));
        return;
    }

    QJsonParseError parseErr;
    QJsonDocument doc;
    if (!parseJsonDocumentRobust(payload, doc, parseErr)) {
        const QString reason = parseErr.errorString().isEmpty()
                                   ? QStringLiteral("illegal value")
                                   : parseErr.errorString();
        logResponseFailure("JSON parse", responseUrl, httpStatus, payload,
                           QStringLiteral("%1 at offset %2").arg(reason).arg(parseErr.offset));
        emit requestFailed(QStringLiteral("Ошибка разбора ответа API: %1 (HTTP %2, позиция %3)")
                               .arg(reason)
                               .arg(httpStatus)
                               .arg(parseErr.offset));
        return;
    }

    QVariantList posts;
    bool expectedStructure = false;
    if (doc.isArray()) {
        expectedStructure = true;
        const QJsonArray arr = doc.array();
        posts.reserve(arr.size());
        for (const QJsonValue &val : arr) {
            if (val.isObject()) {
                const QVariantMap parsed = parsePostElement(val.toObject().toVariantMap());
                if (!parsed.value(QStringLiteral("id")).toString().isEmpty()) {
                    posts.append(parsed);
                }
            }
        }
    } else if (doc.isObject()) {
        const QJsonObject obj = doc.object();
        const QJsonValue postVal = obj.value(QStringLiteral("post"));
        if (postVal.isArray()) {
            expectedStructure = true;
            const QJsonArray arr = postVal.toArray();
            for (const QJsonValue &val : arr) {
                if (val.isObject()) {
                    const QVariantMap parsed = parsePostElement(val.toObject().toVariantMap());
                    if (!parsed.value(QStringLiteral("id")).toString().isEmpty()) {
                        posts.append(parsed);
                    }
                }
            }
        } else if (postVal.isObject()) {
            expectedStructure = true;
            const QVariantMap parsed = parsePostElement(postVal.toObject().toVariantMap());
            if (!parsed.value(QStringLiteral("id")).toString().isEmpty()) {
                posts.append(parsed);
            }
        }
    }

    if (!expectedStructure) {
        const QString reason = QStringLiteral("неожиданная структура JSON (ожидался массив или объект post)");
        logResponseFailure("posts response schema", responseUrl, httpStatus, payload, reason);
        emit requestFailed(QStringLiteral("Ответ API имеет неожиданную структуру (HTTP %1)").arg(httpStatus));
        return;
    }

    emit postsLoadedModels(posts);
}

void Rule34Client::onMetaReplyFinished(QNetworkReply *reply, const QString &postId)
{
    if (m_activeMetaRequests > 0) {
        --m_activeMetaRequests;
    }

    if (!reply) {
        return;
    }

    const auto err = reply->error();
    const QString errStr = reply->errorString();
    const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    const QUrl responseUrl = reply->url();
    const QByteArray payload = reply->readAll();
    reply->deleteLater();

    if (err != QNetworkReply::NoError || httpStatus < 200 || httpStatus >= 300) {
        const QString reason = err != QNetworkReply::NoError
                                   ? errStr
                                   : QStringLiteral("HTTP %1").arg(httpStatus);
        logResponseFailure("post metadata", responseUrl, httpStatus, payload, reason);
        return;
    }
    if (payload.trimmed().isEmpty()) {
        logResponseFailure("post metadata", responseUrl, httpStatus, payload,
                           QStringLiteral("API вернул пустое тело ответа"));
        return;
    }

    QJsonParseError parseErr;
    QJsonDocument doc;
    if (!parseJsonDocumentRobust(payload, doc, parseErr)) {
        logResponseFailure("post metadata JSON parse", responseUrl, httpStatus, payload,
                           parseErr.errorString());
        return;
    }

    QVariantMap meta;
    bool expectedStructure = false;
    bool containsPost = false;
    if (doc.isArray()) {
        expectedStructure = true;
        if (!doc.array().isEmpty() && doc.array().first().isObject()) {
            containsPost = true;
            meta = parsePostElement(doc.array().first().toObject().toVariantMap());
        }
    } else if (doc.isObject()) {
        const QJsonValue postVal = doc.object().value(QStringLiteral("post"));
        if (postVal.isArray()) {
            expectedStructure = true;
            if (!postVal.toArray().isEmpty() && postVal.toArray().first().isObject()) {
                containsPost = true;
                meta = parsePostElement(postVal.toArray().first().toObject().toVariantMap());
            }
        } else if (postVal.isObject()) {
            expectedStructure = true;
            containsPost = true;
            meta = parsePostElement(postVal.toObject().toVariantMap());
        }
    }

    if (!expectedStructure) {
        logResponseFailure("post metadata response schema", responseUrl, httpStatus, payload,
                           QStringLiteral("неожиданная структура JSON"));
        return;
    }
    if (containsPost && meta.value(QStringLiteral("id")).toString().isEmpty() && !postId.isEmpty()) {
        meta.insert(QStringLiteral("id"), postId);
    }
    if (!meta.value(QStringLiteral("id")).toString().isEmpty()) {
        emit postMetaLoaded(meta);
    }
}

void Rule34Client::onAutocompleteReplyFinished(QNetworkReply *reply)
{
    if (!reply) {
        return;
    }

    const bool isCurrent = (m_activeAutocompleteReply.data() == reply);
    if (isCurrent) {
        m_activeAutocompleteReply.clear();
    }

    const auto err = reply->error();
    const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    const QUrl responseUrl = reply->url();
    const QByteArray payload = reply->readAll();
    const QString errStr = reply->errorString();
    reply->deleteLater();

    if (!isCurrent || err == QNetworkReply::OperationCanceledError) {
        return;
    }
    if (err != QNetworkReply::NoError || httpStatus < 200 || httpStatus >= 300) {
        const QString reason = err != QNetworkReply::NoError
                                   ? errStr
                                   : QStringLiteral("HTTP %1").arg(httpStatus);
        logResponseFailure("autocomplete", responseUrl, httpStatus, payload, reason);
        emit tagSuggestionsLoaded(QVariantList{});
        return;
    }
    if (payload.trimmed().isEmpty()) {
        logResponseFailure("autocomplete", responseUrl, httpStatus, payload,
                           QStringLiteral("API вернул пустое тело ответа"));
        emit tagSuggestionsLoaded(QVariantList{});
        return;
    }

    QJsonParseError parseErr;
    QJsonDocument doc;
    if (!parseJsonDocumentRobust(payload, doc, parseErr)) {
        logResponseFailure("autocomplete JSON parse", responseUrl, httpStatus, payload,
                           parseErr.errorString());
        emit tagSuggestionsLoaded(QVariantList{});
        return;
    }
    if (!doc.isArray()) {
        logResponseFailure("autocomplete response schema", responseUrl, httpStatus, payload,
                           QStringLiteral("ожидался JSON-массив"));
        emit tagSuggestionsLoaded(QVariantList{});
        return;
    }

    QVariantList out;
    for (const QJsonValue &val : doc.array()) {
        if (val.isObject()) {
            const QJsonObject obj = val.toObject();
            QVariantMap item;
            item.insert(QStringLiteral("label"), obj.value(QStringLiteral("label")).toString());
            item.insert(QStringLiteral("value"), obj.value(QStringLiteral("value")).toString());
            out.append(item);
        } else if (val.isString()) {
            const QString s = val.toString();
            QVariantMap item;
            item.insert(QStringLiteral("label"), s);
            item.insert(QStringLiteral("value"), s);
            out.append(item);
        }
    }

    emit tagSuggestionsLoaded(out);
}