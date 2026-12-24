import 'package:flutter/material.dart';
import 'package:riff/core/widgets/riff_ui.dart';

/// A [RiffField] that belongs to a [Form]: the form's `validate()` runs
/// [validator], and the problem goes away as soon as it is fixed.
class RiffFormField extends StatelessWidget {
  const RiffFormField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.hint,
    this.password = false,
    this.latin = false,
    this.capitalization = TextCapitalization.none,
    this.keyboardType,
    this.action = TextInputAction.next,
    this.autofill,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;

  /// Null when the text is fine, otherwise what to tell the user.
  final String? Function(String value) validator;
  final String? hint;
  final bool password;
  final bool latin;
  final TextCapitalization capitalization;
  final TextInputType? keyboardType;
  final TextInputAction action;
  final Iterable<String>? autofill;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => FormField<String>(
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    // The controller rather than the field's own value, which misses text put
    // in by code or by the phone's password manager.
    validator: (_) => validator(controller.text),
    builder: (field) => RiffField(
      label: label,
      controller: controller,
      hint: hint,
      error: field.errorText,
      password: password,
      latin: latin,
      capitalization: capitalization,
      keyboardType: keyboardType,
      action: action,
      autofill: autofill,
      onChanged: field.didChange,
      onSubmitted: onSubmitted,
    ),
  );
}
