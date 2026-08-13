import 'package:flutter/material.dart';

import '../../../../core/byt/byt_label.dart';
import '../../domain/friction/friction_event.dart';

class FrictionIndicator extends StatelessWidget {
  const FrictionIndicator({super.key, required this.eventCount, this.lastEvent});

  final int eventCount;
  final FrictionEvent? lastEvent;

  @override
  Widget build(BuildContext context) {
    if (eventCount == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final lastStallSecs = lastEvent?.stallDuration.inSeconds;
    final detail = lastStallSecs == null
        ? '>5s stall detected'
        : '>5s stall detected · last ${lastStallSecs}s';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: BytLabel(
              'Friction events: $eventCount · $detail',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}