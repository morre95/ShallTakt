import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/tables.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../history/data/command_history.dart';
import '../../keyboard/domain/toolbar_key.dart';
import '../../sessions/application/terminal_session.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/terminal_text.dart';
import 'paste_review_sheet.dart';

/// What the controls around a terminal do. Shared by the terminal screen and
/// the fullscreen editor.
class TerminalActions {
  const TerminalActions(this._ref, this.session, {this.onInput});

  final WidgetRef _ref;
  final TerminalSession session;

  /// Called when something was sent to the shell.
  final VoidCallback? onInput;

  bool get _isEditing => session.mode == InputMode.editor;

  // Toolbar keys

  void pressKey(ToolbarKey key) {
    final hasModifier = session.keyboard.hasActiveModifier;
    if (_isEditing && !hasModifier && _pressInEditor(key)) return;
    if (key.kind == ToolbarKeyKind.symbol) {
      session.typeText(key.label);
    } else {
      session.pressSpecial(key.special!);
    }
    onInput?.call();
  }

  void pressCtrlLetter(String letter) {
    session.pressControl(letter);
    onInput?.call();
  }

  /// Handles keys that edit the draft. False for keys that belong to the
  /// terminal in both modes, such as Esc.
  bool _pressInEditor(ToolbarKey key) {
    final editor = session.editor;
    if (key.kind == ToolbarKeyKind.symbol) {
      editor.insert(key.label);
      return true;
    }
    // With nothing to edit, the arrows are more useful in the open program.
    if (editor.isEmpty && session.isFullScreenProgram) return false;
    switch (key.special!) {
      case SpecialKey.arrowLeft:
        editor.moveHorizontally(forward: false);
      case SpecialKey.arrowRight:
        editor.moveHorizontally(forward: true);
      case SpecialKey.arrowUp:
        if (!editor.moveVertically(down: false)) _browseHistory(older: true);
      case SpecialKey.arrowDown:
        if (!editor.moveVertically(down: true)) _browseHistory(older: false);
      case SpecialKey.home:
        editor.moveToLineEdge(end: false);
      case SpecialKey.end:
        editor.moveToLineEdge(end: true);
      case SpecialKey.delete:
        editor.deleteForward();
      case SpecialKey.tab:
        unawaited(complete());
      default:
        return false;
    }
    return true;
  }

  /// Tab in the editor. What answers a password prompt is left alone.
  Future<void> complete() async {
    if (session.isAtPasswordPrompt) return;
    await session.completer.complete(_history);
  }

  Future<void> _browseHistory({required bool older}) async =>
      session.editor.browseHistory(await _history(), older: older);

  /// Earlier commands on this connection, newest first.
  Future<List<String>> _history() async {
    final profile = session.profile;
    final items = await _ref
        .read(commandHistoryProvider(profile.isSaved))
        .watch(profile.id)
        .first;
    return [for (final item in items) item.command];
  }

  /// Text typed in the editor while Ctrl or Alt is armed goes to the shell.
  bool interceptCharacter(String character) {
    if (!session.keyboard.hasActiveModifier) return false;
    session.typeText(character);
    onInput?.call();
    return true;
  }

  // Running

  Future<void> run(BuildContext context) async {
    if (session.editor.isEmpty) return;
    if (session.isConnected && session.mayCompleteTabs) {
      final keepsTabs = await _askAboutTabs(context);
      if (keepsTabs == null || !context.mounted) return;
      if (!keepsTabs) session.editor.replaceTabs();
    }
    if (session.runDraft()) {
      onInput?.call();
    } else {
      showMessage(context, AppLocalizations.of(context).editorRunDisconnected);
    }
  }

  /// Null when the user backs out.
  Future<bool?> _askAboutTabs(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => ShellTaktDialog(
        icon: Icons.keyboard_tab_rounded,
        title: l10n.editorTabsTitle,
        body: l10n.editorTabsBody,
        secondary: ShellTaktButton(
          label: l10n.editorTabsKeep,
          variant: ButtonVariant.secondary,
          onPressed: () => Navigator.pop(context, true),
        ),
        primary: ShellTaktButton(
          label: l10n.editorTabsReplace,
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
    );
  }

  // Clipboard. It is only read when the user asks to paste.

  Future<void> paste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return;
    final text = data?.text ?? '';
    if (text.isEmpty) {
      showMessage(context, AppLocalizations.of(context).clipboardEmpty);
    } else if (_isEditing) {
      session.editor.insert(stripControlCharacters(text));
    } else {
      await pasteDirectly(context, text);
    }
  }

  /// Sends [text] to the shell, after a review when it could run something or
  /// when the user wants to see every paste.
  Future<void> pasteDirectly(BuildContext context, String text) async {
    final analysis = PasteAnalysis.of(text);
    final review = _ref.read(settingsProvider).terminal.pasteReview;
    if (!analysis.needsReview && review != PasteReview.always) {
      session.paste(analysis.text);
      onInput?.call();
      return;
    }
    final decision = await reviewPaste(
      context,
      analysis,
      isBracketed: session.terminal.bracketedPasteMode,
    );
    switch (decision) {
      case PasteIntoEditor(:final text):
        session
          ..mode = InputMode.editor
          ..editor.insert(text);
      case PasteDirectly(:final text):
        session.paste(text);
        onInput?.call();
      case null:
    }
  }
}

/// Puts [text] in the draft of [session]. Asks first when there already is
/// one. Never runs anything.
Future<void> insertIntoEditor(
  BuildContext context,
  TerminalSession session,
  String text,
) async {
  session.mode = InputMode.editor;
  if (session.editor.isEmpty) {
    session.editor.replaceAll(text);
    return;
  }
  final l10n = AppLocalizations.of(context);
  final shouldReplace = await showDialog<bool>(
    context: context,
    builder: (context) => ShellTaktDialog(
      icon: Icons.edit_note_rounded,
      title: l10n.editorDraftReplaceTitle,
      body: l10n.editorDraftReplaceBody,
      secondary: ShellTaktButton(
        label: l10n.editorDraftReplace,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context, true),
      ),
      primary: ShellTaktButton(
        label: l10n.editorDraftAppend,
        onPressed: () => Navigator.pop(context, false),
      ),
    ),
  );
  if (shouldReplace == null) return;
  shouldReplace ? session.editor.replaceAll(text) : session.editor.insert(text);
}
