import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/remote_files.dart';
import '../domain/file_names.dart';
import 'file_labels.dart';

/// One file or folder on the server. Figma: File Row.
class FileTile extends StatelessWidget {
  const FileTile({
    required this.file,
    required this.onTap,
    required this.onMore,
    super.key,
  });

  final RemoteFile file;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final name = visibleName(file.name);
    final details = file.details(l10n);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s4,
      ),
      horizontalTitleGap: AppSpacing.s16,
      leading: Icon(switch (file.kind) {
        RemoteFileKind.folder => Icons.folder_rounded,
        RemoteFileKind.file => Icons.insert_drive_file_rounded,
        RemoteFileKind.special => Icons.settings_input_component_rounded,
      }, color: file.isFolder ? colors.accentPrimary : colors.textSecondary),
      title: Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body,
      ),
      subtitle: details.isEmpty
          ? null
          : Text(
              details,
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
      trailing: ShellTaktIconButton(
        icon: Icons.more_vert_rounded,
        label: l10n.filesMore(name),
        onPressed: onMore,
      ),
    );
  }
}
