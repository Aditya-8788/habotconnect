import 'package:flutter/material.dart';

class BytTextField extends StatelessWidget {
  const BytTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.isPrimary = false,
  });

  final String label;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyMedium,
        errorText: errorText,
        errorMaxLines: 2,
        helperText: isPrimary ? 'Primary input — friction tracking active' : null,
        helperStyle: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}