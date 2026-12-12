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

    QDBusMessage reply;
    {
        QDBusMessage call = QDBusMessage::createMethodCall(
            QStringLiteral("org.kde.KWin.ScreenShot2"),
            QStringLiteral("/org/kde/KWin/ScreenShot2"),
            QStringLiteral("org.kde.KWin.ScreenShot2"),
            QStringLiteral("CaptureWorkspace"));
        const QVariantMap options{{QStringLiteral("include-cursor"), false}};

        // Close every local copy of the write end before reading. If KWin
        // closes its end early, the read must see EOF and report a short frame.
        QDBusUnixFileDescriptor descriptor;
        descriptor.giveFileDescriptor(pipeFds[1]);
        call << options << QVariant::fromValue(descriptor);
        reply = QDBusConnection::sessionBus().call(call, QDBus::Block, 30000);
    }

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

    if (app.arguments().contains(QStringLiteral("--verify-fixtures"))) {
        const QRgb panelColor = qRgb(0x0B, 0x10, 0x20);
        const QRgb appColor = qRgb(0x10, 0x18, 0x28);
        int panelSamples = 0;
        int appSamples = 0;
        for (int y = 0; y < height; y += 4) {
            for (int x = 0; x < width; x += 4) {
                const QRgb pixel = image.pixel(x, y) | 0xFF000000;
                panelSamples += y < height / 4 && pixel == panelColor;
                appSamples += pixel == appColor;
            }
        }
        qInfo() << "fixture samples: top panel" << panelSamples << "Qt window" << appSamples;
        if (panelSamples < 100 || appSamples < 100) {
            return fail(QStringLiteral("screenshot lacks visible panel or Qt window pixels"));
        }
    }

    qInfo().noquote() << "gap-screenshot: saved" << outputPath << width << "x" << height;
    return 0;
}
