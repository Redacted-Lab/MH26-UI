#pragma once
#include <QAbstractListModel>
#include <QDirIterator>
#include <QStandardPaths>
#include <QUrl>

class MusicLibrary : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        TitleRole = Qt::UserRole + 1,
        ArtistRole,
        AlbumRole,
        FilePathRole
    };

    explicit MusicLibrary(QObject *parent = nullptr) : QAbstractListModel(parent) {
        QString musicPath = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
        QDirIterator it(musicPath, QStringList() << "*.flac" << "*.mp3", QDir::Files, QDirIterator::Subdirectories);
        while (it.hasNext()) {
            QString path = it.next();
            QStringList parts = path.split('/');
            QString title = parts.last();
            QString album = parts.size() > 2 ? parts[parts.size() - 2] : "Unknown Album";
            QString artist = parts.size() > 3 ? parts[parts.size() - 3] : "Unknown Artist";
            m_songs.append({title, artist, album, QUrl::fromLocalFile(path)});
        }
    }

    int rowCount(const QModelIndex &parent = QModelIndex()) const override {
        return parent.isValid() ? 0 : m_songs.size();
    }

    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override {
        if (!index.isValid() || index.row() >= m_songs.size()) return QVariant();
        const auto &song = m_songs[index.row()];
        switch (role) {
            case TitleRole: return song.title;
            case ArtistRole: return song.artist;
            case AlbumRole: return song.album;
            case FilePathRole: return song.filePath;
            default: return QVariant();
        }
    }

    QHash<int, QByteArray> roleNames() const override {
        return {
            {TitleRole, "title"},
            {ArtistRole, "artist"},
            {AlbumRole, "album"},
            {FilePathRole, "filePath"}
        };
    }

    Q_INVOKABLE QUrl getFilePath(int row) const {
        if (row >= 0 && row < m_songs.size()) return m_songs[row].filePath;
        return QUrl();
    }

    Q_INVOKABLE void insertSongAtTop(const QString &title, const QString &artist, const QString &album, const QString &filePath) {
        beginInsertRows(QModelIndex(), 0, 0);
        m_songs.prepend({title, artist, album, QUrl::fromLocalFile(filePath)});
        endInsertRows();
    }

private:
    struct Song {
        QString title;
        QString artist;
        QString album;
        QUrl filePath;
    };
    QList<Song> m_songs;
};
