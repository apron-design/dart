import 'package:flutter/material.dart';

enum ApronSpaceAlign { start, end, center, baseline }

enum ApronSpaceOrientation { horizontal, vertical }

enum ApronSpaceSize { small, middle, large }

/// Adds consistent spacing between a list of widgets.
class ApronSpace extends StatelessWidget {
  const ApronSpace({
    required this.children,
    this.align,
    this.orientation = ApronSpaceOrientation.horizontal,
    this.size = ApronSpaceSize.middle,
    this.spacing,
    this.wrap = false,
    super.key,
  }) : assert(spacing == null || spacing >= 0);

  final List<Widget> children;
  final ApronSpaceAlign? align;
  final ApronSpaceOrientation orientation;
  final ApronSpaceSize size;
  final double? spacing;
  final bool wrap;

  double get _gap =>
      spacing ??
      switch (size) {
        ApronSpaceSize.small => 8,
        ApronSpaceSize.middle => 16,
        ApronSpaceSize.large => 24,
      };

  List<Widget> _withGaps(Axis axis) {
    final gap = SizedBox(
      width: axis == Axis.horizontal ? _gap : null,
      height: axis == Axis.vertical ? _gap : null,
    );
    return [
      for (var index = 0; index < children.length; index++) ...[
        if (index > 0) gap,
        children[index],
      ],
    ];
  }

  CrossAxisAlignment get _crossAxisAlignment => switch (align) {
        ApronSpaceAlign.start => CrossAxisAlignment.start,
        ApronSpaceAlign.end => CrossAxisAlignment.end,
        ApronSpaceAlign.center => CrossAxisAlignment.center,
        ApronSpaceAlign.baseline => CrossAxisAlignment.baseline,
        null => CrossAxisAlignment.center,
      };

  @override
  Widget build(BuildContext context) {
    if (orientation == ApronSpaceOrientation.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: align == ApronSpaceAlign.baseline
            ? CrossAxisAlignment.center
            : _crossAxisAlignment,
        children: _withGaps(Axis.vertical),
      );
    }

    if (wrap) {
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        crossAxisAlignment: switch (align) {
          ApronSpaceAlign.start => WrapCrossAlignment.start,
          ApronSpaceAlign.end => WrapCrossAlignment.end,
          ApronSpaceAlign.center ||
          ApronSpaceAlign.baseline ||
          null =>
            WrapCrossAlignment.center,
        },
        children: children,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: _crossAxisAlignment,
      textBaseline:
          align == ApronSpaceAlign.baseline ? TextBaseline.alphabetic : null,
      children: _withGaps(Axis.horizontal),
    );
  }
}
