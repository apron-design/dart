import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

enum ApronDividerAlign { left, center, right }

/// Horizontal divider, optionally labeled and dashed.
class ApronDivider extends StatelessWidget {
  const ApronDivider({
    this.dashed = false,
    this.align = ApronDividerAlign.left,
    this.child,
    this.margin = const EdgeInsets.symmetric(vertical: 16),
    super.key,
  });

  final bool dashed;
  final ApronDividerAlign align;
  final Widget? child;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final line = _DividerLine(color: theme.borderHover, dashed: dashed);

    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        child: Row(
          children: [
            if (child == null) ...[
              Expanded(child: line),
            ] else ...[
              if (align != ApronDividerAlign.left) Expanded(child: line),
              if (align == ApronDividerAlign.left)
                SizedBox(width: 40, child: line),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DefaultTextStyle(
                  style: TextStyle(color: theme.textSecondary, fontSize: 14),
                  child: child!,
                ),
              ),
              if (align != ApronDividerAlign.right) Expanded(child: line),
              if (align == ApronDividerAlign.right)
                SizedBox(width: 40, child: line),
            ],
          ],
        ),
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    if (!dashed) return Container(height: 1, color: color);
    return CustomPaint(
      painter: _DashedLinePainter(color),
      child: const SizedBox(height: 1, width: double.infinity),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
          Offset(x, 0), Offset((x + 4).clamp(0, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      color != oldDelegate.color;
}
