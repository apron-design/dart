import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

class ApronDockItem {
  const ApronDockItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge,
    this.enabled = true,
  });

  final Widget icon;
  final Widget? activeIcon;
  final String label;
  final String? badge;
  final bool enabled;
}

/// A liquid-glass navigation dock with a gliding, elastic selection capsule.
///
/// Use in a Scaffold's bottomNavigationBar for a fixed dock. Set
/// [fixedToBottom] to false to display it inline, as in component examples.
class ApronDock extends StatefulWidget {
  const ApronDock({
    required this.items,
    required this.currentIndex,
    required this.onChanged,
    this.fixedToBottom = true,
    this.showLabels = true,
    this.maxWidth = 520,
    super.key,
  });

  final List<ApronDockItem> items;
  final int currentIndex;
  final ValueChanged<int>? onChanged;
  final bool fixedToBottom;
  final bool showLabels;
  final double maxWidth;

  @override
  State<ApronDock> createState() => _ApronDockState();
}

class _ApronDockState extends State<ApronDock> {
  @override
  Widget build(BuildContext context) {
    assert(widget.items.length >= 2, 'ApronDock requires at least two items.');
    assert(
        widget.currentIndex >= 0 && widget.currentIndex < widget.items.length);
    final theme = ApronDesignTheme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(999);
    final dockHeight = widget.showLabels ? 68.0 : 62.0;

    final dock = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (dark ? Colors.black : ApronColors.primary700)
                .withValues(alpha: dark ? 0.40 : 0.18),
            blurRadius: 30,
            spreadRadius: -4,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: dark ? 0.09 : 0.72),
            blurRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Container(
            key: const ValueKey('apron_dock_glass'),
            height: dockHeight,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: 0.26)
                    : Colors.white.withValues(alpha: 0.94),
                width: 0.8,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        const Color(0xFF69717D).withValues(alpha: 0.58),
                        const Color(0xFF343B46).withValues(alpha: 0.72),
                        const Color(0xFF202630).withValues(alpha: 0.82),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.72),
                        const Color(0xFFF8FAFC).withValues(alpha: 0.62),
                        const Color(0xFFE9EEF5).withValues(alpha: 0.68),
                      ],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Tinted edge light gives the glass a refracted, prismatic rim.
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFFBDEFFF)
                              .withValues(alpha: dark ? 0.06 : 0.14),
                          Colors.transparent,
                          const Color(0xFFB7A7FF)
                              .withValues(alpha: dark ? 0.04 : 0.08),
                        ],
                        stops: const [0, 0.50, 1],
                      ),
                    ),
                  ),
                ),
                // A narrow specular highlight simulates a curved polished surface.
                Positioned(
                  left: 28,
                  right: 28,
                  top: 1,
                  height: 1.2,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: dark ? 0.66 : 0.86),
                            Colors.white.withValues(alpha: 0.22),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final slotWidth =
                        constraints.maxWidth / widget.items.length;
                    final foreground = theme.brightness == Brightness.dark
                        ? ApronColors.neutral100
                        : theme.primaryForeground;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          key: const ValueKey('apron_dock_active_pill'),
                          duration: const Duration(milliseconds: 620),
                          curve: Curves.elasticOut,
                          left: slotWidth * widget.currentIndex + 4,
                          top: 4,
                          bottom: 4,
                          width: slotWidth - 8,
                          child: _ActiveGlassPill(
                            color: theme.primary,
                            dark: dark,
                          ),
                        ),
                        Row(
                          children: [
                            for (var index = 0;
                                index < widget.items.length;
                                index++)
                              Expanded(
                                child: _DockItemButton(
                                  item: widget.items[index],
                                  selected: index == widget.currentIndex,
                                  showLabel: widget.showLabels,
                                  height: dockHeight,
                                  selectedColor: foreground,
                                  unselectedColor: theme.textSecondary,
                                  disabledColor: theme.textDisabled,
                                  onTap: widget.onChanged == null
                                      ? null
                                      : () => widget.onChanged!(index),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, widget.fixedToBottom ? 8 : 0),
      child: widget.fixedToBottom
          ? SafeArea(top: false, child: Center(child: dock))
          : Center(child: dock),
    );
  }
}

class _ActiveGlassPill extends StatelessWidget {
  const _ActiveGlassPill({required this.color, required this.dark});

  final Color color;
  final bool dark;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        key: const ValueKey('apron_dock_active_capsule'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, dark ? 0.24 : 0.16)!,
              color.withValues(alpha: dark ? 0.92 : 0.94),
              Color.lerp(color, Colors.black, dark ? 0.20 : 0.08)!,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: dark ? 0.32 : 0.58),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: dark ? 0.52 : 0.40),
              blurRadius: 13,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: dark ? 0.20 : 0.34),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: Colors.white.withValues(alpha: dark ? 0.42 : 0.68),
            ),
          ),
        ),
      );
}

class _DockItemButton extends StatelessWidget {
  const _DockItemButton({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.height,
    required this.selectedColor,
    required this.unselectedColor,
    required this.disabledColor,
    required this.onTap,
  });

  final ApronDockItem item;
  final bool selected;
  final bool showLabel;
  final double height;
  final Color selectedColor;
  final Color unselectedColor;
  final Color disabledColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = item.enabled && onTap != null;
    final foreground = !enabled
        ? disabledColor
        : selected
            ? selectedColor
            : unselectedColor;
    final icon = selected ? item.activeIcon ?? item.icon : item.icon;
    final content = showLabel
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _iconWithBadge(icon, foreground),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          )
        : Center(child: _iconWithBadge(icon, foreground));

    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      label: item.label,
      child: SizedBox(
        key: ValueKey('apron_dock_item_${item.label}'),
        height: height,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: enabled ? onTap : null,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }

  Widget _icon(Widget icon, Color color) => IconTheme(
        data: IconThemeData(color: color, size: 22),
        child: icon,
      );

  Widget _iconWithBadge(Widget icon, Color color) => Stack(
        clipBehavior: Clip.none,
        children: [
          _icon(icon, color),
          if (item.badge != null)
            Positioned(
              right: -11,
              top: -10,
              child: Container(
                key: ValueKey('apron_dock_badge_${item.label}'),
                constraints: const BoxConstraints(minWidth: 16),
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: ApronColors.error,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  item.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      );
}
