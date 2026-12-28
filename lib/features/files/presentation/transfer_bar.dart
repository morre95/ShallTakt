import 'package:flutter/material.dart';

import '../../../core/utils/size_format.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/files_controller.dart';
import '../domain/file_names.dart';

/// A file on its way to or from the server. Figma: Transfer Bar.
class TransferBar extends StatelessWidget {
  const TransferBar({
    required this.transfer,
    required this.onCancel,
    super.key,
  });

  final Transfer transfer;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = visibleName(transfer.name);
    final title = transfer.isUpload
        ? l10n.filesUploading(name)
        : l10n.filesDownloading(name);
    final done = formatSize(l10n, transfer.bytes);
    return ShellTaktCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s4,
        AppSpacing.s12,
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label,
                ),
                LinearProgressIndicator(
                  value: transfer.progress,
                  minHeight: AppSpacing.s4,
                  borderRadius: AppRadius.pill,
                ),
                Text(
                  switch (transfer.total) {
                    null => done,
                    final total => l10n.filesProgress(
                      done,
                      formatSize(l10n, total),
                    ),
                  },
                  style: AppTypography.caption.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ShellTaktIconButton(
            icon: Icons.close_rounded,
            label: l10n.filesCancelTransfer,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
