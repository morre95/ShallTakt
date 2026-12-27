import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';

/// Changes the terminal's text size while the terminal is visible behind.
Future<void> showFontSizeSheet(BuildContext context) => showShellTaktSheet(
  context,
  title: AppLocalizations.of(context).terminalMenuFont,
  builder: (_) => const _FontSizeSlider(),
);

class _FontSizeSlider extends ConsumerWidget {
  const _FontSizeSlider();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final size = ref.watch(
      settingsProvider.select((s) => s.appearance.fontSize),
    );
    void change(double value) => ref
        .read(settingsProvider.notifier)
        .updateAppearance((s) => s.copyWith(fontSize: value));

    const min = AppearanceSettings.minFontSize;
    const max = AppearanceSettings.maxFontSize;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: Column(
        children: [
          Text(
            l10n.appearanceSizeValue(size.round()),
            style: AppTypography.body,
          ),
          Row(
            children: [
              ShellTaktIconButton(
                icon: Icons.text_decrease_rounded,
                label: '−',
                onPressed: size > min ? () => change(size - 1) : null,
              ),
              Expanded(
                child: Slider(
                  value: size,
                  min: min,
                  max: max,
                  divisions: (max - min).toInt(),
                  label: l10n.appearanceSizeValue(size.round()),
                  onChanged: change,
                ),
              ),
              ShellTaktIconButton(
                icon: Icons.text_increase_rounded,
                label: '+',
                onPressed: size < max ? () => change(size + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
