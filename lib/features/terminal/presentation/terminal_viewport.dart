import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xterm/xterm.dart';

import '../../../design_system/components/dialogs.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import 'terminal_cursor.dart';
import 'terminal_gestures.dart';
import 'terminal_interaction.dart';
import 'terminal_overlay.dart';
import 'terminal_style.dart';

/// The terminal itself: text, cursor, selection and touch. Figma: Terminal.
class TerminalViewport extends ConsumerStatefulWidget {
  const TerminalViewport({
    required this.interaction,
    required this.isInputActive,
    required this.composing,
    required this.onTap,
    required this.onSendToEditor,
    super.key,
  });

  final TerminalInteraction interaction;

  /// Whether typing goes straight to the terminal.
  final bool isInputActive;
  final ValueNotifier<String> composing;
  final VoidCallback onTap;
  final ValueChanged<String> onSendToEditor;

  @override
  ConsumerState<TerminalViewport> createState() => _TerminalViewportState();
}

class _TerminalViewportState extends ConsumerState<TerminalViewport> {
  /// xterm needs a node of its own; it never receives focus.
  final _unusedFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  late TerminalStyle _style;
  AppearanceSettings? _styledFor;
  double? _zoomedSize;
  double _zoomStartSize = 0;
  bool _isMenuVisible = false;

  TerminalInteraction get _interaction => widget.interaction;

  @override
  void dispose() {
    _unusedFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = ref.watch(terminalThemeProvider);
    _updateStyle(settings.appearance);
    return ColoredBox(
      color: theme.background,
      child: TerminalGestures(
        interaction: _interaction,
        onTap: widget.onTap,
        onSelected: _onSelected,
        onZoomStart: settings.terminal.pinchZoom ? _onZoomStart : null,
        onZoom: settings.terminal.pinchZoom ? _onZoom : null,
        onZoomEnd: settings.terminal.pinchZoom ? _onZoomEnd : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // xterm paints rows that are only partly visible in full.
              ClipRect(child: _buildTerminal(theme)),
              ClipRect(
                child: IgnorePointer(
                  child: TerminalCursor(
                    interaction: _interaction,
                    style: _style,
                    shape: settings.appearance.cursorShape,
                    isActive: widget.isInputActive,
                    shouldBlink: settings.appearance.cursorBlink,
                    composing: widget.composing,
                  ),
                ),
              ),
              TerminalOverlay(
                interaction: _interaction,
                actions: _buildActions(),
                isMenuVisible: _isMenuVisible,
                onMenuVisibilityChanged: (isVisible) =>
                    setState(() => _isMenuVisible = isVisible),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTerminal(TerminalTheme theme) => IgnorePointer(
    child: ExcludeSemantics(
      child: ExcludeFocus(
        // xterm adds the system insets to its own layout.
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          removeLeft: true,
          removeRight: true,
          child: TerminalView(
            _interaction.session.terminal,
            key: _interaction.viewKey,
            controller: _interaction.session.selection,
            scrollController: _interaction.scroll,
            focusNode: _unusedFocus,
            theme: theme,
            textStyle: _style,
            // The size is a setting of its own and can be pinched.
            textScaler: TextScaler.noScaling,
            readOnly: true,
            hardwareKeyboardOnly: true,
          ),
        ),
      ),
    ),
  );

  /// Keeps the same instance while nothing changed, because xterm drops its
  /// glyph cache for a new one.
  void _updateStyle(AppearanceSettings appearance) {
    final size = _zoomedSize ?? appearance.fontSize;
    final isCurrent =
        _styledFor?.font == appearance.font &&
        _styledFor?.lineHeight == appearance.lineHeight &&
        _style.fontSize == size;
    if (isCurrent) return;
    _style = terminalStyleFor(appearance, size);
    _styledFor = appearance;
  }

  void _onZoomStart() =>
      _zoomStartSize = ref.read(settingsProvider).appearance.fontSize;

  void _onZoom(double scale) {
    final size = (_zoomStartSize * scale).clamp(
      AppearanceSettings.minFontSize,
      AppearanceSettings.maxFontSize,
    );
    // Half steps, so the server is not told about every pixel of movement.
    final stepped = (size * 2).round() / 2;
    if (stepped != _zoomedSize) setState(() => _zoomedSize = stepped);
  }

  void _onZoomEnd() {
    final size = _zoomedSize;
    if (size == null) return;
    _zoomedSize = null;
    ref
        .read(settingsProvider.notifier)
        .updateAppearance((s) => s.copyWith(fontSize: size));
  }

  void _onSelected() {
    if (ref.read(settingsProvider).terminal.copyOnSelect) {
      _copy(keepSelection: true);
    }
    setState(() => _isMenuVisible = true);
  }

  List<SelectionAction> _buildActions() {
    final l10n = AppLocalizations.of(context);
    return [
      (icon: Icons.copy_rounded, label: l10n.actionCopy, onTap: _copy),
      (
        icon: Icons.wrap_text_rounded,
        label: l10n.selectionCopyLine,
        onTap: _interaction.selectWholeLines,
      ),
      (
        icon: Icons.select_all_rounded,
        label: l10n.actionSelectAll,
        onTap: _interaction.selectAll,
      ),
      (
        icon: Icons.edit_note_rounded,
        label: l10n.selectionToEditor,
        onTap: _sendToEditor,
      ),
    ];
  }

  void _copy({bool keepSelection = false}) {
    copySelection(context, _interaction);
    if (!keepSelection) _interaction.clearSelection();
  }

  void _sendToEditor() {
    final text = _interaction.selectedText;
    _interaction.clearSelection();
    widget.onSendToEditor(text);
  }
}

/// Copies the selected terminal text and tells the user how much.
void copySelection(BuildContext context, TerminalInteraction interaction) {
  final text = interaction.selectedText;
  if (text.isEmpty) return;
  Clipboard.setData(ClipboardData(text: text)).ignore();
  showMessage(
    context,
    AppLocalizations.of(context).selectionCopied(text.characters.length),
  );
}
