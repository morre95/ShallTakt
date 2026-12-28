import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:xterm/xterm.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'terminal_cursor.dart';
import 'terminal_interaction.dart';
import 'terminal_semantics.dart';

/// An entry in the menu above a selection.
typedef SelectionAction = ({IconData icon, String label, VoidCallback onTap});

/// Everything that floats above the terminal text: selection handles, the
/// selection menu and the button that scrolls to the end.
///
/// Positions come from the terminal's last layout, so the overlay updates
/// after the frame that changed it.
class TerminalOverlay extends StatefulWidget {
  const TerminalOverlay({
    required this.interaction,
    required this.actions,
    required this.isMenuVisible,
    required this.onMenuVisibilityChanged,
    super.key,
  });

  final TerminalInteraction interaction;
  final List<SelectionAction> actions;
  final bool isMenuVisible;
  final ValueChanged<bool> onMenuVisibilityChanged;

  @override
  State<TerminalOverlay> createState() => _TerminalOverlayState();
}

class _TerminalOverlayState extends State<TerminalOverlay> {
  late final Listenable _changes = Listenable.merge([
    TerminalListenable(_interaction.session.terminal),
    _interaction.session.selection,
    _interaction.scroll,
  ]);
  bool _isUpdateScheduled = false;
  bool _wasFullScreen = false;
  bool _hasNewOutput = false;
  int _lineCount = 0;

  TerminalInteraction get _interaction => widget.interaction;

  @override
  void initState() {
    super.initState();
    _changes.addListener(_scheduleUpdate);
    // A screen reader can be turned on while the terminal is open.
    SemanticsBinding.instance.addSemanticsEnabledListener(_scheduleUpdate);
    _scheduleUpdate();
  }

  @override
  void didUpdateWidget(TerminalOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleUpdate();
  }

  @override
  void dispose() {
    _changes.removeListener(_scheduleUpdate);
    SemanticsBinding.instance.removeSemanticsEnabledListener(_scheduleUpdate);
    super.dispose();
  }

  void _scheduleUpdate() {
    if (_isUpdateScheduled) return;
    _isUpdateScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isUpdateScheduled = false;
        if (mounted) _update();
      })
      ..ensureVisualUpdate();
  }

  void _update() {
    final terminal = _interaction.session.terminal;
    if (terminal.isUsingAltBuffer != _wasFullScreen) {
      _wasFullScreen = terminal.isUsingAltBuffer;
      // The selection belongs to the buffer that is no longer shown.
      if (_interaction.hasSelection) _interaction.clearSelection();
    }
    final lineCount = terminal.buffer.height;
    setState(() {
      if (_interaction.isAtBottom) {
        _hasNewOutput = false;
      } else if (lineCount > _lineCount) {
        _hasNewOutput = true;
      }
      _lineCount = lineCount;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isReady = _interaction.isReady;
      final range = isReady ? _interaction.selection : null;
      return Stack(
        children: [
          if (SemanticsBinding.instance.semanticsEnabled)
            Positioned.fill(
              child: TerminalSemantics(interaction: _interaction),
            ),
          if (range != null) ..._buildSelection(range, constraints.biggest),
          if (isReady && range == null && !_interaction.isAtBottom)
            Positioned(
              right: AppSpacing.s8,
              bottom: AppSpacing.s8,
              child: _ScrollToBottomButton(
                hasNewOutput: _hasNewOutput,
                onPressed: _interaction.scrollToBottom,
              ),
            ),
        ],
      );
    },
  );

  List<Widget> _buildSelection(BufferRange range, Size size) {
    final l10n = AppLocalizations.of(context);
    final lineHeight = _interaction.cellSize.height;
    final start = _interaction.positionOf(range.begin);
    final end = _interaction.positionOf(range.end);
    return [
      _SelectionHandle(
        key: const ValueKey('selection-start'),
        label: l10n.selectionHandleStart,
        position: start.translate(0, lineHeight),
        bounds: size,
        onDrag: (target) => _moveHandle(target, isStart: true),
        onDragEnd: () => widget.onMenuVisibilityChanged(true),
      ),
      _SelectionHandle(
        key: const ValueKey('selection-end'),
        label: l10n.selectionHandleEnd,
        position: end.translate(0, lineHeight),
        bounds: size,
        onDrag: (target) => _moveHandle(target, isStart: false),
        onDragEnd: () => widget.onMenuVisibilityChanged(true),
      ),
      if (widget.isMenuVisible)
        CustomSingleChildLayout(
          delegate: _MenuPosition(
            top: start.dy,
            bottom: end.dy + lineHeight + _SelectionHandle.size,
          ),
          child: _SelectionMenu(actions: widget.actions),
        ),
    ];
  }

  /// [target] is the global position the handle points at.
  void _moveHandle(Offset target, {required bool isStart}) {
    final range = _interaction.selection;
    if (range == null) return;
    if (widget.isMenuVisible) widget.onMenuVisibilityChanged(false);
    final cell = _interaction.cellAt(target);
    final updated = isStart
        ? BufferRangeLine(cell, range.end)
        : BufferRangeLine(range.begin, CellOffset(cell.x + 1, cell.y));
    // A handle stops at the other one instead of turning the selection around.
    if (updated.begin.isBefore(updated.end)) _interaction.select(updated);
  }
}

