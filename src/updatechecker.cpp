#include "updatechecker.h"

#include <QCoreApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QVersionNumber>

namespace {
const char ReleasesPage[] = "https://github.com/alessandrobelli/scaletta/releases";
const char LatestRelease[] = "https://api.github.com/repos/alessandrobelli/scaletta/releases/latest";
}

UpdateChecker::UpdateChecker(QObject *parent) : QObject(parent) {}

bool UpdateChecker::offered() const {
#ifdef Q_OS_WIN
    return true;
#else
    return qEnvironmentVariableIsSet("SCALETTA_OFFER_UPDATES");
#endif
}

void UpdateChecker::check() {
    if (m_state == QLatin1String("checking"))
        return;
    if (!m_network)
        m_network = new QNetworkAccessManager(this);
    set(QStringLiteral("checking"));
    QNetworkRequest request{QUrl(QString::fromLatin1(LatestRelease))};
    // GitHub refuses requests without a User-Agent; this one names only the app.
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("Scaletta/%1").arg(QCoreApplication::applicationVersion()));
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setTransferTimeout(15000);
    QNetworkReply *reply = m_network->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply] { finish(reply); });
}

void UpdateChecker::finish(QNetworkReply *reply) {
    reply->deleteLater();
    const int status = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    if (status == 0) {
        set(QStringLiteral("failed"));
        return;
    }
    const QVariantMap result = readRelease(status, reply->readAll(), QCoreApplication::applicationVersion());
    set(result.value("state").toString(), result.value("version").toString(), result.value("url").toUrl());
}

QVariantMap UpdateChecker::readRelease(int httpStatus, const QByteArray &body, const QString &current) {
    if (httpStatus == 404)
        return {{"state", "none"}};
    const QJsonObject release = QJsonDocument::fromJson(body).object();
    QString tag = release.value(QStringLiteral("tag_name")).toString().trimmed();
    if (tag.startsWith(QLatin1Char('v'), Qt::CaseInsensitive))
        tag.remove(0, 1);
    const QVersionNumber latest = QVersionNumber::fromString(tag);
    if (httpStatus != 200 || latest.isNull())
        return {{"state", "failed"}};

    QUrl url(release.value(QStringLiteral("html_url")).toString());
    // Only GitHub's own page is opened, whatever the answer says.
    if (url.scheme() != QLatin1String("https") || url.host() != QLatin1String("github.com"))
        url = QUrl(QString::fromLatin1(ReleasesPage));
    const QString version = latest.toString();
    if (latest > QVersionNumber::fromString(current))
        return {{"state", "newer"}, {"version", version}, {"url", url}};
    return {{"state", "current"}, {"version", version}};
}

void UpdateChecker::set(const QString &state, const QString &version, const QUrl &url) {
    m_state = state;
    m_latestVersion = version;
    m_downloadUrl = url;
    emit changed();
}
