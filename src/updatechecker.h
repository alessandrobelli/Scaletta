#pragma once

#include <QByteArray>
#include <QObject>
#include <QString>
#include <QUrl>
#include <QVariantMap>

class QNetworkAccessManager;
class QNetworkReply;

// Asks GitHub, only when pressed, whether a newer release of Scaletta is out,
// and gives the page to download it from. Nothing is sent but the request;
// nothing is checked in the background.
class UpdateChecker : public QObject {
    Q_OBJECT
    // idle, checking, current, newer, none (no release yet) or failed.
    Q_PROPERTY(QString state READ state NOTIFY changed)
    Q_PROPERTY(QString latestVersion READ latestVersion NOTIFY changed)
    Q_PROPERTY(QUrl downloadUrl READ downloadUrl NOTIFY changed)
    // Where the button is offered: where Scaletta updates itself, not
    // through a package.
    Q_PROPERTY(bool offered READ offered CONSTANT)

public:
    explicit UpdateChecker(QObject *parent = nullptr);

    QString state() const { return m_state; }
    QString latestVersion() const { return m_latestVersion; }
    QUrl downloadUrl() const { return m_downloadUrl; }
    bool offered() const;

    Q_INVOKABLE void check();

    // What GitHub's answer for the latest release says, beside the running
    // version: {state, version, url}. Status 404 is a repository with no
    // release yet.
    static QVariantMap readRelease(int httpStatus, const QByteArray &body, const QString &current);

signals:
    void changed();

private:
    void finish(QNetworkReply *reply);
    void set(const QString &state, const QString &version = {}, const QUrl &url = {});

    QNetworkAccessManager *m_network = nullptr;
    QString m_state = QStringLiteral("idle");
    QString m_latestVersion;
    QUrl m_downloadUrl;
};
