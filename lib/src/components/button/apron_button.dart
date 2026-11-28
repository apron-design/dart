import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

/// Visual style of an [ApronButton].
enum ApronButtonVariant { primary, secondary, standard, text, link }

/// Size of an [ApronButton].
enum ApronButtonSize { sm, md }

/// Apron Design action button.
///
/// The sizing and color states follow the React Button: medium is 40 logical
/// pixels high with 20 pixels horizontal padding; small is 30 pixels high
/// with 16 pixels horizontal padding. Loading and disabled buttons cannot be
/// activated.
class ApronButton extends StatefulWidget {
  const ApronButton({
    required this.onPressed,
    required this.child,
    this.variant = ApronButtonVariant.primary,
    this.size = ApronButtonSize.md,
    this.dashed = false,
    this.danger = false,
    this.loading = false,
    this.block = false,
    this.leadingIcon,
    this.trailingIcon,
    this.semanticLabel,
    super.key,
  });

  /// Called when the enabled button is activated. Set to null to disable it.
  final VoidCallback? onPressed;

  /// Button label or custom content.
  final Widget child;

  /// Button visual variant.
  final ApronButtonVariant variant;

  /// Button dimensions.
  final ApronButtonSize size;

  /// Draw a dashed outline instead of a solid outline.
  final bool dashed;

  /// Use the danger color treatment.
  final bool danger;

  /// Show a progress indicator and prevent activation.
  final bool loading;

  /// Expand to the maximum width allowed by the parent.
  final bool block;

  /// Optional leading icon. Hidden while [loading].
  final Widget? leadingIcon;

  /// Optional trailing icon. Hidden while [loading].
  final Widget? trailingIcon;

  /// Optional accessible label overriding the visible content label.
  final String? semanticLabel;

  @override
  State<ApronButton> createState() => _ApronButtonState();
}

