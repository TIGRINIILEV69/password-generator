#include "desktop.h"
#include "generator.h"

#include <QClipboard>
#include <QMimeData>
#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QSettings>
#include <QTemporaryDir>
#include <QtTest>
#include <cmath>

class Tests : public QObject {
    Q_OBJECT
    QTemporaryDir config;
    Desktop desktop;

private slots:
    void initTestCase() {
        QVERIFY2(QGuiApplication::platformName() == "offscreen", "Run tests with QT_QPA_PLATFORM=offscreen");
        QVERIFY(config.isValid());
        QCoreApplication::setOrganizationName("VanguardTest");
        QSettings::setPath(QSettings::NativeFormat, QSettings::UserScope, config.path());
        QQuickStyle::setStyle("Basic");
        qmlRegisterSingletonInstance("Vanguard", 1, 0, "Desktop", &desktop);
    }

    void passwords() {
        auto result = generate(20, 15, 50);
        QCOMPARE(result.values.size(), 50);
        for (const auto &v : result.values) {
            QCOMPARE(v.size(), 20);
            for (const QString &type : QStringList{"[A-Z]", "[a-z]", "[0-9]", "[^a-zA-Z0-9]"})
                QVERIFY(v.contains(QRegularExpression(type)));
        }
        for (int mask = 1; mask < 16; ++mask) {
            auto batch = generate(4, mask, 50);
            QCOMPARE(batch.values.size(), 50);
            for (const auto &v : batch.values) {
                for (int k = 0; k < 4; ++k)
                    QCOMPARE(v.contains(QRegularExpression(QStringList{"[A-Z]", "[a-z]", "[0-9]", "[^a-zA-Z0-9]"}[k])), bool(mask & (1 << k)));
            }
        }
        auto exact = generate(4, 5);
        QCOMPARE(exact.combinations, std::pow(36,4) - std::pow(26,4) - 10000);
        QCOMPARE(exact.bits, std::log2(exact.combinations));
    }

    void combinations() {
        for (int mask = 1; mask < 16; ++mask) {
            double previous = 0;
            for (int length = 4; length <= 128; ++length) {
                const auto result = generate(length, mask);
                QVERIFY(result.error.isEmpty());
                QVERIFY(std::isfinite(result.combinations));
                QVERIFY(result.combinations > previous);
                QCOMPARE(result.bits, std::log2(result.combinations));
                previous = result.combinations;
            }
        }
    }

    void limits() {
        auto max = generate(128, 15, 50);
        QCOMPARE(max.values.size(), 50);
        QVERIFY(std::isfinite(max.bits));
        for (const auto &v : max.values)
            QCOMPARE(v.size(), 128);
        QVERIFY(generate(20, 0).values.isEmpty());
        QVERIFY(generate(129, 15).values.isEmpty());
        QVERIFY(generate(3, 15).values.isEmpty());
        QVERIFY(generate(20, 15, 0).values.isEmpty());
        QVERIFY(generate(20, 15, 51).values.isEmpty());
    }

    void clipboard() {
        auto *clipboard = QGuiApplication::clipboard();
        QVERIFY(desktop.copy("first", 1));
        QCOMPARE(clipboard->text(), "first");
#ifdef Q_OS_WIN
        QVERIFY(clipboard->mimeData()->hasFormat(
            "application/x-qt-windows-mime;value=\"ExcludeClipboardContentFromMonitorProcessing\""));
#else
        QCOMPARE(clipboard->mimeData()->data("application/x-kde-passwordManagerHint"), "secret");
#endif
        QTRY_VERIFY_WITH_TIMEOUT(clipboard->text().isEmpty(), 2000);
        QVERIFY(desktop.copy("second", 1));
        clipboard->setText("second");
        desktop.clearCopy();
        QCOMPARE(clipboard->text(), "second");
        QVERIFY(desktop.copy("test", 0));
        clipboard->setText("other content");
        desktop.clearCopy();
        QCOMPARE(clipboard->text(), "other content");
    }

