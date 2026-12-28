import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/close_route.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/storage/tables.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/presentation/session_labels.dart';
import '../../settings/application/settings_controller.dart';
import '../../ssh/data/credential_store.dart';
import '../../ssh/domain/connection_failure.dart';
import '../../ssh/domain/shell_transport.dart';
import '../application/connection_tester.dart';
import '../data/connection_repository.dart';
import '../domain/address_parser.dart';
import '../domain/connection_profile_x.dart';
import 'connection_form_sections.dart';

/// Loads the connection to edit, or starts a new one from the defaults.
class ConnectionFormScreen extends ConsumerWidget {
  const ConnectionFormScreen({this.connectionId, super.key});

  final String? connectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = connectionId;
    if (id == null) {
      return _ConnectionForm(
        initial: newConnectionProfile(ref.read(settingsProvider).connection),
        isNew: true,
        hasSavedPassword: false,
      );
    }
    return switch (ref.watch(_editedConnectionProvider(id))) {
      AsyncData(value: (final profile?, final hasPassword)) => _ConnectionForm(
        initial: profile,
        isNew: false,
        hasSavedPassword: hasPassword,
      ),
      AsyncData() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppLocalizations.of(context).pageNotFound)),
      ),
      _ => const Scaffold(body: LoadingView()),
    };
  }
}

/// The connection and whether a password is stored for it. The password itself
/// is never loaded into the form.
final _editedConnectionProvider = FutureProvider.autoDispose
    .family<(ConnectionProfile?, bool), String>((ref, id) async {
      final profile = await ref.watch(connectionRepositoryProvider).find(id);
      try {
        final password = await ref.watch(credentialStoreProvider).password(id);
        return (profile, password != null);
      } on SecureStoreException {
        return (profile, false);
      }
    });

/// Figma: 05 New connection and 06 Edit connection.
class _ConnectionForm extends ConsumerStatefulWidget {
  const _ConnectionForm({
    required this.initial,
    required this.isNew,
    required this.hasSavedPassword,
  });

  final ConnectionProfile initial;
  final bool isNew;
  final bool hasSavedPassword;

  @override
  ConsumerState<_ConnectionForm> createState() => _ConnectionFormState();
}

