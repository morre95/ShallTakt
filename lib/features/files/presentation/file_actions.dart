import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/background_work.dart';
import '../../../core/platform/document_access.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/name_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/remote_files.dart';
import '../application/files_controller.dart';
import '../domain/file_names.dart';
import 'file_details.dart';
import 'file_labels.dart';

/// What the user can do with files: asks first, and tells how it went.
class FileActions {
  FileActions(this._context, WidgetRef ref, String sessionId)
    : _controller = ref.read(filesControllerProvider(sessionId).notifier),
      _documents = ref.read(documentAccessProvider),
      _background = ref.read(backgroundWorkProvider.notifier),
      _l10n = AppLocalizations.of(_context),
      // A transfer can end after the user has left the screen.
      _messenger = ScaffoldMessenger.of(_context);

  final BuildContext _context;
  final FilesController _controller;
  final DocumentAccess? _documents;
  final BackgroundWork _background;
  final AppLocalizations _l10n;
  final ScaffoldMessengerState _messenger;

  /// Runs [action] and tells why it failed.
  Future<void> attempt(Future<void> Function() action) async {
    try {
      await action();
    } on FilesFailure catch (failure) {
      _messenger.showMessage(failure.error.label(_l10n));
    } on PlatformException {
      _messenger.showMessage(FilesError.phone.label(_l10n));
    }
  }

  Future<void> open(String path) => attempt(() => _controller.open(path));

  Future<void> openParent() => attempt(_controller.openParent);

  Future<void> refresh() => attempt(_controller.refresh);

  Future<void> showDetails(RemoteFile file, {required bool isBusy}) async {
    final action = await showFileDetails(
      _context,
      file,
      canDownload: _documents != null && !isBusy,
    );
    if (!_context.mounted) return;
    switch (action) {
      case FileAction.download:
        await _download(file);
      case FileAction.rename:
        await _rename(file);
      case FileAction.delete:
        await _delete(file);
      case null:
    }
  }

  /// Picks a file on the phone, or a place for one, and sends it. The session
  /// must survive while the system's picker covers the app.
  Future<void> _exchange(Future<void> Function() action) =>
      _background.during(() => _controller.exchange(() => attempt(action)));

  Future<void> upload() => _exchange(() async {
    // The one the user sees now. Another one may be there after the picker.
    final folder = _controller.folder;
    final document = await _documents?.pick();
    if (document == null) return;
    final isUploaded = await _controller.upload(
      document,
      folder: folder,
      confirmReplace: _confirmReplace,
    );
    if (isUploaded) {
      _messenger.showMessage(_l10n.filesUploaded(safeFileName(document.name)));
    }
  });

  Future<bool> _confirmReplace(String name) async =>
      _context.mounted &&
      await confirmAction(
        _context,
        icon: Icons.warning_rounded,
        title: _l10n.filesReplaceTitle(name),
        body: _l10n.filesReplaceBody,
        cancelLabel: _l10n.actionCancel,
        confirmLabel: _l10n.filesReplace,
      );

  Future<void> _download(RemoteFile file) => _exchange(() async {
    final document = await _documents?.create(safeFileName(file.name));
    if (document == null) return;
    await _controller.download(file, document);
    _messenger.showMessage(_l10n.filesDownloaded(visibleName(file.name)));
  });

  Future<void> createFolder() async {
    final folder = _controller.folder;
    final name = await askForName(
      _context,
      icon: Icons.create_new_folder_rounded,
      title: _l10n.filesNewFolder,
      label: _l10n.filesName,
      cancelLabel: _l10n.actionCancel,
      confirmLabel: _l10n.filesCreate,
      isValid: isValidFileName,
    );
    if (name == null) return;
    await attempt(() => _controller.createFolder(folder, name));
  }

  Future<void> _rename(RemoteFile file) async {
    final name = await askForName(
      _context,
      icon: Icons.edit_rounded,
      title: _l10n.filesRenameTitle(visibleName(file.name)),
      label: _l10n.filesName,
      cancelLabel: _l10n.actionCancel,
      confirmLabel: _l10n.actionSave,
      isValid: (name) => isValidFileName(name) && name != file.name,
      name: file.name,
    );
    if (name != null) await attempt(() => _controller.rename(file, name));
  }

  Future<void> _delete(RemoteFile file) async {
    final isConfirmed = await confirmAction(
      _context,
      icon: Icons.delete_rounded,
      title: _l10n.filesDeleteTitle(visibleName(file.name)),
      body: _l10n.filesDeleteBody,
      cancelLabel: _l10n.actionCancel,
      confirmLabel: _l10n.actionDelete,
    );
    if (isConfirmed) await attempt(() => _controller.delete(file));
  }
}
