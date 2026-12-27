import 'package:flutter/material.dart';

import '../../../core/storage/app_database.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../terminal/domain/terminal_text.dart';
import '../domain/connection_interactor.dart';

/// Asks for the account password. Figma: 08 Authentication prompt.
class PasswordDialog extends StatelessWidget {
  const PasswordDialog({
    required this.profile,
    required this.isRetry,
    super.key,
  });

  final ConnectionProfile profile;
  final bool isRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SecretDialog(
      title: l10n.authTitle(profile.name),
      body: l10n.authBody(profile.userAtHost),
      error: isRetry ? l10n.authRetry : null,
      fieldLabel: l10n.formPassword,
      confirmLabel: l10n.connectionActionConnect,
      canRemember: profile.isSaved,
    );
  }
}

/// Asks for the passphrase of an encrypted key.
class PassphraseDialog extends StatelessWidget {
  const PassphraseDialog({
    required this.sshKey,
    required this.isRetry,
    super.key,
  });

  final SshKey sshKey;
  final bool isRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SecretDialog(
      title: l10n.passphraseTitle(sshKey.name),
      body: l10n.passphraseBody,
      error: isRetry ? l10n.passphraseRetry : null,
      fieldLabel: l10n.passphraseLabel,
      confirmLabel: l10n.passphraseUnlock,
      canRemember: true,
    );
  }
}

class _SecretDialog extends StatefulWidget {
  const _SecretDialog({
    required this.title,
    required this.body,
    required this.error,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.canRemember,
  });

  final String title;
  final String body;
  final String? error;
  final String fieldLabel;
  final String confirmLabel;
  final bool canRemember;

  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<_SecretDialog> {
  final _controller = TextEditingController();
  bool _shouldRemember = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isEmpty) return;
    Navigator.pop(
      context,
      SecretAnswer(_controller.text, remember: _shouldRemember),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ShellTaktDialog(
      icon: Icons.lock_rounded,
      title: widget.title,
      body: widget.body,
      content: Column(
        spacing: AppSpacing.s8,
        children: [
          if (widget.error != null)
            InlineBanner(message: widget.error!, tone: Tone.danger),
          SecretField(
            label: widget.fieldLabel,
            controller: _controller,
            showLabel: l10n.actionShowPassword,
            hideLabel: l10n.actionHidePassword,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.canRemember)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _shouldRemember,
              onChanged: (value) =>
                  setState(() => _shouldRemember = value ?? false),
              title: Text(l10n.authRemember, style: AppTypography.label),
            ),
        ],
      ),
      secondary: ShellTaktButton(
        label: l10n.actionCancel,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context),
      ),
      primary: ShellTaktButton(
        label: widget.confirmLabel,
        onPressed: _controller.text.isEmpty ? null : _submit,
      ),
    );
  }
}

/// Shows questions the server asks, such as a one-time code.
class ChallengeDialog extends StatefulWidget {
  const ChallengeDialog({
    required this.profile,
    required this.challenge,
    super.key,
  });

  final ConnectionProfile profile;
  final AuthChallenge challenge;

  @override
  State<ChallengeDialog> createState() => _ChallengeDialogState();
}

class _ChallengeDialogState extends State<ChallengeDialog> {
  late final _controllers = [
    for (final _ in widget.challenge.prompts) TextEditingController(),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() =>
      Navigator.pop(context, [for (final c in _controllers) c.text]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final challenge = widget.challenge;
    // The text is chosen by the server, so control characters are removed.
    final instruction = stripControlCharacters(challenge.instruction).trim();
    return ShellTaktDialog(
      icon: Icons.password_rounded,
      title: l10n.authTitle(widget.profile.name),
      body: l10n.authChallengeBody(widget.profile.userAtHost),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          if (instruction.isNotEmpty) CodeBox(instruction),
          for (final (index, prompt) in challenge.prompts.indexed)
            _field(l10n, index, prompt),
        ],
      ),
      secondary: ShellTaktButton(
        label: l10n.actionCancel,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context),
      ),
      primary: ShellTaktButton(
        label: l10n.connectionActionConnect,
        onPressed: _submit,
      ),
    );
  }

  Widget _field(AppLocalizations l10n, int index, ChallengePrompt prompt) {
    final label = stripControlCharacters(prompt.text).trim();
    final isLast = index == _controllers.length - 1;
    final action = isLast ? TextInputAction.done : TextInputAction.next;
    void onSubmitted(String _) {
      if (isLast) _submit();
    }

    return prompt.echo
        ? ShellTaktTextField(
            label: label,
            controller: _controllers[index],
            autofocus: index == 0,
            textInputAction: action,
            onSubmitted: onSubmitted,
          )
        : SecretField(
            label: label,
            controller: _controllers[index],
            showLabel: l10n.actionShowPassword,
            hideLabel: l10n.actionHidePassword,
            autofocus: index == 0,
            textInputAction: action,
            onSubmitted: onSubmitted,
          );
  }
}