class _ApronButtonState extends State<ApronButton> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.loading;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final colors = _resolveColors(theme);
    final isLink = widget.variant == ApronButtonVariant.link;
    final height = switch (widget.size) {
      ApronButtonSize.sm => 30.0,
      ApronButtonSize.md => 40.0,
    };
    final horizontalPadding = isLink
        ? 0.0
        : switch (widget.size) {
            ApronButtonSize.sm => 16.0,
            ApronButtonSize.md => 20.0,
          };
    final radius = isLink
        ? 4.0
        : switch (widget.size) {
            ApronButtonSize.sm => 15.0,
            ApronButtonSize.md => 20.0,
          };
    final fontSize = widget.size == ApronButtonSize.sm ? 14.0 : 16.0;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (widget.leadingIcon != null) ...[
          IconTheme(
            data: IconThemeData(size: fontSize, color: colors.foreground),
            child: widget.leadingIcon!,
          ),
          const SizedBox(width: 8),
        ],
        DefaultTextStyle.merge(
          style: TextStyle(
            color: colors.foreground,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            height: 1,
          ),
          child: widget.child,
        ),
        if (!widget.loading && widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          IconTheme(
            data: IconThemeData(size: fontSize, color: colors.foreground),
            child: widget.trailingIcon!,
          ),
        ],
      ],
    );

    final borderRadius = BorderRadius.circular(radius);
    final button = SizedBox(
      width: widget.block ? double.infinity : null,
      height: isLink ? null : height,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: _disabled ? null : widget.onPressed,
          onHover: (value) => setState(() => _hovered = value),
          onHighlightChanged: (value) => setState(() => _pressed = value),
          canRequestFocus: !_disabled,
          borderRadius: borderRadius,
          mouseCursor:
              _disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
          splashFactory: InkRipple.splashFactory,
          splashColor: _rippleColor(theme),
          highlightColor: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: borderRadius,
              border: widget.dashed || colors.border == null
                  ? null
                  : Border.all(color: colors.border!, width: 1),
            ),
            child: CustomPaint(
              foregroundPainter: widget.dashed && colors.border != null
                  ? _DashedBorderPainter(color: colors.border!, radius: radius)
                  : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: widget.block
                    ? SizedBox(
                        width: double.infinity,
                        child: Center(child: content),
                      )
                    : content,
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
      child: button,
    );
  }

  _ButtonColors _resolveColors(ApronDesignTheme theme) {
    final hovered = _hovered && !_disabled;
    final pressed = _pressed && !_disabled;
    final variant = widget.variant;

    if (_disabled) {
      if (variant == ApronButtonVariant.primary) {
        return _ButtonColors(
          background: theme.disabledBackground,
          foreground: theme.textDisabled,
          border: theme.disabledBorder,
        );
      }
      if (variant == ApronButtonVariant.secondary ||
          variant == ApronButtonVariant.standard) {
        return _ButtonColors(
          background: Colors.transparent,
          foreground: theme.textDisabled,
          border: theme.disabledBorder,
        );
      }
      return _ButtonColors(
        background: variant == ApronButtonVariant.text
            ? theme.disabledBackground
            : Colors.transparent,
        foreground: theme.textDisabled,
        border: null,
      );
    }

    if (widget.danger) {
      if (variant == ApronButtonVariant.primary) {
        return _ButtonColors(
          background: pressed
              ? theme.dangerActive
              : hovered
                  ? theme.dangerHover
                  : theme.danger,
          foreground: Colors.white,
          border: pressed
              ? theme.dangerActive
              : hovered
                  ? theme.dangerHover
                  : theme.danger,
        );
      }
      if (variant == ApronButtonVariant.text) {
        return _ButtonColors(
          background: pressed
              ? theme.danger.withValues(alpha: 0.15)
              : hovered
                  ? theme.danger.withValues(alpha: 0.08)
                  : theme.textButtonBackground,
          foreground: pressed
              ? theme.dangerActive
              : hovered
                  ? theme.dangerHover
                  : theme.danger,
          border: null,
        );
      }
      if (variant == ApronButtonVariant.link) {
        return _ButtonColors(
          background: Colors.transparent,
          foreground: pressed
              ? theme.dangerActive
              : hovered
                  ? theme.dangerHover
                  : theme.danger,
          border: null,
        );
      }
      return _ButtonColors(
        background: Colors.transparent,
        foreground: pressed
            ? theme.dangerActive
            : hovered
                ? theme.dangerHover
                : theme.danger,
        border: pressed
            ? theme.dangerActive
            : hovered
                ? theme.dangerHover
                : theme.danger,
      );
    }

    switch (variant) {
      case ApronButtonVariant.primary:
        final color = pressed
            ? theme.primaryActive
            : hovered
                ? theme.primaryHover
                : theme.primary;
        return _ButtonColors(
          background: color,
          foreground: theme.primaryForeground,
          border: color,
        );
      case ApronButtonVariant.secondary:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: pressed
              ? theme.secondaryActive
              : hovered
                  ? theme.secondaryHover
                  : theme.secondary,
          border: pressed
              ? theme.secondaryActive
              : hovered
                  ? theme.secondaryHover
                  : theme.secondary,
        );
      case ApronButtonVariant.standard:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: pressed
              ? theme.primaryActive
              : hovered
                  ? theme.primaryHover
                  : theme.primary,
          border: pressed
              ? theme.primaryActive
              : hovered
                  ? theme.primaryHover
                  : theme.primary,
        );
      case ApronButtonVariant.text:
        return _ButtonColors(
          background: pressed
              ? theme.textButtonActive
              : hovered
                  ? theme.textButtonHover
                  : theme.textButtonBackground,
          foreground: pressed
              ? theme.primaryActive
              : hovered
                  ? theme.primaryHover
                  : theme.primary,
          border: null,
        );
      case ApronButtonVariant.link:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: pressed
              ? theme.secondaryActive
              : hovered
                  ? theme.secondaryHover
                  : theme.secondary,
          border: null,
        );
    }
  }

  Color _rippleColor(ApronDesignTheme theme) {
    final baseColor = widget.danger
        ? theme.danger
        : switch (widget.variant) {
            ApronButtonVariant.primary => Colors.white,
            ApronButtonVariant.secondary ||
            ApronButtonVariant.link =>
              theme.secondary,
            ApronButtonVariant.standard ||
            ApronButtonVariant.text =>
              theme.primary,
          };
    final opacity = switch (widget.variant) {
      ApronButtonVariant.primary => 0.35,
      ApronButtonVariant.secondary || ApronButtonVariant.standard => 0.20,
      ApronButtonVariant.text => 0.15,
      ApronButtonVariant.link => 0.0,
    };
    final dangerOpacity = switch (widget.variant) {
      ApronButtonVariant.secondary || ApronButtonVariant.standard => 0.20,
      ApronButtonVariant.text => 0.15,
      ApronButtonVariant.primary || ApronButtonVariant.link => 0.0,
    };
    return baseColor.withValues(
      alpha: widget.danger ? dangerOpacity : opacity,
    );
  }
}

class _ButtonColors {
  const _ButtonColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 8) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 4, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
