import 'package:flutter/material.dart';

import 'byt_label.dart';

enum BytBannerKind { info, success, warning, error }

class BytBanner extends StatelessWidget {
  const BytBanner({super.key, required this.kind, required this.title, this.message, this.icon});

  final BytBannerKind kind;
  final String title;
  final String? message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg, IconData useIcon) = switch (kind) {
      BytBannerKind.info => (scheme.secondaryContainer, scheme.onSecondaryContainer, Icons.info_outline),
      BytBannerKind.success => (Colors.green.shade50, Colors.green.shade900, Icons.check_circle_outline),
      BytBannerKind.warning => (Colors.amber.shade50, Colors.amber.shade900, Icons.warning_amber_rounded),
      BytBannerKind.error => (scheme.errorContainer, scheme.onErrorContainer, Icons.error_outline),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? useIcon, color: fg, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BytLabel(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w600)),
                if (message != null) ...[
                  const SizedBox(height: 4),
                  BytLabel(message!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}