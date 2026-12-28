import 'package:flutter/material.dart';

import '../../../design_system/components/name_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/terminal_session.dart';

/// Lets the user give [session] another name, for as long as it is open.
Future<void> renameSession(
  BuildContext context,
  TerminalSession session,
) async {
  final l10n = AppLocalizations.of(context);
  final name = await askForName(
    context,
    icon: Icons.edit_rounded,
    title: l10n.sessionRenameTitle,
    body: l10n.sessionRenameBody,
    label: l10n.formName,
    cancelLabel: l10n.actionCancel,
    confirmLabel: l10n.actionSave,
    isValid: (name) => name.isNotEmpty,
    name: session.label,
    maxLength: 60,
    capitalization: TextCapitalization.sentences,
  );
  if (name != null) session.label = name;
}
