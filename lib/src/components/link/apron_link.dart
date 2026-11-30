import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

enum ApronLinkVariant { primary, secondary }

enum ApronLinkUnderline { always, hover, never }

/// Inline link styled with Apron Design colors.
class ApronLink extends StatefulWidget {
  const ApronLink({
    required this.onPressed,
    required this.child,
    this.variant = ApronLinkVariant.secondary,
    this.underline = ApronLinkUnderline.never,
    this.danger = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final ApronLinkVariant variant;
  final ApronLinkUnderline underline;
  final bool danger;

  @override
  State<ApronLink> createState() => _ApronLinkState();
}

class _ApronLinkState extends State<ApronLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final enabled = widget.onPressed != null;
    final hovered = _hovered && enabled;
    final color = !enabled
        ? theme.textDisabled
        : widget.danger
            ? hovered
                ? theme.dangerHover
                : theme.danger
            : switch (widget.variant) {
                ApronLinkVariant.primary =>
                  hovered ? theme.primaryHover : theme.primary,
                ApronLinkVariant.secondary =>
                  hovered ? theme.secondaryHover : theme.secondary,
              };
    final showUnderline = enabled &&
        (widget.underline == ApronLinkUnderline.always ||
            (widget.underline == ApronLinkUnderline.hover && hovered));

    return Semantics(
      link: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 120),
            style: DefaultTextStyle.of(context).style.copyWith(
                  color: color,
                  decoration: showUnderline
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: color,
                ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
