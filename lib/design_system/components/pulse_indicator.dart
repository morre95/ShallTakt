import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';

enum PulseState { connected, busy, disconnected, failed }

/// Three beats that show how a connection is doing, echoing the logo. The
/// shape differs per state, so it does not depend on color. Figma:
/// Status/Pulse.
class PulseIndicator extends StatefulWidget {
  const PulseIndicator({required this.state, this.semanticLabel, super.key});

  final PulseState state;
  final String? semanticLabel;

  @override
  State<PulseIndicator> createState() => _PulseIndicatorState();
}

class _PulseIndicatorState extends State<PulseIndicator>
    with SingleTickerProviderStateMixin {
  static const double _size = 16;
  static const double _tallest = 12;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(PulseIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateAnimation() {
    final shouldMove =
        widget.state == PulseState.busy &&
        !MediaQuery.disableAnimationsOf(context);
    if (shouldMove && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldMove && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (widget.state) {
      PulseState.connected => colors.statusConnected,
      PulseState.busy => colors.statusConnecting,
      PulseState.disconnected => colors.statusDisconnected,
      PulseState.failed => colors.statusError,
    };
    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: _size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            spacing: 2,
            children: [
              for (final height in _heights())
                Container(
                  width: 3,
                  height: height,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: AppRadius.pill,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<double> _heights() => switch (widget.state) {
    PulseState.connected => const [_tallest, 8, 4],
    PulseState.disconnected => const [3, 3, 3],
    PulseState.failed => const [_tallest, 3, 3],
    PulseState.busy when !_controller.isAnimating => const [4, _tallest, 6],
    // One beat after the other.
    PulseState.busy => [
      for (var beat = 0; beat < 3; beat++)
        4 + 8 * _peak((_controller.value - beat / 4) % 1),
    ],
  };

  /// Rises and falls during the first half of the cycle.
  static double _peak(double t) => t < 0.5 ? 1 - (4 * t - 1).abs() : 0;
}
