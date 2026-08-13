import 'package:flutter/material.dart';

import 'byt_label.dart';

class BytChip extends StatelessWidget {
  const BytChip({super.key, required this.label, this.selected = false, this.onSelected});

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: BytLabel(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
    );
  }
}