import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';
import '../tokens/app_typography.dart';
import 'buttons.dart';
import 'surfaces.dart';

/// The app's dialog. Figma: Dialog.
class ShellTaktDialog extends StatelessWidget {
  const ShellTaktDialog({
    required this.icon,
    required this.title,
    required this.secondary,
    required this.primary,
    this.body,
    this.content,
    this.tone = Tone.neutral,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? content;
  final Tone tone;
  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    final palette = tone.of(context);
    return Dialog(
      // Every bit of height counts in landscape with the keyboard open.
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: AppSpacing.s8,
      ),
      // Follows the keyboard's own movement. An animation on top of it is still
      // running when Flutter scrolls the focused field into view.
      insetAnimationDuration: Duration.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxDialogWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s16,
            children: [
              IconTile(
                icon: icon,
                color: palette.color,
                background: palette.subtle,
              ),
              Semantics(
                header: true,
                child: Text(title, style: AppTypography.title),
              ),
              if (body != null)
                Text(
                  body!,
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ?content,
              ButtonPair(secondary: secondary, primary: primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks before something that cannot be undone. True when confirmed.
Future<bool> confirmAction(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  Widget? content,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => ShellTaktDialog(
      icon: icon,
      tone: Tone.danger,
      title: title,
      body: body,
      content: content,
      secondary: ShellTaktButton(
        label: cancelLabel,
        variant: ButtonVariant.secondary,
        onPressed: () => Navigator.pop(context, false),
      ),
      primary: ShellTaktButton(
        label: confirmLabel,
        variant: ButtonVariant.danger,
        onPressed: () => Navigator.pop(context, true),
      ),
    ),
  );
  return isConfirmed ?? false;
}

/// Opens a bottom sheet that stays above the keyboard. Figma: Bottom Sheet.
Future<T?> showShellTaktSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                0,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.title),
              ),
            ),
            builder(context),
            const SizedBox(height: AppSpacing.s16),
          ],
        ),
      ),
    ),
  ),
);

/// Lets the user pick one of a few values. Null when nothing changed, or when
/// the user went on with [action], a way to add a value that is missing.
Future<T?> pickOption<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required T? selected,
  required String Function(T option) labelOf,
  ({IconData icon, String label, VoidCallback onTap})? action,
}) => showShellTaktSheet<T>(
  context,
  title: title,
  builder: (context) => RadioGroup<T>(
    groupValue: selected,
    onChanged: (value) => Navigator.pop(context, value),
    child: Column(
      children: [
        for (final option in options)
          RadioListTile<T>(
            value: option,
            title: Text(labelOf(option)),
            // Reports a tap on the current value too, so it closes the sheet.
            toggleable: true,
          ),
        if (action != null)
          ListTile(
            // As wide as a radio button, so that the texts line up.
            leading: SizedBox.square(
              dimension: AppSpacing.s40,
              child: Icon(action.icon),
            ),
            title: Text(action.label),
            onTap: () {
              Navigator.pop(context);
              action.onTap();
            },
          ),
      ],
    ),
  ),
);

void showMessage(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) => ScaffoldMessenger.of(
  context,
).showMessage(message, actionLabel: actionLabel, onAction: onAction);

/// For work that may outlive the screen that started it.
extension MessengerMessages on ScaffoldMessengerState {
  void showMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction!),
      ),
    );
  }
}
