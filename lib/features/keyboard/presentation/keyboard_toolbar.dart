import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/domain/app_settings.dart';
import '../application/keyboard_controller.dart';
import '../domain/toolbar_key.dart';
import 'key_names.dart';
import 'terminal_key.dart';

/// Rows of terminal keys above the system keyboard. Figma: Keyboard/Toolbar.
class KeyboardToolbar extends StatefulWidget {
  const KeyboardToolbar({
    required this.controller,
    required this.settings,
    required this.onKey,
    required this.onCtrlLetter,
    this.isSingleRow = false,
    super.key,
  });

  final KeyboardController controller;
  final KeyboardSettings settings;
  final ValueChanged<ToolbarKey> onKey;
  final ValueChanged<String> onCtrlLetter;

  /// Puts every key on one row that scrolls, for landscape.
  final bool isSingleRow;

  @override
  State<KeyboardToolbar> createState() => _KeyboardToolbarState();
}

class _KeyboardToolbarState extends State<KeyboardToolbar> {
  bool _isPanelOpen = false;

  KeyboardSettings get _settings => widget.settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isPanelOpen) ...[
            for (final row in KeyboardLayouts.symbolPanel) _row(row),
            _row(KeyboardLayouts.functionKeys),
          ],
          ..._rows(),
        ],
      ),
    ),
  );

  List<Widget> _rows() {
    final showsCtrlRow =
        _settings.ctrlShortcuts &&
        widget.controller.isActive(KeyModifier.ctrl);
    if (widget.isSingleRow) {
      return [
        if (showsCtrlRow) _ctrlRow(),
        _row([
          if (_settings.showRow1) ..._settings.row1,
          if (_settings.showRow2) ..._settings.row2,
          if (_settings.showExtra) ..._settings.extra,
        ], hasPanelKey: true),
      ];
    }
    return [
      if (_settings.showExtra && _settings.extra.isNotEmpty)
        _row(_settings.extra),
      if (_settings.showRow1 && _settings.row1.isNotEmpty)
        _row(_settings.row1),
      if (showsCtrlRow)
        _ctrlRow()
      else if (_settings.showRow2)
        _row(_settings.row2, hasPanelKey: true),
    ];
  }

  Widget _row(List<ToolbarKey> keys, {bool hasPanelKey = false}) => _KeyRow(
    children: [
      for (final key in keys) _key(key),
      if (hasPanelKey) _panelKey(),
    ],
  );

  /// Replaces row 2 while Ctrl is active, where the thumb already is.
  Widget _ctrlRow() => _KeyRow(
    children: [
      for (final letter in KeyboardLayouts.ctrlLetters)
        TerminalKey(
          key: ValueKey('ctrl-$letter'),
          label: letter,
          semanticLabel: AppLocalizations.of(context).keyWithControl(letter),
          onPressed: () {
            _vibrate();
            widget.onCtrlLetter(letter);
          },
        ),
    ],
  );

  Widget _key(ToolbarKey key) {
    final l10n = AppLocalizations.of(context);
    final modifier = key.modifier;
    final name = keyName(l10n, key);
    if (modifier == null) {
      return TerminalKey(
        key: ValueKey(key),
        label: key.label,
        semanticLabel: name,
        repeatInterval: key.repeats ? _settings.repeat.interval : null,
        onPressed: () {
          _vibrate();
          widget.onKey(key);
        },
      );
    }
    final latch = widget.controller.stateOf(modifier);
    return TerminalKey(
      key: ValueKey(key),
      label: key.label,
      semanticLabel: switch (latch) {
        LatchState.off => l10n.keyModifierOff(name),
        LatchState.once => l10n.keyModifierOnce(name),
        LatchState.locked => l10n.keyModifierLocked(name),
      },
      isModifier: true,
      latch: latch,
      onPressed: () {
        _vibrate();
        widget.controller.toggle(modifier);
      },
      onLongPress: _settings.longPressLocks
          ? () {
              _vibrate();
              widget.controller.lock(modifier);
            }
          : null,
    );
  }

  Widget _panelKey() {
    final l10n = AppLocalizations.of(context);
    return TerminalKey(
      key: const ValueKey('symbol-panel'),
      label: _isPanelOpen ? '×' : '…',
      semanticLabel: _isPanelOpen ? l10n.keyLess : l10n.keyMore,
      isModifier: true,
      onPressed: () => setState(() => _isPanelOpen = !_isPanelOpen),
    );
  }

  void _vibrate() {
    if (_settings.haptics) HapticFeedback.selectionClick();
  }
}

/// Shares the width between the keys, or scrolls when they would become too
/// narrow to hit.
class _KeyRow extends StatelessWidget {
  const _KeyRow({required this.children});

  static const double _gap = 5;
  static const double _minWidth = 32;
  static const double _scrollingWidth = 46;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gaps = _gap * max(0, children.length - 1);
      final fits =
          constraints.maxWidth >= children.length * _minWidth + gaps;
      if (fits) {
        return Row(
          spacing: _gap,
          children: [for (final child in children) Expanded(child: child)],
        );
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: _gap,
          children: [
            for (final child in children)
              SizedBox(width: _scrollingWidth, child: child),
          ],
        ),
      );
    },
  );
}
