#include <QAbstractListModel>
#include <QApplication>
#include <QCommandLineParser>
#include <QCoreApplication>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QEventLoop>
#include <QFrame>
#include <QHBoxLayout>
#include <QKeyEvent>
#include <QKeySequence>
#include <QLabel>
#include <QMessageBox>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWidget>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QPushButton>
#include <QShortcut>
#include <QTextStream>
#include <QTimer>
#include <QUrl>
#include <QVBoxLayout>
#include <QWidget>

class PreviewListModel final : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(QString lastUser READ lastUser CONSTANT)
    Q_PROPERTY(int lastIndex READ lastIndex CONSTANT)
    Q_PROPERTY(int count READ count CONSTANT)
public:
    enum Roles { NameRole = Qt::UserRole + 1, RealNameRole, IconRole, HomeDirRole, FileRole };
    explicit PreviewListModel(bool sessions, QObject *parent = nullptr)
        : QAbstractListModel(parent), m_sessions(sessions) {}

    int rowCount(const QModelIndex &parent) const override {
        Q_UNUSED(parent);
        return 1;
    }
    Q_INVOKABLE int rowCount() const { return 1; }
    int count() const { return 1; }
    Q_INVOKABLE int index(int row, int column = 0) const {
        Q_UNUSED(column);
        return row;
    }
    Q_INVOKABLE QVariant data(int row, int role) const {
        const auto value = get(row);
        if (role == Qt::UserRole + 1) return value.value("name");
        if (role == Qt::UserRole + 2) return value.value("realName");
        return {};
    }
    Q_INVOKABLE QVariantMap get(int row) const {
        if (row != 0) return {};
        if (m_sessions) return {{"name", "Windows"}, {"file", "windows"}};
        const QString user = qEnvironmentVariable("USERNAME", "Windows user");
        return {{"name", user}, {"realName", user}, {"icon", ""}, {"homeDir", QDir::homePath()}};
    }
    QVariant data(const QModelIndex &index, int role) const override {
        if (!index.isValid() || index.row() != 0) return {};
        const auto value = get(0);
        switch (role) {
        case NameRole: return value.value("name");
        case RealNameRole: return value.value("realName");
        case IconRole: return value.value("icon");
        case HomeDirRole: return value.value("homeDir");
        case FileRole: return value.value("file");
        default: return {};
        }
    }
    QHash<int, QByteArray> roleNames() const override {
        return {{NameRole, "name"}, {RealNameRole, "realName"}, {IconRole, "icon"},
                {HomeDirRole, "homeDir"}, {FileRole, "file"}};
    }
    QString lastUser() const { return qEnvironmentVariable("USERNAME", "Windows user"); }
    int lastIndex() const { return 0; }
private:
    bool m_sessions;
};

class PreviewKeyboard final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool numLock READ numLock CONSTANT)
    Q_PROPERTY(bool capsLock READ capsLock CONSTANT)
public:
    using QObject::QObject;
    bool numLock() const { return false; }
    bool capsLock() const { return false; }
};

class PreviewSddm final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString hostName READ hostName CONSTANT)
public:
    using QObject::QObject;
    QString hostName() const { return QStringLiteral("Windows preview"); }
    Q_INVOKABLE void login(const QString &, const QString &, int) {
        // Read-only preview: never authenticate, retain, or forward credentials.
    }
    Q_INVOKABLE void reboot() {}
    Q_INVOKABLE void powerOff() {}
    Q_INVOKABLE void suspend() {}
signals:
    void loginFailed();
    void loginSucceeded();
};

static QVariantMap readThemeConfig(const QString &fileName) {
    QVariantMap result;
    QFile file(fileName);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return result;
    const auto lines = QString::fromUtf8(file.readAll()).split('\n');
    for (QString line : lines) {
        line = line.trimmed();
        if (line.isEmpty() || line.startsWith('#') || line.startsWith('[')) continue;
        const qsizetype equals = line.indexOf('=');
        if (equals > 0)
            result.insert(line.left(equals).trimmed(), line.mid(equals + 1).trimmed());
    }
    return result;
}

static void exposePreviewContext(QQmlContext *context, PreviewListModel *users,
                                 PreviewListModel *sessions, PreviewKeyboard *keyboard,
                                 PreviewSddm *sddm, const QVariantMap &config) {
    context->setContextProperty("userModel", users);
    context->setContextProperty("sessionModel", sessions);
    context->setContextProperty("keyboard", keyboard);
    context->setContextProperty("sddm", sddm);
    context->setContextProperty("config", config);
}

