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
    // Whether a path (not a URL) is an existing directory, e.g. a saved
    // tab's directory before a shell is started in it.
    bool isDirectory(const QString& path);
};

#endif // FILEIO_H
