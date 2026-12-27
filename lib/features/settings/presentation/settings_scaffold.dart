import 'package:flutter/material.dart';

import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';

/// The frame every settings page shares.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.title,
    required this.children,
    this.actions,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: children,
        ),
      ),
    ),
  );
}

/// A setting with a few possible values, chosen in a sheet.
class SettingsChoiceRow<T extends Object> extends StatelessWidget {
  const SettingsChoiceRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.supporting,
    this.icon,
    super.key,
  });

  final String label;
  final String? supporting;
  final IconData? icon;
  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SettingsRow(
    label: label,
    supporting: supporting,
    icon: icon,
    value: labelOf(selected),
    onTap: () async {
      final option = await pickOption(
        context,
        title: label,
        options: options,
        selected: selected,
        labelOf: labelOf,
      );
      if (option != null) onChanged(option);
    },
  );
}
