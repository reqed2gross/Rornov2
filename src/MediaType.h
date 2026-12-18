#pragma once

#include <QUrl>
#include <QVariantMap>

namespace MediaType {
enum class Kind {
	Image,
	Video,
	Gif,
	Audio,
	Unknown
};

inline Kind fromUrl(const QString &url)
{
	const QString path = QUrl(url).path().toLower();
	const int slash = path.lastIndexOf(QLatin1Char('/'));
	const int dot = path.lastIndexOf(QLatin1Char('.'));
	if (dot <= slash || dot + 1 >= path.size()) {
		return Kind::Unknown;
	}

	const QString suffix = path.mid(dot + 1);
	if (suffix == QStringLiteral("mp4") || suffix == QStringLiteral("webm")
		|| suffix == QStringLiteral("mov")) {
		return Kind::Video;
	}
	if (suffix == QStringLiteral("gif")) {
		return Kind::Gif;
	}
	if (suffix == QStringLiteral("mp3") || suffix == QStringLiteral("m4a")
		|| suffix == QStringLiteral("aac") || suffix == QStringLiteral("ogg")
		|| suffix == QStringLiteral("oga") || suffix == QStringLiteral("opus")
		|| suffix == QStringLiteral("wav") || suffix == QStringLiteral("flac")) {
		return Kind::Audio;
	}
	if (suffix == QStringLiteral("jpg") || suffix == QStringLiteral("jpeg")
		|| suffix == QStringLiteral("png") || suffix == QStringLiteral("webp")
		|| suffix == QStringLiteral("bmp") || suffix == QStringLiteral("avif")) {
		return Kind::Image;
	}
	return Kind::Unknown;
}

inline Kind fromPost(const QVariantMap &post)
{
	if (post.value(QStringLiteral("isAudio")).toBool()) {
		return Kind::Audio;
	}
	if (post.value(QStringLiteral("isVideo")).toBool()) {
		return Kind::Video;
	}
	if (post.value(QStringLiteral("isGif")).toBool()) {
		return Kind::Gif;
	}
	return fromUrl(post.value(QStringLiteral("fileUrl")).toString());
}

inline QString searchType(Kind kind)
{
	switch (kind) {
	case Kind::Image: return QStringLiteral("photo");
	case Kind::Video: return QStringLiteral("video");
	case Kind::Gif: return QStringLiteral("gif");
	case Kind::Audio:
	case Kind::Unknown: return {};
	}
	return {};
}
} // namespace MediaType