static int validateThemes(QQmlEngine &engine, const QString &themesRoot) {
    QDir root(themesRoot);
    const auto folders = root.entryInfoList(QDir::Dirs | QDir::NoDotAndDotDot);
    int checked = 0;
    int failed = 0;
    QTextStream out(stdout);
    QTextStream err(stderr);
    for (const QFileInfo &folder : folders) {
        QDirIterator iterator(folder.absoluteFilePath(), {"Main.qml"}, QDir::Files,
                              QDirIterator::Subdirectories);
        while (iterator.hasNext()) {
            const QString qmlFile = iterator.next();
            QQmlComponent component(&engine, QUrl::fromLocalFile(qmlFile));
            if (component.status() == QQmlComponent::Error) {
                ++failed;
                err << "[QML ERROR] " << qmlFile << "\n";
                for (const auto &error : component.errors())
                    err << "  " << error.toString() << "\n";
            } else {
                ++checked;
                out << "[QML OK] " << qmlFile << "\n";
            }
        }
    }
    out << "QML validation: " << checked << " compiled, " << failed << " failed.\n";
    return failed == 0 && checked > 0 ? 0 : 2;
}

class PreviewWindow final : public QWidget {
    Q_OBJECT
public:
    explicit PreviewWindow(const QString &themeDir, bool smokeMode = false) : m_smokeMode(smokeMode) {
        setWindowTitle("Qylock - Live theme preview");
        setWindowFlags(Qt::Window | Qt::FramelessWindowHint);
        setStyleSheet("QWidget{background:#10131b;color:#f4f6fc;} QLabel{color:#f4f6fc;} "
                      "QPushButton{background:#536bc1;border:0;border-radius:6px;"
                      "padding:8px 14px;color:white;font-weight:600;}");
        auto *layout = new QVBoxLayout(this);
        layout->setContentsMargins(0, 0, 0, 0);
        layout->setSpacing(0);
        auto *bar = new QFrame(this);
        bar->setStyleSheet("QFrame{background:rgba(12,16,26,235);border-bottom:1px solid #39445b;}");
        auto *barLayout = new QHBoxLayout(bar);
        barLayout->setContentsMargins(18, 9, 18, 9);
        auto *label = new QLabel(
            "PREVIEW ONLY  -  Windows handles sign-in  -  Keyboard input is disabled", bar);
        label->setStyleSheet("color:#dbe3f8;font-size:12px;");
        auto *close = new QPushButton("Exit preview  (Esc)", bar);
        barLayout->addWidget(label, 1);
        barLayout->addWidget(close);
        layout->addWidget(bar);

        m_view = new QQuickWidget(this);
        m_view->setResizeMode(QQuickWidget::SizeRootObjectToView);
        m_view->setFocusPolicy(Qt::NoFocus);
        m_view->engine()->addImportPath(QCoreApplication::applicationDirPath() + "/qml");
        auto *users = new PreviewListModel(false, this);
        auto *sessions = new PreviewListModel(true, this);
        auto *keyboard = new PreviewKeyboard(this);
        auto *sddm = new PreviewSddm(this);
        exposePreviewContext(m_view->rootContext(), users, sessions, keyboard, sddm,
                             readThemeConfig(themeDir + "/theme.conf"));
        connect(m_view, &QQuickWidget::statusChanged, this, [this](QQuickWidget::Status status) {
            if (status == QQuickWidget::Ready) {
                if (auto *rootItem = m_view->rootObject()) {
                    rootItem->setEnabled(false);
                    rootItem->setFocus(false);
                }
                m_view->setFocusPolicy(Qt::NoFocus);
            } else if (status == QQuickWidget::Error) {
                QStringList errors;
                for (const auto &error : m_view->errors()) errors << error.toString();
                m_loadError = errors.join("\n");
                if (!m_smokeMode)
                    QMessageBox::critical(this, "Theme could not load", m_loadError);
            }
        });
        m_view->setSource(QUrl::fromLocalFile(themeDir + "/Main.qml"));
        layout->addWidget(m_view, 1);
        connect(close, &QPushButton::clicked, this, &QWidget::close);
        auto *escape = new QShortcut(QKeySequence(Qt::Key_Escape), this);
        connect(escape, &QShortcut::activated, this, &QWidget::close);
        QTimer::singleShot(0, this, [this] {
            showFullScreen();
            if (auto *rootItem = m_view->rootObject()) {
                rootItem->setEnabled(false);
                rootItem->setFocus(false);
            }
            m_view->setFocusPolicy(Qt::NoFocus);
        });
    }
    bool waitForReady(int timeoutMs = 2500) {
        if (m_view->status() == QQuickWidget::Ready) {
            QCoreApplication::processEvents(QEventLoop::AllEvents, 150);
            return true;
        }
        if (m_view->status() == QQuickWidget::Error) return false;
        QEventLoop loop;
        QTimer timeout;
        timeout.setSingleShot(true);
        connect(&timeout, &QTimer::timeout, &loop, &QEventLoop::quit);
        connect(m_view, &QQuickWidget::statusChanged, &loop,
                [&loop](QQuickWidget::Status status) {
                    if (status == QQuickWidget::Ready || status == QQuickWidget::Error)
                        loop.quit();
                });
        timeout.start(timeoutMs);
        loop.exec();
        QCoreApplication::processEvents(QEventLoop::AllEvents, 150);
        return m_view->status() == QQuickWidget::Ready;
    }
    QString loadError() const { return m_loadError; }
protected:
    void keyPressEvent(QKeyEvent *event) override {
        if (event->key() == Qt::Key_Escape) {
            close();
            return;
        }
        QWidget::keyPressEvent(event);
    }
private:
    QQuickWidget *m_view{};
    bool m_smokeMode{false};
    QString m_loadError;
};

