import 'package:flutter/material.dart';

enum BytButtonVariant { primary, secondary }

class BytButton extends StatelessWidget {
  const BytButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = BytButtonVariant.primary,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final BytButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          )
        : Text(label);

    switch (variant) {
      case BytButtonVariant.primary:
        return FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        );
      case BytButtonVariant.secondary:
        return OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        );
    }
  }
}