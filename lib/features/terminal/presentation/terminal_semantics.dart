import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/recent_output.dart';
import 'terminal_cursor.dart';
import 'terminal_interaction.dart';

/// What a screen reader finds in the terminal, which only paints its text:
/// every line at its own place, and new output read aloud as it comes.
class TerminalSemantics extends StatefulWidget {
  const TerminalSemantics({required this.interaction, super.key});

  final TerminalInteraction interaction;

  @override
  State<TerminalSemantics> createState() => _TerminalSemanticsState();
}

class _TerminalSemanticsState extends State<TerminalSemantics> {
  /// Output can change with every frame. Nobody can listen that fast.
  static const _interval = Duration(milliseconds: 500);

  late final _recent = RecentOutput(_interaction.session.terminal);
  late final Listenable _changes = Listenable.merge([
    TerminalListenable(_interaction.session.terminal),
    _interaction.scroll,
  ]);
  List<VisibleLine> _lines = const [];
  String _announcement = '';
  Timer? _timer;

  TerminalInteraction get _interaction => widget.interaction;

  @override
  void initState() {
    super.initState();
    // What is already there can be explored, but is not news.
    _recent.take();
    _changes.addListener(_scheduleUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _changes.removeListener(_scheduleUpdate);
    _timer?.cancel();
    _recent.dispose();
    super.dispose();
  }

  void _scheduleUpdate() => _timer ??= Timer(_interval, _update);

  void _update() {
    _timer = null;
    if (!_interaction.isReady) return;
    setState(() {
      _lines = _interaction.visibleLines;
      _announcement = _recent.take();
    });
    // Android only speaks when the text changes, so it is taken away before the
    // same output comes again.
    if (_announcement.isNotEmpty) _scheduleUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final interaction = _interaction;
    final isReady = interaction.isReady;
    return Semantics(
      label: AppLocalizations.of(
        context,
      ).terminalLabel(interaction.session.label),
      explicitChildNodes: true,
      onScrollUp: isReady && !interaction.isAtBottom
          ? () => interaction.scrollByPages(1)
          : null,
      onScrollDown: isReady && !interaction.isAtTop
          ? () => interaction.scrollByPages(-1)
          : null,
      child: Stack(
        children: [
          for (final (:text, :area) in _lines)
            Positioned.fromRect(
              rect: area,
              child: Semantics(label: text, child: const SizedBox.expand()),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            // Without any size it would not exist to a screen reader.
            height: 1,
            child: Semantics(
              liveRegion: true,
              label: _announcement,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}
