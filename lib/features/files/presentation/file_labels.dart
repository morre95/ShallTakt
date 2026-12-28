import '../../../core/utils/size_format.dart';
import '../../../core/utils/time_format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/remote_files.dart';

extension FilesErrorLabel on FilesError {
  String label(AppLocalizations l10n) => switch (this) {
    FilesError.notFound => l10n.filesErrorNotFound,
    FilesError.denied => l10n.filesErrorDenied,
    FilesError.exists => l10n.filesErrorExists,
    FilesError.notEmpty => l10n.filesErrorNotEmpty,
    FilesError.unreadableName => l10n.filesErrorUnreadableName,
    FilesError.unsupported => l10n.filesErrorUnsupported,
    FilesError.disconnected => l10n.filesErrorDisconnected,
    FilesError.cancelled => l10n.filesErrorCancelled,
    FilesError.incomplete => l10n.filesErrorIncomplete,
    FilesError.phone => l10n.filesErrorPhone,
    FilesError.other => l10n.filesErrorOther,
  };
}

extension RemoteFileLabels on RemoteFile {
  /// "2.1 kB, yesterday 21:14"
  String details(AppLocalizations l10n) => [
    if (size != null) formatSize(l10n, size!),
    if (modified != null) formatRelativeDay(l10n, modified!),
  ].join(', ');
}
