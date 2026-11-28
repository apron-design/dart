import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

enum ApronAvatarSize { mini, small, middle, large }

/// User avatar with text/icon fallback or a network image.
class ApronAvatar extends StatelessWidget {
  const ApronAvatar({
    this.size = ApronAvatarSize.middle,
    this.square = false,
    this.image,
    this.alt,
    this.child,
    super.key,
  });

  final ApronAvatarSize size;
  final bool square;
  final ImageProvider<Object>? image;
  final String? alt;
  final Widget? child;

  double get _dimension => switch (size) {
        ApronAvatarSize.mini => 28,
        ApronAvatarSize.small => 34,
        ApronAvatarSize.middle => 40,
        ApronAvatarSize.large => 64,
      };

  double get _fontSize => switch (size) {
        ApronAvatarSize.mini => 12,
        ApronAvatarSize.small => 14,
        ApronAvatarSize.middle => 16,
        ApronAvatarSize.large => 20,
      };

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final radius =
        square ? BorderRadius.circular(8) : BorderRadius.circular(999);
    return Semantics(
      image: image != null,
      label: alt,
      child: Container(
        width: _dimension,
        height: _dimension,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark
              ? ApronColors.neutral700
              : ApronColors.neutral200,
          borderRadius: radius,
        ),
        child: image == null
            ? Center(
                child: IconTheme(
                  data: IconThemeData(
                    color: theme.brightness == Brightness.dark
                        ? ApronColors.neutral300
                        : ApronColors.neutral600,
                    size: _dimension * 0.6,
                  ),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: theme.brightness == Brightness.dark
                          ? ApronColors.neutral300
                          : ApronColors.neutral600,
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w500,
                    ),
                    child: child ?? const Icon(Icons.person),
                  ),
                ),
              )
            : Image(
                image: image!,
                fit: BoxFit.cover,
                semanticLabel: alt,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.person,
                    size: _dimension * 0.6,
                    color: theme.brightness == Brightness.dark
                        ? ApronColors.neutral300
                        : ApronColors.neutral600,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Horizontally overlapping avatars for a group of people.
class ApronAvatarGroup extends StatelessWidget {
  const ApronAvatarGroup({
    required this.children,
    this.overlap = 12,
    super.key,
  }) : assert(overlap >= 0);

  final List<Widget> children;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return SizedBox(
      height: 68,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < children.length; index++)
            Positioned(
              left: index * (40 - overlap),
              top: 2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: theme.background,
                  shape: BoxShape.circle,
                ),
                child: children[index],
              ),
            ),
        ],
      ),
    );
  }
}
