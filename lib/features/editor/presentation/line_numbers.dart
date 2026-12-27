import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';

/// Numbers the lines of a text field. A line that wraps keeps one number, so
/// the numbers match what the shell calls a line.
class LineNumbers extends StatelessWidget {
  const LineNumbers({
    required this.controller,
    required this.style,
    required this.child,
    super.key,
  });

  final TextEditingController controller;
  final TextStyle style;

  /// The text field, without padding of its own.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListenableBuilder(
      listenable: controller,
      child: child,
      builder: (context, child) {
        final scaler = MediaQuery.textScalerOf(context);
        final lines = controller.text.split('\n');
        final digits = '${lines.length}'.length.clamp(2, 5);
        final gutter = scaler.scale(style.fontSize! * 0.6) * digits;
        final width =
            constraints.maxWidth - gutter - AppSpacing.s12 - _caretWidth;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            SizedBox(
              width: gutter,
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (index, line) in lines.indexed)
                      SizedBox(
                        height: _heightOf(line, width, scaler),
                        child: Text(
                          '${index + 1}',
                          maxLines: 1,
                          style: style.copyWith(
                            color: context.colors.textDisabled,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(child: child!),
          ],
        );
      },
    ),
  );

  /// Room that a text field keeps free for the cursor after the text.
  static const double _caretWidth = 3;

  double _heightOf(String line, double width, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: line.isEmpty ? ' ' : line, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }
}
