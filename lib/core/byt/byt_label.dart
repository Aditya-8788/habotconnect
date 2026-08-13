import 'package:flutter/material.dart';

class BytLabel extends StatelessWidget {
  const BytLabel(this.text, {super.key, this.style, this.color, this.maxLines});

  final String text;
  final TextStyle? style;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    return Text(
      text,
      style: base?.copyWith(color: color),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}
