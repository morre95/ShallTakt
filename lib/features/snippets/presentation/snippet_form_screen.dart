import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/close_route.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/utils/id_generator.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/data/connection_repository.dart';
import '../../terminal/domain/terminal_text.dart';
import '../data/snippet_repository.dart';

/// Loads the snippet to edit, or starts a new one from [initialCommand].
class SnippetFormScreen extends ConsumerWidget {
  const SnippetFormScreen({this.snippetId, this.initialCommand, super.key});

  final String? snippetId;
  final String? initialCommand;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (snippetId == null) {
      final now = DateTime.now();
      return _SnippetForm(
        isNew: true,
        initial: Snippet(
          id: generateId(),
          name: '',
          description: '',
          command: initialCommand ?? '',
          category: '',
          isFavorite: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final snippets = ref.watch(snippetsProvider).value;
    if (snippets == null) return const Scaffold(body: LoadingView());
    final snippet = snippets.where((s) => s.id == snippetId).firstOrNull;
    return snippet == null
        ? Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context).pageNotFound),
            ),
          )
        : _SnippetForm(initial: snippet, isNew: false);
  }
}

/// Figma: 30 Save snippet.
class _SnippetForm extends ConsumerStatefulWidget {
  const _SnippetForm({required this.initial, required this.isNew});

  final Snippet initial;
  final bool isNew;

  @override
  ConsumerState<_SnippetForm> createState() => _SnippetFormState();
}

class _SnippetFormState extends ConsumerState<_SnippetForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _description = TextEditingController(
    text: widget.initial.description,
  );
  late final _command = TextEditingController(text: widget.initial.command);
  late final _category = TextEditingController(text: widget.initial.category);
  late String? _connectionId = widget.initial.connectionId;
  late bool _isFavorite = widget.initial.isFavorite;
  bool _isSaving = false;

  @override
  void dispose() {
    for (final controller in [_name, _description, _command, _category]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_form.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(snippetRepositoryProvider)
          .save(
            widget.initial.copyWith(
              name: _name.text.trim(),
              description: _description.text.trim(),
              command: _command.text,
              category: _category.text.trim(),
              connectionId: Value(_connectionId),
              isFavorite: _isFavorite,
            ),
          );
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
      rethrow;
    }
    if (mounted) context.closeRoute();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.validationRequired : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? l10n.snippetFormNew : l10n.snippetFormEdit),
      ),
      bottomNavigationBar: FormActions(
        secondary: ShellTaktButton(
          label: l10n.actionCancel,
          variant: ButtonVariant.secondary,
          onPressed: () => Navigator.pop(context),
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
              ShellTaktTextField(
                label: l10n.snippetName,
                controller: _name,
                validator: required,
                autofocus: widget.isNew,
                capitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.s16),
              ShellTaktTextField(
                label: l10n.snippetDescription,
                controller: _description,
                capitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.s16),
              ShellTaktTextField(
                label: l10n.snippetCommand,
                controller: _command,
                validator: required,
                isMonospace: true,
                minLines: 2,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                onChanged: (_) => setState(() {}),
              ),
              if (looksLikeSecret(_command.text)) ...[
                const SizedBox(height: AppSpacing.s8),
                InlineBanner(
                  tone: Tone.warning,
                  message: l10n.snippetSecretWarning,
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              ShellTaktTextField(
                label: l10n.snippetCategory,
                controller: _category,
                capitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.s16),
              SettingsGroup(
                children: [_buildServerRow(l10n), _buildFavorite()],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavorite() => SettingsSwitchRow(
    icon: Icons.star_rounded,
    label: AppLocalizations.of(context).snippetFavorite,
    value: _isFavorite,
    onChanged: (value) => setState(() => _isFavorite = value),
  );

  Widget _buildServerRow(AppLocalizations l10n) {
    final names = {
      for (final connection
          in ref.watch(connectionsProvider).value ??
              const <ConnectionProfile>[])
        connection.id: connection.name,
    };
    // An empty string stands for every server, because null means that the
    // sheet was dismissed.
    String labelOf(String id) => names[id] ?? l10n.snippetsAllServers;
    return SettingsRow(
      icon: Icons.dns_rounded,
      label: l10n.snippetServer,
      value: labelOf(_connectionId ?? ''),
      onTap: () async {
        final id = await pickOption(
          context,
          title: l10n.snippetServer,
          options: ['', ...names.keys],
          selected: _connectionId ?? '',
          labelOf: labelOf,
        );
        if (id != null) {
          setState(() => _connectionId = id.isEmpty ? null : id);
        }
      },
    );
  }
}
