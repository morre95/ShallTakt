import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'buttons.dart';
import 'dialogs.dart';
import 'form_fields.dart';

/// Asks for a new name, starting from [name]. Null when the user backs out.
/// Figma: D5 Rename session.
Future<String?> askForName(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String label,
  required String cancelLabel,
  required String confirmLabel,
  required bool Function(String name) isValid,
  String name = '',
  String? body,
  int? maxLength,
  TextCapitalization capitalization = TextCapitalization.none,
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(
    icon: icon,
    title: title,
    body: body,
    label: label,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
    isValid: isValid,
    name: name,
    maxLength: maxLength,
    capitalization: capitalization,
  ),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.icon,
    required this.title,
    required this.body,
    required this.label,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.isValid,
    required this.name,
    required this.maxLength,
    required this.capitalization,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String label;
  final String cancelLabel;
  final String confirmLabel;
  final bool Function(String name) isValid;
  final String name;
  final int? maxLength;
  final TextCapitalization capitalization;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(
    text: widget.name,
  )..selection = TextSelection(baseOffset: 0, extentOffset: widget.name.length);

  String get _name => _controller.text.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isValid(_name)) Navigator.pop(context, _name);
  }

  @override
  Widget build(BuildContext context) => ShellTaktDialog(
    icon: widget.icon,
    title: widget.title,
    body: widget.body,
    content: ShellTaktTextField(
      label: widget.label,
      controller: _controller,
      autofocus: true,
      capitalization: widget.capitalization,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      onSubmitted: (_) => _submit(),
    ),
    secondary: ShellTaktButton(
      label: widget.cancelLabel,
      variant: ButtonVariant.secondary,
      onPressed: () => Navigator.pop(context),
    ),
    primary: ListenableBuilder(
      listenable: _controller,
      builder: (_, _) => ShellTaktButton(
        label: widget.confirmLabel,
        onPressed: widget.isValid(_name) ? _submit : null,
      ),
    ),
  );
}
