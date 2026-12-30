#include "desktop.h"
#include "generator.h"

#include <QApplication>
#include <QClipboard>
#include <QMenu>
#include <QMimeData>
#include <QSystemTrayIcon>
#include <QWindow>

Desktop::Desktop() : tray(new QSystemTrayIcon(qApp->windowIcon(), this)) {
    timeout.setSingleShot(true);
    connect(&timeout, &QTimer::timeout, this, &Desktop::clearCopy);
    connect(qApp, &QCoreApplication::aboutToQuit, this, [this] {
        if (timeout.isActive())
            clearCopy();
    });
}

bool Desktop::trayAvailable() const {
    return QSystemTrayIcon::isSystemTrayAvailable();
}

bool Desktop::canPin() const {
    return !QGuiApplication::platformName().startsWith("wayland");
}

void Desktop::attach(QWindow *mainWindow) {
    window = mainWindow;
    auto restore = [this] {
        window->showNormal();
        window->raise();
        window->requestActivate();
    };
    auto *menu = new QMenu;
    connect(this, &QObject::destroyed, menu, &QObject::deleteLater);
    menu->addAction("Open Vanguard", this, restore);
    menu->addSeparator();
    menu->addAction("Quit", qApp, &QCoreApplication::quit);
    tray->setContextMenu(menu);
    tray->setToolTip("Vanguard");
    connect(tray, &QSystemTrayIcon::activated, this, [restore](auto reason) {
        if (reason == QSystemTrayIcon::Trigger || reason == QSystemTrayIcon::DoubleClick)
            restore();
    });
}

void Desktop::enableTray(bool enabled) {
    tray->setVisible(enabled && trayAvailable());
}

QVariantMap Desktop::create(int length, int groups, int count) {
    const auto result = generate(length, groups, count);
    return {{"values", result.values}, {"bits", int(result.bits)},
            {"combinations", result.combinations}, {"error", result.error}};
}

bool Desktop::copy(const QString &value, int seconds) {
    if (value.isEmpty())
        return false;
    auto *mime = new QMimeData;
    mime->setText(value);
#ifdef Q_OS_WIN
    mime->setData("application/x-qt-windows-mime;value=\"ExcludeClipboardContentFromMonitorProcessing\"", "1");
#else
    mime->setData("application/x-kde-passwordManagerHint", "secret");
#endif
    auto *clipboard = QApplication::clipboard();
    timeout.stop();
    owned = mime;
    clipboard->setMimeData(mime);
    if (!owned || clipboard->mimeData() != owned)
        return false;
    if (seconds > 0)
        timeout.start(seconds * 1000);
    return true;
}

void Desktop::clearCopy() {
    // Match the exact clipboard object, even if another app copied identical text.
    auto *clipboard = QApplication::clipboard();
    if (owned && clipboard->mimeData() == owned)
        clipboard->clear();
    owned.clear();
    timeout.stop();
}
