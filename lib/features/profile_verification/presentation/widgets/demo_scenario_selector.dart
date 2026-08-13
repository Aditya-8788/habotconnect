import 'package:flutter/material.dart';

import '../../../../core/byt/byt_card.dart';
import '../../../../core/byt/byt_chip.dart';
import '../../../../core/byt/byt_label.dart';

enum DemoCase { valid, missingLineage, failClosed }

class DemoScenarioSelector extends StatelessWidget {
  const DemoScenarioSelector({super.key, required this.selected, required this.onSelected});

  final DemoCase selected;
  final ValueChanged<DemoCase> onSelected;

  @override
  Widget build(BuildContext context) {
    return BytCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BytLabel('Demo scenario', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (demoCase, label) in const [
                (DemoCase.valid, 'A · Valid'),
                (DemoCase.missingLineage, 'B · Missing lineage'),
                (DemoCase.failClosed, 'C · Fail-closed'),
              ])
                BytChip(
                  label: label,
                  selected: selected == demoCase,
                  onSelected: (_) => onSelected(demoCase),
                ),
            ],
          ),
        ],
      ),
    );
  }
}