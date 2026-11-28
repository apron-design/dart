import 'package:flutter/material.dart';

/// Kept as a compatibility wrapper for components that need contained ink.
/// The Material ink ripple is clipped to the child's rounded shape.
class ApronRipple extends StatelessWidget {
  const ApronRipple({
    required this.color,
    required this.child,
    this.enabled = true,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final Color color;
  final Widget child;
  final bool enabled;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: enabled ? () {} : null,
        borderRadius: borderRadius,
        splashColor: color,
        child: child,
      ),
    );
  }
}
