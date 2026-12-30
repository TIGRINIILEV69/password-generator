QT += quick quickcontrols2 widgets
CONFIG += c++17
TARGET = vanguard
win32 {
    LIBS += -lbcrypt
    RC_ICONS = assets/vanguard.ico
    VERSION = 1.3.0
    QMAKE_TARGET_PRODUCT = Vanguard
    QMAKE_TARGET_DESCRIPTION = Vanguard Password Generator
}
SOURCES += src/main.cpp src/desktop.cpp src/generator.cpp
HEADERS += src/desktop.h src/generator.h
RESOURCES += resources.qrc
