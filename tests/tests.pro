QT += testlib quick quickcontrols2 widgets
CONFIG += c++17 testcase
TARGET = vanguard-tests
win32 {
    CONFIG += console
    LIBS += -lbcrypt
}
INCLUDEPATH += ../src
SOURCES += tests.cpp ../src/generator.cpp ../src/desktop.cpp
HEADERS += ../src/generator.h ../src/desktop.h
RESOURCES += ../resources.qrc
