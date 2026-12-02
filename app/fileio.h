#ifndef FILEIO_H
#define FILEIO_H

#include <QObject>
#include <QFile>
#include <QTextStream>
#include <QUrl>

class FileIO : public QObject
{
    Q_OBJECT

public:
    FileIO();

public slots:
    bool write(const QString& sourceUrl, const QString& data);
    QString read(const QString& sourceUrl);
    /// Reads a file bundled in the app (a qrc: URL or a :/ path), such as
    /// office mode's rooms. QML can't read them itself without being allowed
    /// to read any local file. Returns "" for anything else.
    QString readResource(const QString& resourceUrl);
};

#endif // FILEIO_H
