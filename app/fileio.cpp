#include "fileio.h"

#include <QFileInfo>

FileIO::FileIO()
{
}

bool FileIO::write(const QString& sourceUrl, const QString& data) {
    if (sourceUrl.isEmpty())
        return false;

    QUrl url(sourceUrl);
    QFile file(url.toLocalFile());
    if (!file.open(QFile::WriteOnly | QFile::Truncate))
        return false;

    QTextStream out(&file);
    out << data;
    file.close();
    return true;
}

QString FileIO::read(const QString& sourceUrl) {
    if (sourceUrl.isEmpty())
        return "";

    QUrl url(sourceUrl);
    QFile file(url.toLocalFile());
    if (!file.open(QFile::ReadOnly))
        return "";

    QTextStream in(&file);
    QString result = in.readAll();

    file.close();

    return result;
}

QString FileIO::readResource(const QString& resourceUrl) {
    QString path = resourceUrl;
    if (path.startsWith(QLatin1String("qrc:")))
        path = path.mid(4);
    if (!path.startsWith(QLatin1Char('/')) && !path.startsWith(QLatin1String(":/")))
        return "";
    if (!path.startsWith(QLatin1Char(':')))
        path.prepend(QLatin1Char(':'));

    QFile file(path);
    if (!file.open(QFile::ReadOnly))
        return "";
    return QString::fromUtf8(file.readAll());
}

bool FileIO::isDirectory(const QString& path) {
    return !path.isEmpty() && QFileInfo(path).isDir();
}
