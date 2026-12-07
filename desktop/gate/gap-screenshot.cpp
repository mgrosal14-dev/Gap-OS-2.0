/*
 * GAP OS gate screenshot helper.
 *
 * Calls KWin's org.kde.KWin.ScreenShot2 D-Bus interface, reads the raw
 * image from the pipe KWin writes to, and saves it as a PNG.
 *
 * This is a gate fixture, but the same interface is what a future GAP
 * screenshot tool will use. It deliberately has no UI and no dependency
 * beyond Qt Core/Gui/DBus.
 */

#include <QCoreApplication>
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusUnixFileDescriptor>
#include <QDebug>
#include <QImage>
#include <QJsonDocument>
#include <QVariantMap>

#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>

namespace {

int fail(const QString &message)
{
    qWarning().noquote() << "gap-screenshot:" << message;
    return 1;
}

} // namespace

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);

    const QString outputPath = argc > 1
        ? QString::fromLocal8Bit(argv[1])
        : QStringLiteral("/tmp/gap-screenshot.png");

    int pipeFds[2];
    if (::pipe2(pipeFds, O_CLOEXEC) != 0) {
        return fail(QStringLiteral("pipe2 failed: %1").arg(QString::fromLocal8Bit(std::strerror(errno))));
    }

    // Give Qt its own descriptor so the lifetime of the QDBusUnixFileDescriptor
    // cannot close the pipe end that we still need to close ourselves.
    const int dbusWriteFd = ::dup(pipeFds[1]);
    if (dbusWriteFd < 0) {
        ::close(pipeFds[0]);
        ::close(pipeFds[1]);
        return fail(QStringLiteral("dup failed: %1").arg(QString::fromLocal8Bit(std::strerror(errno))));
    }

    QDBusMessage call = QDBusMessage::createMethodCall(
        QStringLiteral("org.kde.KWin.ScreenShot2"),
        QStringLiteral("/org/kde/KWin/ScreenShot2"),
        QStringLiteral("org.kde.KWin.ScreenShot2"),
        QStringLiteral("CaptureWorkspace"));

    QVariantMap options;
    options.insert(QStringLiteral("include-cursor"), false);

    QDBusMessage reply;
    {
        const QDBusUnixFileDescriptor descriptor(dbusWriteFd);
        call << options << QVariant::fromValue(descriptor);
        reply = QDBusConnection::sessionBus().call(call, QDBus::Block, 120000);
    }

    ::close(pipeFds[1]);

    if (reply.type() == QDBusMessage::ErrorMessage) {
        ::close(pipeFds[0]);
        return fail(QStringLiteral("KWin rejected the request: %1 (%2)")
                        .arg(reply.errorName(), reply.errorMessage()));
    }

    const QVariantMap results = qdbus_cast<QVariantMap>(reply.arguments().value(0));
    const QString type = results.value(QStringLiteral("type")).toString();
    const int width = results.value(QStringLiteral("width")).toInt();
    const int height = results.value(QStringLiteral("height")).toInt();
    const int stride = results.value(QStringLiteral("stride")).toInt();
    const int format = results.value(QStringLiteral("format")).toInt();
    const double scale = results.value(QStringLiteral("scale")).toDouble();

    if (type != QLatin1String("raw") || width <= 0 || height <= 0 || stride <= 0) {
        ::close(pipeFds[0]);
        return fail(QStringLiteral("unexpected metadata: %1").arg(QString::fromUtf8(QJsonDocument::fromVariant(results).toJson(QJsonDocument::Compact))));
    }

    const qsizetype expected = qsizetype(stride) * height;
    QByteArray pixels(expected, Qt::Uninitialized);
    qsizetype total = 0;
    while (total < expected) {
        const ssize_t count = ::read(pipeFds[0], pixels.data() + total, size_t(expected - total));
        if (count > 0) {
            total += count;
        } else if (count == 0) {
            break;
        } else if (errno == EINTR) {
            continue;
        } else {
            qWarning().noquote() << "gap-screenshot: read failed:"
                                 << QString::fromLocal8Bit(std::strerror(errno));
            break;
        }
    }
    ::close(pipeFds[0]);

    if (total != expected) {
        return fail(QStringLiteral("short read: %1 of %2 bytes").arg(total).arg(expected));
    }

    QImage image(reinterpret_cast<const uchar *>(pixels.constData()),
                 width, height, stride, static_cast<QImage::Format>(format));
    if (image.isNull()) {
        return fail(QStringLiteral("QImage rejected the screenshot buffer"));
    }
    if (scale > 0.0) {
        image.setDevicePixelRatio(scale);
    }
    if (!image.save(outputPath, "PNG")) {
        return fail(QStringLiteral("could not save %1").arg(outputPath));
    }

    qInfo().noquote() << "gap-screenshot: saved" << outputPath << width << "x" << height;
    return 0;
}
