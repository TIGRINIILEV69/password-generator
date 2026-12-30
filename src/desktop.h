#pragma once

#include <QPointer>
#include <QTimer>
#include <QVariantMap>

class QWindow;
class QSystemTrayIcon;

class Desktop : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool trayAvailable READ trayAvailable CONSTANT)
    Q_PROPERTY(bool canPin READ canPin CONSTANT)
public:
    bool trayAvailable() const;
    bool canPin() const;
    Q_INVOKABLE QVariantMap create(int length, int groups, int count = 1);
    Q_INVOKABLE bool copy(const QString &value, int seconds);
    Q_INVOKABLE void clearCopy();
    Q_INVOKABLE void enableTray(bool enabled);
    void attach(QWindow *window);
    Desktop();

private:
    QTimer timeout;
    QPointer<QObject> owned;
    QSystemTrayIcon *tray;
    QWindow *window = nullptr;
};
