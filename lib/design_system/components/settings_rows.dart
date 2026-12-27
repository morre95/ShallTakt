import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';
import '../tokens/app_typography.dart';
import 'surfaces.dart';

/// A titled card with rows. Figma: List Row inside a group.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.children, this.title, super.key});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: Text(
              title!,
              style: AppTypography.label.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ShellTaktCard(
          padding: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    ),
  );
}

/// One setting. Shows a chevron when it opens something and has no value.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.label,
    this.supporting,
    this.icon,
    this.value,
    this.onTap,
    this.trailing,
    super.key,
  });

  final String label;
  final String? supporting;
  final IconData? icon;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final secondary = context.colors.textSecondary;
    return ListTile(
      onTap: onTap,
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      horizontalTitleGap: AppSpacing.s16,
      leading: icon == null
          ? null
          : Icon(icon, size: AppSizes.icon, color: secondary),
      title: Text(label, style: AppTypography.body),
      subtitle: supporting == null
          ? null
          : Text(
              supporting!,
              style: AppTypography.caption.copyWith(color: secondary),
            ),
      trailing: trailing ?? _defaultTrailing(context),
    );
  }

  Widget? _defaultTrailing(BuildContext context) {
    final secondary = context.colors.textSecondary;
    if (value != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 160),
        child: Text(
          value!,
          textAlign: TextAlign.end,
          style: AppTypography.label.copyWith(color: secondary),
        ),
      );
    }
    return onTap == null
        ? null
        : Icon(Icons.chevron_right_rounded, color: secondary);
  }
}

/// A setting that is on or off. The whole row toggles it.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.supporting,
    this.icon,
    super.key,
  });

  final String label;
  final String? supporting;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: SettingsRow(
      label: label,
      supporting: supporting,
      icon: icon,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    ),
  );
}
