cmake_minimum_required(VERSION 3.16)

project(GlassPlayer VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# FIX: Enable AUTOMOC for metatype generation
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Gui Qml Quick Multimedia)

# FIX: Suppress the QTP0001 policy warning
qt_policy(SET QTP0001 NEW)

qt_add_executable(GlassPlayer
    main.cpp
    MusicLibrary.h
    YouTubeModel.h
)

qt_add_qml_module(GlassPlayer
    URI MusicPlayer
    VERSION 1.0
    QML_FILES Main.qml
)

target_link_libraries(GlassPlayer PRIVATE 
    Qt6::Gui 
    Qt6::Quick 
    Qt6::Multimedia
)