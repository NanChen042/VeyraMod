#include "veyra/ui/UpdateChecker.h"
#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkRequest>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QVersionNumber>
#include <QDebug>
#include <algorithm>

namespace veyra::ui {
namespace {
constexpr qsizetype maxBody = 128 * 1024;
constexpr qsizetype maxChecksumsBody = 64 * 1024;

QVersionNumber versionNumber(const QString& text, bool local) {
    static const QRegularExpression stable(QStringLiteral("^v?([0-9]+\\.[0-9]+\\.[0-9]+(?:\\.[0-9]+)?)(?:-mod)?$"));
    static const QRegularExpression installed(QStringLiteral("^v?([0-9]+\\.[0-9]+\\.[0-9]+(?:\\.[0-9]+)?)(?:-[A-Za-z0-9.-]+)?$"));
    const auto match = (local ? installed : stable).match(text);
    return match.hasMatch() ? QVersionNumber::fromString(match.captured(1)) : QVersionNumber{};
}

QUrl applyDownloadRoute(const QUrl& githubUrl, veyra::portable::DownloadRoute route) {
    if (route == veyra::portable::DownloadRoute::GitHub) return githubUrl;
    const QString raw = githubUrl.toString(QUrl::FullyEncoded);
    if (route == veyra::portable::DownloadRoute::GhProxy)
        return QUrl(QStringLiteral("https://gh-proxy.com/") + raw);
    if (route == veyra::portable::DownloadRoute::GhFast)
        return QUrl(QStringLiteral("https://ghfast.top/") + raw);
    return githubUrl;
}

QString formatMegabytes(qint64 bytes) {
    if (bytes <= 0) return {};
    return QString::number(double(bytes) / (1024.0 * 1024.0), 'f', 1) + QStringLiteral(" MB");
}

QString parseExpectedSha256(const QByteArray& body, const QString& fileName) {
    const QString text = QString::fromUtf8(body);
    const QStringList lines = text.split(QLatin1Char('\n'), Qt::SkipEmptyParts);
    static const QRegularExpression rx(QStringLiteral("^([0-9a-fA-F]{64})\\s+\\*?(.+)$"));
    for (const QString& raw : lines) {
        const auto m = rx.match(raw.trimmed());
        if (!m.hasMatch()) continue;
        const QString candidate = QFileInfo(m.captured(2).trimmed()).fileName();
        if (candidate.compare(fileName, Qt::CaseInsensitive) == 0)
            return m.captured(1).toLower();
    }
    return {};
}
}

UpdateChecker::UpdateChecker(QString currentVersion, QObject* parent, QUrl endpoint, int timeoutMs)
    : QObject(parent), currentVersion_(std::move(currentVersion)), endpoint_(std::move(endpoint)), timeoutMs_(timeoutMs),
      portable_(currentVersion_) {
    connect(this, &UpdateChecker::releaseChanged, &portable_, [this] { portable_.selectRelease(latestVersion_); });
    connect(&portable_, &PortableUpdate::notice, this, &UpdateChecker::notice);
    deadline_.setSingleShot(true);
    connect(&deadline_, &QTimer::timeout, this, [this] {
        if (reply_) { failure_ = QStringLiteral("timeout"); reply_->abort(); }
    });
}

UpdateChecker::~UpdateChecker() {
    deadline_.stop();
    if (reply_) {
        reply_->disconnect(this);
        reply_->abort();
    }
    resetDownloadState(true);
}

QString UpdateChecker::installerSizeText() const {
    return formatMegabytes(installerBytes_);
}

void UpdateChecker::startAutomaticCheck() {
    if (currentVersion_.endsWith(QLatin1String("-RadioSub")) || currentVersion_.contains(QLatin1String("-GameSub-"))) return;
    if (automaticScheduled_ || QCoreApplication::arguments().contains(QStringLiteral("--portable-update-probe"))) return;
    if (!endpoint_.isValid() || endpoint_.isEmpty()) return;
    automaticScheduled_ = true;
    QTimer::singleShot(2500, this, [this] {
        // A manual check made during startup already fulfils this run's check.
        if (!checking() && !manual_) check(false);
    });
}

void UpdateChecker::setDownloadRoute(veyra::portable::DownloadRoute route) {
    route_ = route;
    portable_.setDownloadRoute(route);
}

void UpdateChecker::check(bool manual) {
    // A private player must not be replaced by an official update without GameSub.
    if (currentVersion_.endsWith(QLatin1String("-RadioSub")) || currentVersion_.contains(QLatin1String("-GameSub-"))) return;
    if (checking()) { manual_ = manual_ || manual; return; }
    manual_ = manual;
    const QUrl target = endpoint_ == veyra::portable::releaseApiUrl() ? veyra::portable::releaseApiUrl(route_) : endpoint_;
    if (!target.isValid() || target.isEmpty()) {
        if (manual_) emit notice(tr("当前 VeyraMod 定制版未配置更新仓库，已禁用在线更新"), false);
        emit completed(QStringLiteral("disabled"));
        return;
    }
    request(target);
    emit checkingChanged();
}

void UpdateChecker::request(const QUrl& url) {
    usingMirror_ = url != endpoint_;
    body_.clear(); failure_.clear();
    QNetworkRequest request(url);
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setRawHeader("User-Agent", "VeyraMod-Update-Check");
    request.setRawHeader("X-GitHub-Api-Version", "2022-11-28");
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, usingMirror_
        ? QNetworkRequest::ManualRedirectPolicy : QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setMaximumRedirectsAllowed(3);
    request.setTransferTimeout(timeoutMs_);
    reply_ = network_.get(request);
    qInfo().noquote() << "[update-check-start]" << (manual_ ? "manual" : "automatic") << url.host();
    reply_->setReadBufferSize(maxBody + 1);
    connect(reply_, &QIODevice::readyRead, this, [this] {
        body_ += reply_->read(maxBody + 1 - body_.size());
        if (body_.size() > maxBody) { failure_ = QStringLiteral("response-too-large"); reply_->abort(); }
    });
    connect(reply_, &QNetworkReply::finished, this, &UpdateChecker::finish);
    deadline_.start(timeoutMs_);
}

void UpdateChecker::finish() {
    deadline_.stop();
    auto* reply = reply_;
    if (reply->isOpen()) body_ += reply->read(maxBody + 1 - body_.size());
    if (body_.size() > maxBody) failure_ = QStringLiteral("response-too-large");
    const int status = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    if (failure_.isEmpty() && (reply->error() != QNetworkReply::NoError || status != 200))
        failure_ = QStringLiteral("http-%1-network-%2").arg(status).arg(int(reply->error()));
    reply_ = nullptr;
    reply->deleteLater();
    QString result;
    if (failure_.isEmpty()) {
        QJsonParseError error;
        const auto document = QJsonDocument::fromJson(body_, &error);
        const auto obj = document.object();
        const auto tag = obj.value(QStringLiteral("tag_name")).toString();
        const auto remote = versionNumber(tag, false), local = versionNumber(currentVersion_, true);
        const QUrl url(obj.value(QStringLiteral("html_url")).toString());
        const auto slug = veyra::portable::updateRepoSlug();
        const bool validUrl = !slug.isEmpty()
            && url.scheme() == QStringLiteral("https") && url.host() == QStringLiteral("github.com")
            && url.userInfo().isEmpty() && url.port(-1) == -1 && !url.hasQuery() && !url.hasFragment()
            && url.path() == u'/' + slug + QStringLiteral("/releases/tag/") + tag;
        if (error.error != QJsonParseError::NoError || !document.isObject()
            || !obj.value(QStringLiteral("draft")).isBool() || obj.value(QStringLiteral("draft")).toBool()
            || !obj.value(QStringLiteral("prerelease")).isBool() || obj.value(QStringLiteral("prerelease")).toBool()
            || local.segmentCount() < 3 || local.segmentCount() > 4
            || remote.segmentCount() < 3 || remote.segmentCount() > 4 || !validUrl) {
            failure_ = QStringLiteral("invalid-release");
        } else if (QVersionNumber::compare(remote, local) > 0) {
            latestVersion_ = remote.toString();
            releaseUrl_ = url;
            installerName_.clear();
            installerUrl_ = QUrl{};
            checksumsUrl_ = QUrl{};
            installerBytes_ = 0;

            const QString expectedPrefix = u'/' + slug + QStringLiteral("/releases/download/");
            const auto assets = obj.value(QStringLiteral("assets")).toArray();
            for (const auto& entry : assets) {
                const auto a = entry.toObject();
                const QString name = a.value(QStringLiteral("name")).toString();
                const QUrl dlUrl(a.value(QStringLiteral("browser_download_url")).toString());
                const bool trustedAsset = dlUrl.scheme() == QStringLiteral("https")
                    && dlUrl.host() == QStringLiteral("github.com")
                    && dlUrl.path().startsWith(expectedPrefix);
                if (!trustedAsset) continue;
                if (name.startsWith(QStringLiteral("VeyraMod-"), Qt::CaseInsensitive)
                    && name.endsWith(QStringLiteral("-win64-Setup.exe"), Qt::CaseInsensitive)) {
                    installerName_ = name;
                    installerUrl_ = dlUrl;
                    installerBytes_ = qint64(a.value(QStringLiteral("size")).toDouble(0));
                } else if (name.compare(QStringLiteral("SHA256SUMS.txt"), Qt::CaseInsensitive) == 0) {
                    checksumsUrl_ = dlUrl;
                }
            }

            emit releaseChanged();
            emit updateAvailable(latestVersion_);
            result = QStringLiteral("available");
        } else {
            latestVersion_.clear();
            releaseUrl_ = QUrl{};
            installerName_.clear();
            installerUrl_ = QUrl{};
            checksumsUrl_ = QUrl{};
            installerBytes_ = 0;
            emit releaseChanged();
            if (manual_) emit notice(tr("当前已是最新版本"), false);
            result = QStringLiteral("current");
        }
    }
    if (!failure_.isEmpty() && usingMirror_) {
        qInfo().noquote() << "[update-check] mirror fallback" << failure_;
        request(endpoint_);
        return;
    }
    if (!failure_.isEmpty()) {
        if (manual_) emit notice(tr("检查更新失败，请检查网络后重试"), true);
        result = failure_;
    }
    body_.clear();
    qInfo().noquote() << "[update-check]" << result;
    emit checkingChanged();
    emit completed(result);
}

void UpdateChecker::openRelease() {
    if (!releaseUrl_.isEmpty()) QDesktopServices::openUrl(releaseUrl_);
}

void UpdateChecker::resetDownloadState(bool removePartFile) {
    if (checksumReply_) {
        checksumReply_->disconnect(this);
        checksumReply_->abort();
        checksumReply_->deleteLater();
        checksumReply_ = nullptr;
    }
    if (downloadReply_) {
        downloadReply_->disconnect(this);
        downloadReply_->abort();
        downloadReply_->deleteLater();
        downloadReply_ = nullptr;
    }
    if (downloadFile_.isOpen()) downloadFile_.close();
    if (removePartFile && !downloadPartPath_.isEmpty()) QFile::remove(downloadPartPath_);
    downloadHash_.reset();
    downloadReceived_ = 0;
    downloading_ = false;
    downloadPercent_ = 0;
    downloadStatus_.clear();
}

void UpdateChecker::downloadAndInstall() {
    if (downloading_) return;
    if (!installerAvailable()) {
        openRelease();
        return;
    }
    const QString tempBase = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    const QString updateDir = QDir(tempBase).filePath(QStringLiteral("VeyraMod-Updates"));
    if (!QDir().mkpath(updateDir)) {
        emit notice(tr("无法创建临时更新目录，请检查磁盘权限"), true);
        return;
    }
    downloadFinalPath_ = QDir(updateDir).filePath(installerName_);
    downloadPartPath_ = downloadFinalPath_ + QStringLiteral(".part");
    downloadCancelled_ = false;
    expectedSha256_.clear();
    downloading_ = true;
    downloadPercent_ = 0;
    downloadStatus_ = tr("正在准备下载更新包…");
    emit downloadChanged();

    if (checksumsUrl_.isValid()) {
        fetchChecksums(route_);
    } else {
        startInstallerDownload(route_);
    }
}

void UpdateChecker::cancelDownload() {
    if (!downloading_) return;
    downloadCancelled_ = true;
    resetDownloadState(true);
    emit downloadChanged();
    emit notice(tr("已取消下载更新"), false);
}

void UpdateChecker::fetchChecksums(veyra::portable::DownloadRoute route) {
    downloadStatus_ = tr("正在获取校验清单…");
    emit downloadChanged();
    const QUrl target = applyDownloadRoute(checksumsUrl_, route);
    QNetworkRequest req(target);
    req.setRawHeader("User-Agent", "VeyraMod-Auto-Updater");
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    req.setMaximumRedirectsAllowed(5);
    req.setTransferTimeout(10000);
    checksumReply_ = network_.get(req);
    connect(checksumReply_, &QNetworkReply::finished, this, [this, route] {
        auto* reply = checksumReply_;
        checksumReply_ = nullptr;
        if (!reply) return;
        const int status = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const QByteArray data = (reply->error() == QNetworkReply::NoError && status == 200)
            ? reply->read(maxChecksumsBody) : QByteArray{};
        reply->deleteLater();
        if (downloadCancelled_) return;
        if (!data.isEmpty()) {
            expectedSha256_ = parseExpectedSha256(data, installerName_);
            startInstallerDownload(route);
            return;
        }
        if (route != veyra::portable::DownloadRoute::GitHub) {
            fetchChecksums(veyra::portable::DownloadRoute::GitHub);
            return;
        }
        // Checksums unavailable; still proceed with installer download + PE header verification.
        startInstallerDownload(route_);
    });
}

void UpdateChecker::startInstallerDownload(veyra::portable::DownloadRoute route) {
    if (downloadFile_.isOpen()) downloadFile_.close();
    QFile::remove(downloadPartPath_);
    downloadFile_.setFileName(downloadPartPath_);
    if (!downloadFile_.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        resetDownloadState(true);
        emit downloadChanged();
        emit notice(tr("无法写入更新临时文件，请检查磁盘空间"), true);
        return;
    }
    downloadHash_ = std::make_unique<QCryptographicHash>(QCryptographicHash::Sha256);
    downloadReceived_ = 0;
    downloadUsingMirror_ = (route != veyra::portable::DownloadRoute::GitHub);
    downloadPercent_ = 0;
    downloadStatus_ = downloadUsingMirror_ ? tr("正在通过镜像线路下载更新包…") : tr("正在下载更新包…");
    emit downloadChanged();

    const QUrl target = applyDownloadRoute(installerUrl_, route);
    QNetworkRequest req(target);
    req.setRawHeader("User-Agent", "VeyraMod-Auto-Updater");
    req.setRawHeader("Accept-Encoding", "identity");
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    req.setMaximumRedirectsAllowed(6);
    req.setTransferTimeout(60000);
    downloadReply_ = network_.get(req);
    downloadReply_->setReadBufferSize(512 * 1024);

    connect(downloadReply_, &QIODevice::readyRead, this, [this] {
        if (!downloadReply_ || !downloadFile_.isOpen()) return;
        const int status = downloadReply_->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (status >= 300 && status < 400) return;
        const QByteArray chunk = downloadReply_->readAll();
        if (chunk.isEmpty()) return;
        if (downloadFile_.write(chunk) != chunk.size()) {
            downloadReply_->abort();
            return;
        }
        if (downloadHash_) downloadHash_->addData(chunk);
        downloadReceived_ += chunk.size();
        const qint64 headerTotal = downloadReply_->header(QNetworkRequest::ContentLengthHeader).toLongLong();
        const qint64 total = headerTotal > 0 ? headerTotal : installerBytes_;
        if (total > 0) {
            const int pct = int((std::min)(qint64(99), downloadReceived_ * 100 / total));
            downloadPercent_ = pct;
            downloadStatus_ = tr("正在下载更新包 %1 / %2 (%3%)")
                .arg(formatMegabytes(downloadReceived_), formatMegabytes(total))
                .arg(pct);
        } else {
            downloadStatus_ = tr("正在下载更新包 %1…").arg(formatMegabytes(downloadReceived_));
        }
        emit downloadChanged();
    });

    connect(downloadReply_, &QNetworkReply::finished, this, &UpdateChecker::finishInstallerDownload);
}

void UpdateChecker::finishInstallerDownload() {
    auto* reply = downloadReply_;
    downloadReply_ = nullptr;
    if (!reply) return;

    if (downloadCancelled_) {
        reply->deleteLater();
        return;
    }

    const int status = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
    const bool ok = (reply->error() == QNetworkReply::NoError) && (status == 200);
    if (ok && downloadFile_.isOpen()) {
        const QByteArray tail = reply->readAll();
        if (!tail.isEmpty()) {
            downloadFile_.write(tail);
            if (downloadHash_) downloadHash_->addData(tail);
            downloadReceived_ += tail.size();
        }
    }
    reply->deleteLater();

    if (!ok || downloadReceived_ < 1024 * 1024) {
        if (downloadUsingMirror_) {
            qInfo().noquote() << "[auto-update] mirror download failed, falling back to GitHub direct";
            startInstallerDownload(veyra::portable::DownloadRoute::GitHub);
            return;
        }
        resetDownloadState(true);
        emit downloadChanged();
        emit notice(tr("更新包下载失败，可尝试在设置中切换下载线路或手动前往发布页下载"), true);
        return;
    }

    downloadFile_.flush();
    downloadFile_.close();

    // Verify PE executable header ("MZ") and optional SHA-256 digest.
    QFile checkFile(downloadPartPath_);
    const bool validPe = checkFile.open(QIODevice::ReadOnly) && checkFile.read(2) == QByteArray("MZ", 2);
    checkFile.close();
    if (!validPe) {
        if (downloadUsingMirror_) {
            startInstallerDownload(veyra::portable::DownloadRoute::GitHub);
            return;
        }
        resetDownloadState(true);
        emit downloadChanged();
        emit notice(tr("下载的安装包格式异常，请稍后重试或前往发布页下载"), true);
        return;
    }

    if (!expectedSha256_.isEmpty() && downloadHash_) {
        const QString actual = QString::fromLatin1(downloadHash_->result().toHex()).toLower();
        if (actual != expectedSha256_) {
            resetDownloadState(true);
            emit downloadChanged();
            emit notice(tr("更新包 SHA-256 校验失败，已自动丢弃，请重试"), true);
            return;
        }
    }

    QFile::remove(downloadFinalPath_);
    if (!QFile::rename(downloadPartPath_, downloadFinalPath_)) {
        resetDownloadState(true);
        emit downloadChanged();
        emit notice(tr("准备安装文件失败，请检查临时目录权限"), true);
        return;
    }

    downloadPercent_ = 100;
    downloadStatus_ = tr("正在启动安装程序并重启…");
    emit downloadChanged();

    const QString installDir = QDir::toNativeSeparators(QCoreApplication::applicationDirPath());
    const QStringList args{
        QStringLiteral("/SILENT"),
        QStringLiteral("/CLOSEAPPLICATIONS"),
        QStringLiteral("/DIR=%1").arg(installDir),
        QStringLiteral("/AUTOSTART=1")
    };
    if (!QProcess::startDetached(downloadFinalPath_, args)) {
        resetDownloadState(false);
        emit downloadChanged();
        emit notice(tr("无法启动安装程序，请手动前往发布页下载更新"), true);
        return;
    }

    emit notice(tr("已启动自动更新，VeyraMod 将自动关闭并在升级完成后重新启动"), false);
    QTimer::singleShot(400, this, [] { QCoreApplication::quit(); });
}
}
