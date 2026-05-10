#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "MusicLibrary.h"
#include "YouTubeModel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    MusicLibrary musicLibrary;
    YouTubeModel youtubeModel;

    // Connect the youtube model's download completion directly to music library insertion
    QObject::connect(&youtubeModel, &YouTubeModel::downloadCompleted,
                     &musicLibrary, [&musicLibrary](const QString &title, const QString &artist, const QString &album, const QString &filePath) {
        musicLibrary.insertSongAtTop(title, artist, album, filePath);
    });

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("musicLibrary", &musicLibrary);
    engine.rootContext()->setContextProperty("youtubeModel", &youtubeModel);

    const QUrl url(QStringLiteral("qrc:/qt/qml/MusicPlayer/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
        &app, []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