    void userInterface() {
        QQmlApplicationEngine engine;
        engine.load(QUrl("qrc:/ui/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QCOMPARE(window->minimumSize(), QSize(414, 601));
        auto passwords = [&] {
            return window->property("passwords").value<QJSValue>().toVariant().toStringList();
        };
        auto secret = [&] { return passwords().value(0); };
        auto item = [&](const char *name) {
            std::function<QQuickItem *(QQuickItem *)> find = [&](QQuickItem *parent) -> QQuickItem * {
                if (parent->objectName() == name && parent->isVisible())
                    return parent;
                for (auto *child : parent->childItems())
                    if (auto *result = find(child))
                        return result;
                return nullptr;
            };
            return find(window->contentItem());
        };
        auto click = [&](const char *name) {
            auto *target = item(name);
            QVERIFY2(target, name);
            auto center = target->mapToScene(target->boundingRect().center()).toPoint();
            QVERIFY2(QRect(QPoint(), window->size()).contains(center), name);
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, center);
            QTest::qWait(23);
        };
        auto capture = [&](const char *name) {
            if (qEnvironmentVariableIsSet("VANGUARD_SNAPSHOTS")) {
                QTest::qWait(180);
                QVERIFY(window->grabWindow().save(QString::fromLatin1(name) + ".png"));
            }
        };
        QCOMPARE(secret().size(), 20);
        auto *strength = item("strengthLabel");
        auto *combinations = item("combinations");
        QVERIFY(strength && combinations);
        QCOMPARE(strength->property("text").toString(), "Maximum Strength");
        QVERIFY(combinations->property("text").toString().contains("2.59 × 10³⁹"));
        auto checkSummary = [&] {
            QSignalSpy rendered(window, &QQuickWindow::frameSwapped);
            window->requestUpdate();
            QVERIFY(rendered.wait(1500));
            auto *summary = item("summary");
            auto *bits = item("bits");
            QVERIFY(summary && bits);
            QQuickItem *card = summary->parentItem();
            auto bounds = [card](QQuickItem *label) {
                return label->mapRectToItem(card, label->boundingRect());
            };
            const auto title = bounds(strength);
            const auto entropy = bounds(bits);
            const auto count = bounds(combinations);
            QVERIFY(title.width() > 0 && count.width() > 0);
            QVERIFY(title.right() < entropy.left() && entropy.right() < count.left());
            QVERIFY(count.right() <= card->width() - 15);
            QVERIFY(qAbs(title.center().y() - count.center().y()) < 2);
            QVERIFY(qAbs(entropy.center().y() - count.center().y()) < 2);
        };
        auto checkPanel = [&](bool dark) {
            auto *card = item("summary")->parentItem();
            const auto background = card->property("color").value<QColor>();
            QCOMPARE(background, dark ? QColor("#25221f") : window->property("surface").value<QColor>());
            for (const auto *name : {"strengthLabel", "bits", "combinations", "output"}) {
                auto *label = item(name);
                QVERIFY(label);
                QCOMPARE(label->property("color").value<QColor>().lightness() > 127, dark);
            }
            const auto text = item("output")->property("text").toString();
            QVERIFY(text.contains(dark ? "#ffd18c" : "#175fa6"));
            QVERIFY(text.contains(dark ? "#ff865b" : "#bb400c"));
            QCOMPARE(item("refresh")->property("fill").value<QColor>().lightness() < 128, dark);
        };
        checkSummary();
        checkPanel(false);
        capture("main");
        auto first = secret();
        click("copy");
        QVERIFY(QGuiApplication::clipboard()->text() == first);
        click("visibility");
        QVERIFY(window->property("masking").toBool());
        QVERIFY(!item("output")->property("text").toString().contains(first.front()));
        QTest::keyClick(window, Qt::Key_H, Qt::ControlModifier);
        QVERIFY(!window->property("masking").toBool());
        click("refresh");
        QVERIFY(secret() != first);
        click("sizePlus");
        QCOMPARE(secret().size(), 21);
        click("group0");
        QVERIFY(!secret().contains(QRegularExpression("[A-Z]")));
        QCOMPARE(strength->property("text").toString(), "Extremely Strong");
        QVERIFY(combinations->property("text").toString().contains("2.93 × 10³⁸"));
        first = secret();
        click("quantityPlus");
        QCOMPARE(passwords().size(), 2);
        QVERIFY(combinations->property("text").toString().contains("2.93 × 10³⁸"));
        QVERIFY(secret() == first);
        click("copyRow1");
        QVERIFY(QGuiApplication::clipboard()->text() == passwords().at(1));
        click("copy");
        QVERIFY(QGuiApplication::clipboard()->text() == passwords().join('\n'));
        click("visibility");
        QCOMPARE(item("password0")->property("text").toString(), QString(21, QChar(0x2022)));
        click("visibility");

        auto *slider = item("quantitySlider");
        QVERIFY(slider);
        auto drag = [&](int start, int end) {
            QPoint left = slider->mapToScene(QPointF(start, slider->height()/2)).toPoint();
            QPoint right = slider->mapToScene(QPointF(end, slider->height()/2)).toPoint();
            QTest::mousePress(window, Qt::LeftButton, Qt::NoModifier, left);
            QTest::mouseMove(window, (left+right)/2, 20);
            QTest::mouseMove(window, right, 20);
            QTest::mouseRelease(window, Qt::LeftButton, Qt::NoModifier, right);
            QTest::qWait(50);
        };
        drag(20, slider->width()-2);
        QCOMPARE(passwords().size(), 50);
        QVERIFY(secret() == first);
        QCOMPARE(item("password0")->property("color"), window->property("ink"));
        capture("batch");
        QTest::keyClick(window, Qt::Key_C, Qt::ControlModifier);
        QVERIFY(QGuiApplication::clipboard()->text() == passwords().join('\n'));
        auto *list = item("passwordList");
        QVERIFY(list);
        QVERIFY(QMetaObject::invokeMethod(list, "positionViewAtEnd"));
        QTest::qWait(70);
        click("copyRow49");
        QVERIFY(QGuiApplication::clipboard()->text() == passwords().last());
        click("sizeMinus");
        for (const auto &v : passwords()) {
            QCOMPARE(v.size(), 20);
            QVERIFY(!v.contains(QRegularExpression("[A-Z]")));
        }
        click("refresh");
        QCOMPARE(passwords().size(), 50);
        drag(slider->width()-10, 2);
        QCOMPARE(passwords().size(), 1);
        QVERIFY(combinations->property("text").toString().contains("4.28 × 10³⁶"));
        first = secret();
        click("settings");
        capture("settings");
        click("theme1");
        click("regenerateKey");
        QTest::keyClick(window, Qt::Key_G, Qt::ControlModifier);
        click("back");
        QVERIFY(window->property("dark").toBool());
        checkPanel(true);
        capture("dark");
        QVERIFY(secret() == first);
        QSignalSpy frame(window, &QQuickWindow::frameSwapped);
        window->resize(window->minimumSize());
        window->requestUpdate();
        QVERIFY(frame.wait(1500));
        capture("narrow");
        auto setNumber = [&](const char *name, int value) {
            click(name);
            QTest::keyClick(window, Qt::Key_A, Qt::ControlModifier);
            for (char c : QByteArray::number(value)) QTest::keyClick(window, c);
            QTest::keyClick(window, Qt::Key_Return);
        };
        setNumber("sizeInput", 128);
        QCOMPARE(secret().size(), 128);
        QVERIFY(combinations->property("text").toString().contains("3.64 × 10²³⁴"));
        checkSummary();
        capture("long");
        first = secret();
        QTest::keyClick(window, Qt::Key_G, Qt::ControlModifier);
        QVERIFY(secret() != first);
        QTest::keyClick(window, Qt::Key_C, Qt::ControlModifier);
        QVERIFY(QGuiApplication::clipboard()->text() == secret());

        first = secret();
        click("settings");
        click("theme0");
        click("back");
        checkPanel(false);
        QVERIFY(secret() == first);

        click("group0");
        setNumber("sizeInput", 22);
        checkSummary();
        QCOMPARE(window->size(), window->minimumSize());
        for (const char *name : {"output", "copy", "sizeInput", "quantityInput",
                                 "group0", "group1", "group2", "group3"}) {
            auto *control = item(name);
            QVERIFY2(control, name);
            QVERIFY2(window->contentItem()->boundingRect().contains(
                         control->mapRectToScene(control->boundingRect())), name);
        }
        capture("minimum");
        window->resize(496, 610);
        setNumber("sizeInput", 4);
        QCOMPARE(secret().size(), 4);
        QCOMPARE(strength->property("text").toString(), "Very Weak");
        checkSummary();
        checkPanel(false);
        capture("short");

        setNumber("sizeInput", 13);
        setNumber("quantityInput", 14);
        checkSummary();
        const auto batch = passwords();
        QCOMPARE(batch.size(), 14);
        auto *options = item("options");
        QVERIFY(options && list->isVisible());
        const auto optionsHeight = options->height();
        const auto listHeight = list->height();
        const auto initialHeight = window->height();
        QVERIFY(QMetaObject::invokeMethod(list, "positionViewAtEnd"));
        QTRY_VERIFY(list->property("contentY").toReal() > 0);
        QTest::mouseMove(window, QPoint(10, 10));
        for (int height : {956, 1200, 816, 610}) {
            window->resize(496, height);
            checkSummary();
            QCOMPARE(list->height(), listHeight + height - initialHeight);
            QCOMPARE(options->height(), optionsHeight);
            QCOMPARE(options->mapToScene(QPointF(0, optionsHeight)).y(), height - 16);
            QVERIFY(passwords() == batch);
            if (height == 956) {
                QTRY_VERIFY(list->property("contentHeight").toReal() <= list->height());
                QTRY_VERIFY(list->property("atYBeginning").toBool());
                capture("tall");
                click("copyRow13");
                QVERIFY(QGuiApplication::clipboard()->text() == batch.last());
            }
        }
        setNumber("quantityInput", 1);
        window->resize(window->minimumSize());

        const QStringList labels = {"Extremely Weak", "Very Weak", "Weak", "Below Average",
                                    "Average", "Above Average", "Strong", "Very Strong",
                                    "Extremely Strong", "Maximum Strength"};
        const int digitLengths[] = {4, 7, 11, 15, 19, 22, 25, 29, 34, 39};
        for (int i = 0; i < labels.size(); ++i) {
            QVERIFY(window->setProperty("result", desktop.create(digitLengths[i], 4)));
            QCOMPARE(strength->property("text").toString(), labels[i]);
            checkSummary();
        }
        for (int width : {414, 496, 680}) {
            window->resize(width, 610);
            for (int length : {20, 86, 128}) {
                QVERIFY(window->setProperty("result", desktop.create(length, 15)));
                checkSummary();
                if (length == 86)
                    QVERIFY(combinations->property("text").toString().contains("4.89 × 10¹⁶⁹"));
            }
        }
    }
};

QTEST_MAIN(Tests)
#include "tests.moc"
