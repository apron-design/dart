import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

/// A full-width group of connected settings or form rows.
class ApronCellGroup extends StatelessWidget {
  const ApronCellGroup({
    required this.children,
    this.title,
    super.key,
  });

  final String? title;
  final List<ApronCellItem> children;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title!,
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.backgroundElevated,
            border: Border(
              top: BorderSide(color: theme.border),
              bottom: BorderSide(color: theme.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                children[index],
                if (index < children.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child:
                        Divider(height: 1, thickness: 1, color: theme.border),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A 56px settings row with optional leading icon, description, trailing value,
/// and link affordance.
class ApronCellItem extends StatelessWidget {
  const ApronCellItem({
    required this.title,
    this.description,
    this.icon,
    this.content,
    this.link = false,
    this.onTap,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? icon;
  final Widget? content;
  final bool link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            if (icon != null) ...[
              IconTheme(
                data: IconThemeData(color: theme.textSecondary, size: 20),
                child: icon!,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: theme.text, fontSize: 14),
                  ),
                  if (description != null)
                    Text(
                      description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 11,
                          height: 1.2),
                    ),
                ],
              ),
            ),
            if (content != null) ...[
              const SizedBox(width: 12),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: content!,
                ),
              ),
            ],
            if (link) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 20, color: theme.textDisabled),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: row,
      ),
    );
  }
}
