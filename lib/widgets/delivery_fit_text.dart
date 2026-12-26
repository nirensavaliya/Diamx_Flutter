import 'package:flutter/material.dart';

/// Keeps a metric value fully visible instead of cutting it with ellipsis.
class DeliveryFitText extends StatelessWidget {
  const DeliveryFitText(
    this.text, {
    super.key,
    required this.style,
    this.alignment = Alignment.centerLeft,
    this.expand = true,
  });

  final String text;
  final TextStyle style;
  final Alignment alignment;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final fitted = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: style,
      ),
    );
    if (!expand) return fitted;
    return SizedBox(width: double.infinity, child: fitted);
  }
}
