#pragma once
#include <QObject>
#include <QByteArray>
#include <QCryptographicHash>
#include <QFile>
#include <QUrl>
#include <QTimer>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <memory>
#include "veyra/ui/PortableUpdate.h"

namespace veyra::ui {
// UI-only, bounded asynchronous metadata request & in-app Setup.exe updater; never touches the engine.
class UpdateChecker final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool checking READ checking NOTIFY checkingChanged)
    Q_PROPERTY(QString latestVersion READ latestVersion NOTIFY releaseChanged)
    Q_PROPERTY(QUrl releaseUrl READ releaseUrl NOTIFY releaseChanged)
    Q_PROPERTY(bool installerAvailable READ installerAvailable NOTIFY releaseChanged)
    Q_PROPERTY(QString installerSizeText READ installerSizeText NOTIFY releaseChanged)
    Q_PROPERTY(bool downloading READ downloading NOTIFY downloadChanged)
    Q_PROPERTY(int downloadPercent READ downloadPercent NOTIFY downloadChanged)
    Q_PROPERTY(QString downloadStatus READ downloadStatus NOTIFY downloadChanged)
    Q_PROPERTY(veyra::ui::PortableUpdate* portable READ portableUpdate CONSTANT)
public:
    explicit UpdateChecker(QString currentVersion, QObject* parent = nullptr,
        QUrl endpoint = veyra::portable::releaseApiUrl(),
        int timeoutMs = 12000);
    ~UpdateChecker() override;
    bool checking() const { return reply_ != nullptr; }
    QString latestVersion() const { return latestVersion_; }
    QUrl releaseUrl() const { return releaseUrl_; }
    bool installerAvailable() const { return installerUrl_.isValid() && !installerName_.isEmpty(); }
    QString installerSizeText() const;
    bool downloading() const { return downloading_; }
    int downloadPercent() const { return downloadPercent_; }
    QString downloadStatus() const { return downloadStatus_; }
    PortableUpdate* portableUpdate() { return &portable_; }
    void setDownloadRoute(veyra::portable::DownloadRoute route);
    Q_INVOKABLE void startAutomaticCheck();
    Q_INVOKABLE void check(bool manual = true);
    Q_INVOKABLE void openRelease();
    Q_INVOKABLE void downloadAndInstall();
    Q_INVOKABLE void cancelDownload();
signals:
    void checkingChanged();
    void releaseChanged();
    void downloadChanged();
    void updateAvailable(const QString& version);
    void notice(const QString& message, bool isError);
    // Terminal diagnostic result (also used by deterministic/real HTTP tests).
    void completed(const QString& result);
private:
    void request(const QUrl& url);
    void finish();
    void fetchChecksums(veyra::portable::DownloadRoute route);
    void startInstallerDownload(veyra::portable::DownloadRoute route);
    void finishInstallerDownload();
    void resetDownloadState(bool removePartFile = true);

    QNetworkAccessManager network_;
    QTimer deadline_;
    QNetworkReply* reply_ = nullptr;
    QString currentVersion_, latestVersion_;
    QUrl endpoint_, releaseUrl_;
    QByteArray body_;
    QString failure_;
    int timeoutMs_;
    bool automaticScheduled_ = false, manual_ = false;
    bool usingMirror_ = false;
    veyra::portable::DownloadRoute route_ = veyra::portable::DownloadRoute::GitHub;

    // In-app Inno Setup installer auto-update state.
    QString installerName_;
    QUrl installerUrl_;
    QUrl checksumsUrl_;
    qint64 installerBytes_ = 0;
    bool downloading_ = false;
    bool downloadCancelled_ = false;
    bool downloadUsingMirror_ = false;
    int downloadPercent_ = 0;
    QString downloadStatus_;
    QString expectedSha256_;
    QString downloadPartPath_;
    QString downloadFinalPath_;
    QNetworkReply* checksumReply_ = nullptr;
    QNetworkReply* downloadReply_ = nullptr;
    QFile downloadFile_;
    std::unique_ptr<QCryptographicHash> downloadHash_;
    qint64 downloadReceived_ = 0;

    PortableUpdate portable_;
};
}
