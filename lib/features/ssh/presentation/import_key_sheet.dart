import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_store.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/key_parser.dart';
import '../data/key_repository.dart';

/// Imports a private key from a file or from pasted text.
Future<void> showImportKeySheet(BuildContext context) => showShellTaktSheet(
  context,
  title: AppLocalizations.of(context).keysImport,
  builder: (_) => const _ImportKeyForm(),
);

class _ImportKeyForm extends ConsumerStatefulWidget {
  const _ImportKeyForm();

  @override
  ConsumerState<_ImportKeyForm> createState() => _ImportKeyFormState();
}

class _ImportKeyFormState extends ConsumerState<_ImportKeyForm> {
  final _name = TextEditingController();
  final _text = TextEditingController();
  final _passphrase = TextEditingController();
  bool _needsPassphrase = false;
  bool _savesPassphrase = false;
  bool _isWorking = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _chooseFile() async {
    final l10n = AppLocalizations.of(context);
    final file = await openFile();
    if (file == null) return;
    try {
      // Checked before reading, because any file can be chosen.
      if (await file.length() > maxPrivateKeyLength) {
        throw const KeyImportException(KeyImportError.tooLarge);
      }
      final text = utf8.decode(await file.readAsBytes());
      if (!mounted) return;
      setState(() {
        _error = null;
        _text.text = text;
        if (_name.text.isEmpty) _name.text = file.name;
      });
    } on KeyImportException catch (error) {
      _showError(_describe(l10n, error.error));
    } on FormatException {
      _showError(l10n.keysErrorInvalid);
    } on FileSystemException {
      _showError(l10n.errorGeneric);
    }
  }

  void _showError(String? message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _isWorking = true;
      _error = null;
    });
    try {
      await ref
          .read(keyRepositoryProvider)
          .import(
            name: _name.text,
            text: _text.text,
            passphrase: _passphrase.text,
            savePassphrase: _savesPassphrase,
          );
      navigator.pop();
    } on KeyImportException catch (error) {
      final isFirstQuestion =
          error.error == KeyImportError.passphrase && !_needsPassphrase;
      if (error.error == KeyImportError.passphrase) _needsPassphrase = true;
      _showError(isFirstQuestion ? null : _describe(l10n, error.error));
    } on SecureStoreException {
      _showError(l10n.errorSecureStorage);
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  static String _describe(AppLocalizations l10n, KeyImportError error) =>
      switch (error) {
        KeyImportError.invalid => l10n.keysErrorInvalid,
        KeyImportError.publicKey => l10n.keysErrorPublic,
        KeyImportError.tooLarge => l10n.keysErrorTooLarge,
        KeyImportError.duplicate => l10n.keysErrorDuplicate,
        KeyImportError.passphrase => l10n.passphraseRetry,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Text(
            l10n.keysImportBody,
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (_error != null) InlineBanner(message: _error!, tone: Tone.danger),
          ShellTaktButton(
            label: l10n.keysImportFile,
            icon: Icons.folder_open_rounded,
            variant: ButtonVariant.secondary,
            onPressed: _chooseFile,
          ),
          ShellTaktTextField(
            label: l10n.keysImportText,
            hint: l10n.keysImportPaste,
            controller: _text,
            isMonospace: true,
            minLines: 2,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            onChanged: (_) => setState(() {}),
          ),
          ShellTaktTextField(label: l10n.keysImportName, controller: _name),
          if (_needsPassphrase) ...[
            SecretField(
              label: l10n.keysImportPassphrase,
              helper: l10n.passphraseBody,
              controller: _passphrase,
              autofocus: true,
              showLabel: l10n.actionShowPassword,
              hideLabel: l10n.actionHidePassword,
            ),
            SettingsSwitchRow(
              label: l10n.keysImportSavePassphrase,
              value: _savesPassphrase,
              onChanged: (value) => setState(() => _savesPassphrase = value),
            ),
          ],
          ShellTaktButton(
            label: l10n.keysImport,
            isLoading: _isWorking,
            onPressed: _text.text.trim().isEmpty ? null : _import,
          ),
        ],
      ),
    );
  }
}
