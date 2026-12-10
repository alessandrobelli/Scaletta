#include "portalfilepicker.h"

// Without the desktop portal (Windows, macOS) the dialogs are the system's
// own, through Qt. Each answer is given after the call returns, as the
// portal's would be, so the window handles both the same way.
#ifndef SCALETTA_DBUS

#include <QDir>
#include <QFileDialog>
#include <QFileInfo>
#include <QMetaObject>

namespace {
QString existingFolderOrHome(const QString &folder) {
    return !folder.isEmpty() && QFileInfo(folder).isDir() ? folder : QDir::homePath();
}

QString documentFilters() {
    return PortalFilePicker::tr("Markdown files") + QStringLiteral(" (*.md *.markdown);;")
           + PortalFilePicker::tr("All files") + QStringLiteral(" (*)");
}
} // namespace

PortalFilePicker::PortalFilePicker(QObject *parent) : QObject(parent) {}

PortalFilePicker::~PortalFilePicker() = default;

void PortalFilePicker::openFile(const QString &folder) {
    const QString chosen = QFileDialog::getOpenFileName(nullptr, tr("Open File"),
                                                        existingFolderOrHome(folder), documentFilters());
    QMetaObject::invokeMethod(this, [this, chosen] {
        if (chosen.isEmpty())
            emit cancelled(false);
        else
            emit openSelected(QUrl::fromLocalFile(chosen));
    }, Qt::QueuedConnection);
}

void PortalFilePicker::saveFile(const QUrl &suggestedUrl) {
    const QString fallbackName = tr("Untitled") + QStringLiteral(".md");
    const QFileInfo target(suggestedUrl.isLocalFile()
                               ? suggestedUrl.toLocalFile()
                               : QDir::home().filePath(fallbackName));
    const QString fileName = target.fileName().isEmpty() ? fallbackName : target.fileName();
    const QString start = QDir(existingFolderOrHome(target.absolutePath())).filePath(fileName);
    const QString chosen = QFileDialog::getSaveFileName(nullptr, tr("Save File"), start, documentFilters());
    QMetaObject::invokeMethod(this, [this, chosen] {
        if (chosen.isEmpty())
            emit cancelled(true);
        else
            emit saveSelected(QUrl::fromLocalFile(chosen));
    }, Qt::QueuedConnection);
}

void PortalFilePicker::openFolder(const QString &folder) {
    const QString chosen = QFileDialog::getExistingDirectory(nullptr, tr("Choose Notes Folder"),
                                                             existingFolderOrHome(folder));
    QMetaObject::invokeMethod(this, [this, chosen] {
        if (chosen.isEmpty())
            emit cancelled(false);
        else
            emit folderSelected(QUrl::fromLocalFile(chosen));
    }, Qt::QueuedConnection);
}

#endif // SCALETTA_DBUS
