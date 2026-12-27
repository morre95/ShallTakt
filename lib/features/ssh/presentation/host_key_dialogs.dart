import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/host_key.dart';

/// First contact with a host. Figma: 09 Host key verification.
class UnknownHostKeyDialog extends StatelessWidget {
  const UnknownHostKeyDialog({required this.hostKey, super.key});

  final HostKey hostKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ShellTaktDialog(
      icon: Icons.shield_rounded,
      title: l10n.hostKeyTitle,
      body: l10n.hostKeyBody,
      content: Column(
        spacing: AppSpacing.s8,
        children: [
          _Detail(label: l10n.hostKeyHost, value: hostKey.host),
          _Detail(label: l10n.formPort, value: '${hostKey.port}'),
          FingerprintBox(hostKey: hostKey),
        ],
      ),
      secondary: ShellTaktButton(
        label: l10n.actionCancel,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context, false),
      ),
      primary: ShellTaktButton(
        label: l10n.hostKeyTrust,
        onPressed: () => Navigator.pop(context, true),
      ),
    );
  }
}

/// The host presents another key than before. Replacing it takes a second,
/// deliberate step. Figma: D1 Host key changed.
class ChangedHostKeyDialog extends StatefulWidget {
  const ChangedHostKeyDialog({required this.check, super.key});

  final ChangedHostKey check;

  @override
  State<ChangedHostKeyDialog> createState() => _ChangedHostKeyDialogState();
}

class _ChangedHostKeyDialogState extends State<ChangedHostKeyDialog> {
  bool _isReplacing = false;
  bool _hasCompared = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final check = widget.check;
    return ShellTaktDialog(
      icon: Icons.gpp_bad_rounded,
      tone: Tone.danger,
      title: _isReplacing
          ? l10n.hostKeyReplaceTitle
          : l10n.hostKeyChangedTitle,
      body: _isReplacing
          ? l10n.hostKeyReplaceBody
          : l10n.hostKeyChangedBody(check.current.host),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          _SectionLabel(l10n.hostKeyPrevious),
          FingerprintBox(hostKey: check.previous),
          _SectionLabel(l10n.hostKeyCurrent),
          FingerprintBox(hostKey: check.current, isSuspicious: true),
          if (_isReplacing)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _hasCompared,
              onChanged: (value) =>
                  setState(() => _hasCompared = value ?? false),
              title: Text(
                l10n.hostKeyReplaceCheck,
                style: AppTypography.label,
              ),
            ),
        ],
      ),
      secondary: ShellTaktButton(
        label: l10n.actionCancel,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context, false),
      ),
      primary: ShellTaktButton(
        label: _isReplacing
            ? l10n.hostKeyReplaceConfirm
            : l10n.hostKeyReplace,
        variant: ButtonVariant.danger,
        onPressed: switch ((_isReplacing, _hasCompared)) {
          (false, _) => () => setState(() => _isReplacing = true),
          (true, true) => () => Navigator.pop(context, true),
          (true, false) => null,
        },
      ),
    );
  }
}

/// Key type and fingerprint. Figma: Host Key Fingerprint.
class FingerprintBox extends StatelessWidget {
  const FingerprintBox({
    required this.hostKey,
    this.isSuspicious = false,
    super.key,
  });

  final HostKey hostKey;
  final bool isSuspicious;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.backgroundTerminal,
        borderRadius: AppRadius.medium,
        border: Border.all(
          color: isSuspicious ? colors.statusError : colors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              Icon(
                Icons.key_rounded,
                size: AppSizes.iconSmall,
                color: colors.accentSecondary,
              ),
              Text(
                describeKeyType(hostKey.type),
                style: AppTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          SelectableText(
            hostKey.fingerprint,
            style: AppTypography.terminalSmall,
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.label.copyWith(color: context.colors.textSecondary),
  );
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: AppSpacing.s12,
      children: [
        _SectionLabel(label),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.terminalSmall,
          ),
        ),
      ],
    ),
  );
}
