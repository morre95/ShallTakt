import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';
import '../tokens/app_typography.dart';
import 'buttons.dart';

/// A labelled text field. Figma: Text Field.
class ShellTaktTextField extends StatelessWidget {
  const ShellTaktTextField({
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.onSubmitted,
    this.onChanged,
    this.autofocus = false,
    this.isMonospace = false,
    this.isObscured = false,
    this.capitalization = TextCapitalization.none,
    this.minLines,
    this.maxLines = 1,
    this.suffix,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool isMonospace;
  final bool isObscured;
  final TextCapitalization capitalization;
  final int? minLines;
  final int? maxLines;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.s4,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ),
      Semantics(
        label: label,
        child: TextFormField(
          controller: controller,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          onFieldSubmitted: onSubmitted,
          onChanged: onChanged,
          autofocus: autofocus,
          obscureText: isObscured,
          textCapitalization: capitalization,
          minLines: minLines,
          maxLines: maxLines,
          // Names, hosts and commands: nothing here benefits from a dictionary,
          // and secrets must not end up in one.
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          style: isMonospace ? AppTypography.commandEditor : AppTypography.body,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            suffixIcon: suffix,
          ),
        ),
      ),
    ],
  );
}

/// A field for passwords and passphrases, hidden until the user asks.
class SecretField extends StatefulWidget {
  const SecretField({
    required this.label,
    required this.controller,
    required this.showLabel,
    required this.hideLabel,
    this.hint,
    this.helper,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String showLabel;
  final String hideLabel;
  final String? hint;
  final String? helper;
  final bool autofocus;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  State<SecretField> createState() => _SecretFieldState();
}

class _SecretFieldState extends State<SecretField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) => ShellTaktTextField(
    label: widget.label,
    controller: widget.controller,
    hint: widget.hint,
    helper: widget.helper,
    autofocus: widget.autofocus,
    isObscured: _isObscured,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: widget.textInputAction,
    onSubmitted: widget.onSubmitted,
    onChanged: widget.onChanged,
    suffix: ShellTaktIconButton(
      icon: _isObscured
          ? Icons.visibility_rounded
          : Icons.visibility_off_rounded,
      label: _isObscured ? widget.showLabel : widget.hideLabel,
      color: context.colors.textSecondary,
      onPressed: () => setState(() => _isObscured = !_isObscured),
    ),
  );
}

/// A rounded search box. Figma: Search Field.
class ShellTaktSearchField extends StatelessWidget {
  const ShellTaktSearchField({
    required this.hint,
    required this.controller,
    required this.clearLabel,
    required this.onChanged,
    super.key,
  });

  final String hint;
  final TextEditingController controller;
  final String clearLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: AppRadius.pill,
      borderSide: BorderSide.none,
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        autocorrect: false,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          border: border,
          enabledBorder: border,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: context.colors.textSecondary,
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : ShellTaktIconButton(
                  icon: Icons.close_rounded,
                  label: clearLabel,
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

/// Buttons at the bottom of a form, above the system keyboard.
class FormActions extends StatelessWidget {
  const FormActions({
    required this.secondary,
    required this.primary,
    super.key,
  });

  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ButtonPair(secondary: secondary, primary: primary),
          ),
        ),
      ),
    ),
  );
}
