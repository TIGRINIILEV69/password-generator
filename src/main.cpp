#include "desktop.h"

#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QWindow>

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    app.setOrganizationName("Vanguard");
    app.setApplicationName("Vanguard");
    app.setApplicationVersion("1.2.0");
    app.setDesktopFileName(qEnvironmentVariable("FLATPAK_ID", "vanguard"));
    app.setWindowIcon(QIcon(":/assets/icon.svg"));
    QQuickStyle::setStyle("Basic");

    Desktop desktop;
    qmlRegisterSingletonInstance("Vanguard", 1, 0, "Desktop", &desktop);
    QQmlApplicationEngine engine;
    engine.load(QUrl("qrc:/ui/Main.qml"));
    if (engine.rootObjects().isEmpty())
        return 1;
    desktop.attach(qobject_cast<QWindow *>(engine.rootObjects().first()));
    return app.exec();
}