class _ConnectionFormState extends ConsumerState<_ConnectionForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _host = TextEditingController(text: widget.initial.host);
  late final _port = TextEditingController(text: '${widget.initial.port}');
  late final _username = TextEditingController(text: widget.initial.username);
  final _password = TextEditingController();

  /// Everything that is not a text field.
  late ConnectionProfile _draft = widget.initial;
  late bool _savesPassword = widget.hasSavedPassword;
  bool _isSaving = false;
  CancelSignal? _test;
  ({String message, Tone tone})? _testResult;

  List<TextEditingController> get _controllers => [
    _name,
    _host,
    _port,
    _username,
    _password,
  ];

  @override
  void dispose() {
    _test?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  ConnectionProfile get _profile {
    final host = cleanHost(_host.text);
    final name = _name.text.trim();
    return _draft.copyWith(
      name: name.isEmpty ? host : name,
      host: host,
      port: parsePort(_port.text) ?? _draft.port,
      username: _username.text.trim(),
    );
  }

  bool get _isChanged =>
      _password.text.isNotEmpty ||
      _savesPassword != widget.hasSavedPassword ||
      _name.text != widget.initial.name ||
      _host.text != widget.initial.host ||
      _port.text != '${widget.initial.port}' ||
      _username.text != widget.initial.username ||
      _draft != widget.initial;

  Future<void> _save() async {
    if (_isSaving || !_form.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context);
    final profile = _profile;
    var isSaved = false;
    try {
      await ref.read(connectionRepositoryProvider).save(profile);
      await _storePassword(profile.id);
      isSaved = true;
    } on SecureStoreException {
      if (mounted) showMessage(context, l10n.errorSecureStorage);
    } finally {
      if (!isSaved && mounted) setState(() => _isSaving = false);
    }
    if (isSaved && mounted) context.closeRoute();
  }

  Future<void> _storePassword(String id) async {
    final credentials = ref.read(credentialStoreProvider);
    final usesPassword = _draft.authMethod == AuthMethod.password;
    if (!usesPassword || !_savesPassword) {
      if (widget.hasSavedPassword) await credentials.deletePassword(id);
    } else if (_password.text.isNotEmpty) {
      await credentials.savePassword(id, _password.text);
    }
  }

  Future<void> _runTest() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final profile = _profile;
    final cancel = CancelSignal();
    setState(() {
      _test = cancel;
      _testResult = null;
    });
    ({String message, Tone tone}) result;
    try {
      final time = await ref
          .read(connectionTesterProvider)
          .test(
            profile,
            cancel: cancel,
            password: _password.text.isEmpty ? null : _password.text,
          );
      result = (message: l10n.formTestOk(time.inMilliseconds), tone: Tone.info);
    } on ConnectionFailure catch (failure) {
      result = (
        message: describeFailure(l10n, failure, profile),
        tone: Tone.danger,
      );
    }
    if (!mounted) return;
    setState(() {
      _test = null;
      _testResult = result;
    });
  }

  Future<void> _confirmLeaving() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final shouldLeave = await confirmAction(
      context,
      icon: Icons.edit_off_rounded,
      title: l10n.formUnsavedTitle,
      body: l10n.formUnsavedBody,
      cancelLabel: l10n.formUnsavedKeep,
      confirmLabel: l10n.formUnsavedDiscard,
    );
    if (shouldLeave) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop || _isSaving) return;
      _isChanged ? _confirmLeaving() : Navigator.pop(context);
    },
    child: _buildScaffold(context),
  );

  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTesting = _test != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? l10n.formNewTitle : l10n.formEditTitle),
      ),
      bottomNavigationBar: FormActions(
        secondary: ShellTaktButton(
          label: isTesting ? l10n.formTesting : l10n.formTest,
          variant: ButtonVariant.secondary,
          isLoading: isTesting,
          onPressed: _runTest,
        ),
        primary: ShellTaktButton(
          label: l10n.actionSave,
          onPressed: _save,
          isLoading: _isSaving,
        ),
      ),
      body: Form(
        key: _form,
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              if (_testResult case final result?) ...[
                InlineBanner(message: result.message, tone: result.tone),
                const SizedBox(height: AppSpacing.s16),
              ],
              _buildServer(l10n),
              const SizedBox(height: AppSpacing.s16),
              AuthenticationSection(
                profile: _draft,
                password: _password,
                hasSavedPassword: widget.hasSavedPassword,
                savesPassword: _savesPassword,
                onSavesPasswordChanged: (value) =>
                    setState(() => _savesPassword = value),
                onMethodChanged: (method) => setState(
                  () => _draft = _draft.copyWith(authMethod: method),
                ),
                onKeyChanged: (id) =>
                    setState(() => _draft = _draft.copyWith(keyId: Value(id))),
              ),
              const SizedBox(height: AppSpacing.s16),
              ColorPickerRow(
                selected: _draft.colorIndex,
                onChanged: (index) =>
                    setState(() => _draft = _draft.copyWith(colorIndex: index)),
              ),
              const SizedBox(height: AppSpacing.s16),
              AdvancedSection(
                profile: _draft,
                onChanged: (profile) => setState(() => _draft = profile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServer(AppLocalizations l10n) => Column(
    spacing: AppSpacing.s16,
    children: [
      ShellTaktTextField(
        label: l10n.formName,
        hint: l10n.formNameHint,
        controller: _name,
        capitalization: TextCapitalization.sentences,
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            flex: 3,
            child: ShellTaktTextField(
              label: l10n.formHost,
              controller: _host,
              keyboardType: TextInputType.url,
              validator: (value) => isValidHost(cleanHost(value ?? ''))
                  ? null
                  : l10n.validationHost,
            ),
          ),
          Expanded(
            child: ShellTaktTextField(
              label: l10n.formPort,
              controller: _port,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) =>
                  parsePort(value ?? '') == null ? l10n.validationPort : null,
            ),
          ),
        ],
      ),
      ShellTaktTextField(
        label: l10n.formUsername,
        controller: _username,
        validator: (value) {
          final username = (value ?? '').trim();
          if (username.isEmpty) return l10n.validationRequired;
          return isValidUsername(username) ? null : l10n.validationUsername;
        },
      ),
    ],
  );
}
