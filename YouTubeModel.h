#pragma once
#include <QAbstractListModel>
#include <QStringList>
#include <QProcess>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <QDir>

class YouTubeModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        TitleRole = Qt::UserRole + 1,
        UploaderRole,
        VideoIdRole,
        IsDownloadingRole,
        IsDownloadedRole
    };

    explicit YouTubeModel(QObject *parent = nullptr) : QAbstractListModel(parent) {}

    int rowCount(const QModelIndex &parent = QModelIndex()) const override {
        return parent.isValid() ? 0 : m_results.size();
    }

    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override {
        if (!index.isValid() || index.row() >= m_results.size()) return QVariant();
        const auto &res = m_results[index.row()];
        switch (role) {
            case TitleRole: return res.title;
            case UploaderRole: return res.uploader;
            case VideoIdRole: return res.id;
            case IsDownloadingRole: return res.isDownloading;
            case IsDownloadedRole: return res.isDownloaded;
            default: return QVariant();
        }
    }

    QHash<int, QByteArray> roleNames() const override {
        return {
            {TitleRole, "title"},
            {UploaderRole, "uploader"},
            {VideoIdRole, "videoId"},
            {IsDownloadingRole, "isDownloading"},
            {IsDownloadedRole, "isDownloaded"}
        };
    }

signals:
    void downloadCompleted(const QString &title, const QString &artist, const QString &album, const QString &filePath);

public slots:
    void search(const QString &query) {
        beginResetModel();
        m_results.clear();
        endResetModel();

        QProcess *process = new QProcess(this);
        connect(process, &QProcess::readyReadStandardOutput, this, [this, process]() {
            while (process->canReadLine()) {
                QByteArray line = process->readLine();
                QJsonDocument doc = QJsonDocument::fromJson(line);
                if (!doc.isNull() && doc.isObject()) {
                    QJsonObject obj = doc.object();
                    beginInsertRows(QModelIndex(), m_results.size(), m_results.size());
                    m_results.append({
                        obj["title"].toString(),
                        obj["uploader"].toString(),
                        obj["id"].toString(),
                        false,
                        false
                    });
                    endInsertRows();
                }
            }
        });
        connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [process]() {
            process->deleteLater();
        });

        QStringList args;
        args << "ytsearch10:" + query << "--dump-json" << "--no-playlist" << "--no-warnings";
        process->start("yt-dlp", args);
    }

    void download(int index) {
        if (index < 0 || index >= m_results.size()) return;
        if (m_results[index].isDownloading || m_results[index].isDownloaded) return;

        m_results[index].isDownloading = true;
        emit dataChanged(this->index(index, 0), this->index(index, 0), {IsDownloadingRole});

        QString videoId = m_results[index].id;
        QString title = m_results[index].title;
        QString uploader = m_results[index].uploader;
        
        QProcess *process = new QProcess(this);
        connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [this, process, index, title, uploader](int exitCode) {
            if (index < m_results.size()) {
                m_results[index].isDownloading = false;
                if (exitCode == 0) {
                    m_results[index].isDownloaded = true;
                    // Read standard output to get the exact filepath that yt-dlp printed
                    QString finalPath;
                    QString output = QString::fromUtf8(process->readAllStandardOutput());
                    QStringList lines = output.split('\n', Qt::SkipEmptyParts);
                    if (!lines.isEmpty()) {
                        finalPath = lines.last().trimmed();
                    }                    
                    emit downloadCompleted(title, uploader, "YouTube", finalPath);
                }
                emit dataChanged(this->index(index, 0), this->index(index, 0), {IsDownloadingRole, IsDownloadedRole});
            }
            process->deleteLater();
        });

        QString musicPath = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
        QString outputTemplate = musicPath + "/%(uploader)s/YouTube/%(title)s.%(ext)s";
        QStringList args;
        args << "-x" << "--audio-format" << "mp3" << "-o" << outputTemplate << "--print" << "after_move:filepath" << "--no-warnings" << "https://www.youtube.com/watch?v=" + videoId;
        process->start("yt-dlp", args);
    }

private:
    struct Result {
        QString title;
        QString uploader;
        QString id;
        bool isDownloading;
        bool isDownloaded;
    };
    QList<Result> m_results;
};