static int smokeAllThemes(const QString &themesRoot) {
    QDirIterator iterator(themesRoot, {"Main.qml"}, QDir::Files, QDirIterator::Subdirectories);
    int passed = 0;
    int failed = 0;
    QTextStream out(stdout);
    QTextStream err(stderr);
    while (iterator.hasNext()) {
        const QString mainFile = iterator.next();
        const QString themeDir = QFileInfo(mainFile).absolutePath();
        PreviewWindow preview(themeDir, true);
        if (preview.waitForReady()) {
            ++passed;
            out << "[QML RUNTIME OK] " << themeDir << "\n";
        } else {
            ++failed;
            err << "[QML RUNTIME ERROR] " << themeDir << "\n" << preview.loadError() << "\n";
        }
        preview.close();
        QCoreApplication::processEvents();
    }
    out << "QML runtime smoke test: " << passed << " passed, " << failed << " failed.\n";
    return failed == 0 && passed > 0 ? 0 : 3;
}

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QCoreApplication::setApplicationName("Qylock Theme Host");
    QQuickStyle::setStyle("Basic");
    QCommandLineParser parser;
    parser.addHelpOption();
    QCommandLineOption validate(QStringLiteral("validate-all"), "Compile all theme QML files.", "themes-directory");
    QCommandLineOption smoke(QStringLiteral("smoke-all"), "Instantiate all theme QML scenes in read-only mode.", "themes-directory");
    QCommandLineOption smokeOne(QStringLiteral("smoke-one"), "Instantiate one theme in read-only mode.", "theme-directory");
    parser.addOption(validate);
    parser.addOption(smoke);
    parser.addOption(smokeOne);
    parser.addPositionalArgument("theme-directory", "Directory containing the selected theme's Main.qml.");
    parser.process(app);

    QQmlEngine engine;
    engine.addImportPath(QCoreApplication::applicationDirPath() + "/qml");
    if (parser.isSet(validate))
        return validateThemes(engine, parser.value(validate));
    if (parser.isSet(smoke))
        return smokeAllThemes(parser.value(smoke));
    if (parser.isSet(smokeOne)) {
        PreviewWindow preview(parser.value(smokeOne), true);
        return preview.waitForReady() ? 0 : 3;
    }

    const auto args = parser.positionalArguments();
    if (args.isEmpty() || !QFileInfo::exists(args.first() + "/Main.qml")) {
        QTextStream(stderr) << "Usage: Qylock.ThemeHost.exe <theme-directory> | --validate-all <themes-directory>\n";
        return 2;
    }
    PreviewWindow window(QDir(args.first()).absolutePath());
    return app.exec();
}

#include "main.moc"