class _SelectionHandle extends StatelessWidget {
  const _SelectionHandle({
    required this.label,
    required this.position,
    required this.bounds,
    required this.onDrag,
    required this.onDragEnd,
    super.key,
  });

  static const double size = 20;
  static const double _touchSize = AppSizes.touchTarget;

  final String label;

  /// Where the handle touches the text, relative to the terminal.
  final Offset position;
  final Size bounds;
  final ValueChanged<Offset> onDrag;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final isOutside = position.dy < 0 || position.dy > bounds.height + 1;
    return Positioned(
      left: position.dx - _touchSize / 2,
      top: position.dy - (_touchSize - size) / 2,
      child: Visibility.maintain(
        // Kept alive so that a drag survives scrolling out of view.
        visible: !isOutside,
        child: Semantics(
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The finger is on the handle, the text is just above it.
            onPanUpdate: (details) =>
                onDrag(details.globalPosition - const Offset(0, size)),
            onPanEnd: (_) => onDragEnd(),
            child: SizedBox.square(
              dimension: _touchSize,
              child: Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: context.colors.accentPrimary,
                    borderRadius: AppRadius.pill,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Above the selection, below it when there is no room, and at the top when
/// the selection fills the view.
class _MenuPosition extends SingleChildLayoutDelegate {
  const _MenuPosition({required this.top, required this.bottom});

  final double top;
  final double bottom;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(const EdgeInsets.all(AppSpacing.s8));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final above = top - childSize.height - AppSpacing.s8;
    final below = bottom + AppSpacing.s8;
    final hasRoomBelow =
        below + childSize.height + AppSpacing.s8 <= size.height;
    final y = above >= AppSpacing.s8
        ? min(above, size.height - childSize.height - AppSpacing.s8)
        : hasRoomBelow
        ? below
        : AppSpacing.s8;
    return Offset((size.width - childSize.width) / 2, max(0, y));
  }

  @override
  bool shouldRelayout(_MenuPosition oldDelegate) =>
      oldDelegate.top != top || oldDelegate.bottom != bottom;
}

/// Figma: Terminal/Context Menu.
class _SelectionMenu extends StatelessWidget {
  const _SelectionMenu({required this.actions});

  final List<SelectionAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.backgroundElevated,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.medium,
        side: BorderSide(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in actions)
              InkWell(
                canRequestFocus: false,
                onTap: action.onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 74,
                    minHeight: 56,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.s4,
                      children: [
                        Icon(action.icon, size: AppSizes.iconSmall),
                        Text(action.label, style: AppTypography.caption),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Figma: Terminal/Scroll To Bottom.
class _ScrollToBottomButton extends StatelessWidget {
  const _ScrollToBottomButton({
    required this.hasNewOutput,
    required this.onPressed,
  });

  final bool hasNewOutput;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.backgroundElevated,
        foregroundColor: hasNewOutput
            ? colors.accentPrimary
            : colors.textPrimary,
        textStyle: AppTypography.label,
        minimumSize: const Size(0, AppSizes.terminalKey),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        shape: StadiumBorder(side: BorderSide(color: colors.borderDefault)),
      ),
      icon: const Icon(Icons.arrow_downward_rounded, size: AppSizes.iconSmall),
      label: Text(
        hasNewOutput ? l10n.terminalNewOutput : l10n.terminalToBottom,
      ),
    );
  }
}
