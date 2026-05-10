import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import Qt.labs.platform

ApplicationWindow {
    id: window
    width: 800
    height: 480
    minimumWidth: 800
    maximumWidth: 800
    minimumHeight: 480
    maximumHeight: 480
    visible: true
    title: "GlassPlayer"
    property int currentTab: 0 // 0: Home, 1: Explore, 2: Library

    MediaPlayer {
        id: player
        audioOutput: AudioOutput {}
        source: fileDialog.file
        onPositionChanged: {
            if (!slider.pressed) {
                slider.value = position
            }
        }
        onPlaybackStateChanged: playPauseBtnText.text = playbackState === MediaPlayer.PlayingState ? "⏸" : "▶"
    }

    FileDialog {
        id: fileDialog
        title: "Please choose a music file"
        nameFilters: ["Audio files (*.mp3 *.wav *.ogg *.flac)"]
        onAccepted: {
            player.source = fileDialog.file
            player.play()
        }
    }

    // Background (Optional: Add a dark background to see the glass effect)
    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"
    }

    // Main Glass Container
    Rectangle {
        id: mainContainer
        anchors.fill: parent
        anchors.margins: 10
        radius: 15
        color: Qt.rgba(1, 1, 1, 0.7)
        border.color: Qt.rgba(0, 0, 0, 0.1)
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // --- TOP NAV BAR ---
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 60
                color: "transparent"
                
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 25
                    spacing: 40
                    
                    Text { 
                        text: "Home"
                        color: window.currentTab === 0 ? "black" : "#666"
                        font.pixelSize: 16; font.bold: window.currentTab === 0
                        MouseArea { anchors.fill: parent; onClicked: window.currentTab = 0 }
                    }
                    Text { 
                        text: "Explore"
                        color: window.currentTab === 1 ? "black" : "#666"
                        font.pixelSize: 16; font.bold: window.currentTab === 1
                        MouseArea { anchors.fill: parent; onClicked: window.currentTab = 1 }
                    }
                    Text { 
                        text: "Library"
                        color: window.currentTab === 2 ? "black" : "#666"
                        font.pixelSize: 16; font.bold: window.currentTab === 2
                        MouseArea { anchors.fill: parent; onClicked: window.currentTab = 2 }
                    }
                    
                    Item { Layout.fillWidth: true } // Spacer
                    
                    Text { 
                        text: Qt.formatTime(new Date(), "hh:mm AP")
                        color: "black"
                        font.pixelSize: 14
                        Layout.rightMargin: 25 
                    }
                }
                
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width; height: 1
                    color: Qt.rgba(0, 0, 0, 0.1)
                }
            }

            // --- MAIN CONTENT AREA ---
            StackLayout {
                id: contentStack
                Layout.fillHeight: true
                Layout.fillWidth: true
                currentIndex: window.currentTab

                // TAB 0: HOME
                RowLayout {
                    spacing: 0

                    // LEFT COLUMN: Playback
                    ColumnLayout {
                        Layout.preferredWidth: 280
                        Layout.fillHeight: true
                        spacing: 10

                        Item { Layout.fillHeight: true }

                        Rectangle {
                            id: albumArt
                            color: Qt.rgba(0, 0, 0, 0.05)
                            radius: 12
                            Layout.preferredWidth: 180
                            Layout.preferredHeight: 180
                            Layout.alignment: Qt.AlignCenter
                            border.color: Qt.rgba(0, 0, 0, 0.1)
                            Text {
                                anchors.centerIn: parent
                                text: "🎵"
                                font.pixelSize: 70; opacity: 0.5
                            }
                        }

                        ColumnLayout {
                            Layout.alignment: Qt.AlignCenter
                            Layout.fillWidth: true
                            spacing: 4
                            Text { 
                                text: player.metaData.title ? player.metaData.title : (player.source ? player.source.toString().split('/').pop() : "No Song Selected")
                                color: "black"
                                font.pixelSize: 20; font.bold: true
                                Layout.alignment: Qt.AlignCenter
                                elide: Text.ElideRight
                                Layout.maximumWidth: 260
                            }
                            Text { 
                                text: player.metaData.contributingArtist ? player.metaData.contributingArtist : "Unknown Artist"
                                color: "#555"
                                font.pixelSize: 14
                                Layout.alignment: Qt.AlignCenter
                                elide: Text.ElideRight
                                Layout.maximumWidth: 260
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignCenter
                            Layout.topMargin: 5
                            spacing: 25
                            Text {
                                text: "⏮"
                                color: "black"; font.pixelSize: 24
                                MouseArea { 
                                    anchors.fill: parent
                                    onClicked: {
                                        if (libraryList.currentIndex > 0) {
                                            libraryList.currentIndex--
                                            var path = musicLibrary.getFilePath(libraryList.currentIndex)
                                            if (path.toString() !== "") {
                                                player.source = path
                                                player.play()
                                            }
                                        }
                                    }
                                }
                            }
                            Rectangle {
                                width: 50; height: 50; radius: 25
                                color: "black"
                                Text { 
                                    id: playPauseBtnText
                                    text: "▶"
                                    color: "white"; anchors.centerIn: parent; font.pixelSize: 20 
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (player.playbackState === MediaPlayer.PlayingState)
                                            player.pause()
                                        else if (player.hasAudio || player.source.toString() !== "")
                                            player.play()
                                    }
                                }
                            }
                            Text {
                                text: "⏭"
                                color: "black"; font.pixelSize: 24
                                MouseArea { 
                                    anchors.fill: parent
                                    onClicked: {
                                        if (libraryList.currentIndex >= 0 && libraryList.currentIndex < libraryList.count - 1) {
                                            libraryList.currentIndex++
                                            var path = musicLibrary.getFilePath(libraryList.currentIndex)
                                            if (path.toString() !== "") {
                                                player.source = path
                                                player.play()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        Slider {
                            id: slider
                            Layout.fillWidth: true
                            Layout.leftMargin: 20
                            Layout.rightMargin: 20
                            Layout.bottomMargin: 10
                            from: 0
                            to: player.duration > 0 ? player.duration : 1
                            onMoved: player.position = value
                        }
                        
                        Item { Layout.fillHeight: true }
                    } // End Left Column

                    // VERTICAL DIVIDER
                    Rectangle {
                        Layout.fillHeight: true
                        width: 1
                        color: Qt.rgba(0, 0, 0, 0.1)
                    }

                    // RIGHT COLUMN: Queue
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0
                        
                        Text {
                            text: "Up Next"
                            color: "black"
                            font.pixelSize: 18; font.bold: true
                            Layout.margins: 20
                        }

                        ListView {
                            id: libraryList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            model: musicLibrary
                            delegate: ItemDelegate {
                                width: libraryList.width
                                height: 70
                                onClicked: {
                                    libraryList.currentIndex = index
                                    if (model.filePath !== "") {
                                        player.source = model.filePath
                                        player.play()
                                    }
                                }
                                contentItem: RowLayout {
                                    spacing: 15
                                    Rectangle {
                                        color: Qt.rgba(0, 0, 0, 0.05)
                                        radius: 6
                                        Layout.preferredWidth: 45; Layout.preferredHeight: 45
                                        Text { text: "🎵"; anchors.centerIn: parent; opacity: 0.7 }
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text { 
                                            text: model.title; color: "black"; font.pixelSize: 15
                                            Layout.fillWidth: true; elide: Text.ElideRight 
                                        }
                                        Text { 
                                            text: model.artist + " • " + model.album; color: "#555"; font.pixelSize: 13
                                            Layout.fillWidth: true; elide: Text.ElideRight 
                                        }
                                    }
                                }
                                background: Rectangle {
                                    color: highlighted ? Qt.rgba(0, 0, 0, 0.08) : "transparent"
                                }
                            }
                        }
                    } 
                } // End Home Tab

                // TAB 1: EXPLORE
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 15

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.margins: 20
                        spacing: 10

                        TextField {
                            id: searchInput
                            Layout.fillWidth: true
                            placeholderText: "Search YouTube..."
                            font.pixelSize: 16
                            // A simple visually appealing background for TextField
                            background: Rectangle {
                                color: Qt.rgba(0,0,0,0.05)
                                radius: 8
                                border.color: Qt.rgba(0,0,0,0.1)
                                implicitHeight: 40
                            }
                            onAccepted: youtubeModel.search(text)
                        }

                        Button {
                            text: "Search"
                            font.pixelSize: 16
                            onClicked: youtubeModel.search(searchInput.text)
                        }
                    }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: youtubeModel
                        spacing: 5
                        delegate: ItemDelegate {
                            width: ListView.view.width
                            height: 70
                            padding: 10

                            contentItem: RowLayout {
                                spacing: 15
                                
                                Rectangle {
                                    color: Qt.rgba(0, 0, 0, 0.05)
                                    radius: 6
                                    Layout.preferredWidth: 45; Layout.preferredHeight: 45
                                    Text { text: "▶"; anchors.centerIn: parent; opacity: 0.7; font.pixelSize: 18 }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text { 
                                        text: model.title; color: "black"; font.pixelSize: 15
                                        Layout.fillWidth: true; elide: Text.ElideRight 
                                    }
                                    Text { 
                                        text: model.uploader; color: "#555"; font.pixelSize: 13
                                        Layout.fillWidth: true; elide: Text.ElideRight 
                                    }
                                }

                                Button {
                                    text: model.isDownloaded ? "Downloaded" : (model.isDownloading ? "Downloading..." : "Add to Library")
                                    enabled: !model.isDownloading && !model.isDownloaded
                                    onClicked: youtubeModel.download(index)
                                }
                            }
                            background: Rectangle {
                                color: "transparent"
                                border.color: Qt.rgba(0,0,0,0.05)
                                border.width: 1
                                radius: 5
                            }
                        }
                    }
                }

                // TAB 2: LIBRARY
                Item {
                    Text {
                        anchors.centerIn: parent
                        text: "Your fully synced library"
                        color: "black"
                        font.pixelSize: 24
                    }
                }
            } // End StackLayout
        } // End Main ColumnLayout
    } // End mainContainer
}