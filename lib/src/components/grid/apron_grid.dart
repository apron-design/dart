import 'package:flutter/material.dart';

enum ApronGridJustify {
  start,
  end,
  center,
  spaceAround,
  spaceBetween,
  spaceEvenly
}

enum ApronGridAlign { top, middle, bottom, stretch }

@immutable
class _GridScope extends InheritedWidget {
  const _GridScope({
    required this.width,
    required this.gutter,
    required super.child,
  });

  final double width;
  final double gutter;

  static _GridScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GridScope>();

  @override
  bool updateShouldNotify(_GridScope oldWidget) =>
      width != oldWidget.width || gutter != oldWidget.gutter;
}

/// A 6-column grid row with spacing and alignment controls.
class ApronGridRow extends StatelessWidget {
  const ApronGridRow({
    required this.children,
    this.gutter = 0,
    this.verticalGutter = 0,
    this.justify = ApronGridJustify.start,
    this.align = ApronGridAlign.top,
    this.wrap = true,
    super.key,
  });

  final List<Widget> children;
  final double gutter;
  final double verticalGutter;
  final ApronGridJustify justify;
  final ApronGridAlign align;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final rowChildren = [
          for (final child in children)
            _GridScope(width: width, gutter: gutter, child: child),
        ];
        if (!wrap) {
          final noWrapChildren = <Widget>[];
          for (var index = 0; index < rowChildren.length; index++) {
            noWrapChildren.add(rowChildren[index]);
            if (index < rowChildren.length - 1 && gutter > 0) {
              noWrapChildren.add(SizedBox(width: gutter));
            }
          }
          return Row(
            mainAxisAlignment: switch (justify) {
              ApronGridJustify.start => MainAxisAlignment.start,
              ApronGridJustify.end => MainAxisAlignment.end,
              ApronGridJustify.center => MainAxisAlignment.center,
              ApronGridJustify.spaceAround => MainAxisAlignment.spaceAround,
              ApronGridJustify.spaceBetween => MainAxisAlignment.spaceBetween,
              ApronGridJustify.spaceEvenly => MainAxisAlignment.spaceEvenly,
            },
            crossAxisAlignment: switch (align) {
              ApronGridAlign.top => CrossAxisAlignment.start,
              ApronGridAlign.middle => CrossAxisAlignment.center,
              ApronGridAlign.bottom => CrossAxisAlignment.end,
              ApronGridAlign.stretch => CrossAxisAlignment.stretch,
            },
            children: noWrapChildren,
          );
        }
        return Wrap(
          spacing: gutter,
          runSpacing: verticalGutter,
          alignment: switch (justify) {
            ApronGridJustify.start => WrapAlignment.start,
            ApronGridJustify.end => WrapAlignment.end,
            ApronGridJustify.center => WrapAlignment.center,
            ApronGridJustify.spaceAround => WrapAlignment.spaceAround,
            ApronGridJustify.spaceBetween => WrapAlignment.spaceBetween,
            ApronGridJustify.spaceEvenly => WrapAlignment.spaceEvenly,
          },
          crossAxisAlignment: switch (align) {
            ApronGridAlign.top => WrapCrossAlignment.start,
            ApronGridAlign.middle => WrapCrossAlignment.center,
            ApronGridAlign.bottom => WrapCrossAlignment.end,
            ApronGridAlign.stretch => WrapCrossAlignment.start,
          },
          children: rowChildren,
        );
      },
    );
  }
}

/// A column within an [ApronGridRow], sized from 1 to 6 grid units.
class ApronGridCol extends StatelessWidget {
  const ApronGridCol({
    required this.child,
    this.span = 6,
    this.offset = 0,
    this.xs,
    this.sm,
    this.md,
    this.lg,
    this.xl,
    super.key,
  })  : assert(span >= 0 && span <= 6),
        assert(offset >= 0 && offset <= 6);

  final Widget child;
  final int span;
  final int offset;
  final int? xs;
  final int? sm;
  final int? md;
  final int? lg;
  final int? xl;

  int _responsiveSpan(double width) {
    if (width >= 1200 && xl != null) return xl!;
    if (width >= 992 && lg != null) return lg!;
    if (width >= 768 && md != null) return md!;
    if (width >= 576 && sm != null) return sm!;
    if (xs != null) return xs!;
    return span;
  }

  @override
  Widget build(BuildContext context) {
    final scope = _GridScope.maybeOf(context);
    if (scope == null) return child;

    final currentSpan = _responsiveSpan(scope.width).clamp(0, 6);
    final unitWidth = (scope.width + scope.gutter) / 6;
    final columnWidth = unitWidth * currentSpan - scope.gutter;
    final leftOffset = (scope.width + scope.gutter) * offset / 6;
    return SizedBox(
      width: (columnWidth + leftOffset).clamp(0, scope.width),
      child: Padding(
        padding: EdgeInsets.only(left: leftOffset),
        child: SizedBox(width: columnWidth.clamp(0, scope.width), child: child),
      ),
    );
  }
}
