import 'package:flutter/material.dart';

import '../../../core/utils/size_format.dart';
import '../../../core/utils/time_format.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/remote_files.dart';
import '../domain/file_names.dart';

enum FileAction { download, rename, delete }

/// What is known about [file], and what can be done with it. Figma: 49 File
/// details.
Future<FileAction?> showFileDetails(
  BuildContext context,
  RemoteFile file, {
  required bool canDownload,
}) => showShellTaktSheet<FileAction>(
  context,
  title: visibleName(file.name),
  builder: (_) => _FileDetails(file: file, canDownload: canDownload),
);

class _FileDetails extends StatelessWidget {
  const _FileDetails({required this.file, required this.canDownload});

  final RemoteFile file;
  final bool canDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file.size case final size?)
          _Fact(label: l10n.filesSize, value: formatSize(l10n, size)),
        if (file.modified case final modified?)
          _Fact(
            label: l10n.filesModified,
            value: formatRelativeDay(l10n, modified),
          ),
        if (file.permissions case final permissions?)
          _Fact(
            label: l10n.filesPermissions,
            value: formatPermissions(permissions),
            isMonospace: true,
          ),
        const SizedBox(height: AppSpacing.s8),
        // Reading a device or a pipe may never end.
        if (canDownload && file.kind == RemoteFileKind.file)
          _ActionRow(
            action: FileAction.download,
            icon: Icons.download_rounded,
            label: l10n.filesDownload,
          ),
        _ActionRow(
          action: FileAction.rename,
          icon: Icons.edit_rounded,
          label: l10n.actionRename,
        ),
        _ActionRow(
          action: FileAction.delete,
          icon: Icons.delete_rounded,
          label: l10n.actionDelete,
          color: context.colors.statusError,
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    this.isMonospace = false,
  });

  final String label;
  final String value;
  final bool isMonospace;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s4,
      ),
      // Wraps when large text leaves no room beside the label.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.s16,
        children: [
          Text(
            label,
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          Text(
            value,
            style: isMonospace
                ? AppTypography.commandEditor
                : AppTypography.body,
          ),
        ],
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.action,
    required this.icon,
    required this.label,
    this.color,
  });

  final FileAction action;
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? context.colors.textSecondary),
    title: Text(label, style: AppTypography.body.copyWith(color: color)),
    onTap: () => Navigator.pop(context, action),
  );
}
