import 'package:flutter/material.dart';

import '../button/apron_button.dart';
import '../../theme/apron_design_theme.dart';

enum ApronAlertType { info, success, warning, error }

class ApronAlert extends StatefulWidget {
  const ApronAlert(
      {required this.message,
      this.type = ApronAlertType.info,
      this.closable = false,
      super.key});
  final String message;
  final ApronAlertType type;
  final bool closable;
  @override
  State<ApronAlert> createState() => _ApronAlertState();
}

class _ApronAlertState extends State<ApronAlert> {
  bool _visible = true;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final (color, icon) = switch (widget.type) {
      ApronAlertType.info => (ApronColors.secondary500, Icons.info),
      ApronAlertType.success => (ApronColors.success, Icons.check_circle),
      ApronAlertType.warning => (ApronColors.warning, Icons.warning),
      ApronAlertType.error => (ApronColors.error, Icons.error),
    };
    final alert = Container(
      key: const ValueKey('alert'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: theme.backgroundElevated,
          border: Border.all(color: theme.border),
          borderRadius: BorderRadius.circular(6)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
            child: Text(widget.message, style: TextStyle(color: theme.text))),
        if (widget.closable)
          InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _visible = false),
              child: SizedBox(
                width: 24,
                height: 20,
                child: Icon(Icons.close, size: 18, color: theme.textSecondary),
              )),
      ]),
    );
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        ),
        child: _visible ? alert : const SizedBox.shrink(key: ValueKey('empty')),
      ),
    );
  }
}

class ApronSpin extends StatelessWidget {
  const ApronSpin({this.loading = true, this.tip, this.child, super.key});
  final bool loading;
  final String? tip;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    if (!loading) return child ?? const SizedBox.shrink();
    final theme = ApronDesignTheme.of(context);
    final indicator = Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: theme.secondary)),
      if (tip != null) ...[
        const SizedBox(height: 8),
        Text(tip!, style: TextStyle(color: theme.textSecondary))
      ],
    ]);
    if (child == null) return Center(child: indicator);
    return Stack(alignment: Alignment.center, children: [
      child!,
      Positioned.fill(
          child: ColoredBox(color: theme.background.withValues(alpha: 0.65))),
      indicator
    ]);
  }
}

/// General-purpose pull-to-refresh wrapper for a vertical scrollable.
///
/// [child] should contain a vertical scrollable (for example a [ListView]);
/// the refresh indicator follows Flutter's standard overscroll behavior.
class ApronPullDownRefresh extends StatelessWidget {
  const ApronPullDownRefresh({
    required this.onRefresh,
    required this.child,
    this.color,
    this.backgroundColor,
    this.displacement = 40,
    this.edgeOffset = 0,
    this.triggerMode = RefreshIndicatorTriggerMode.onEdge,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;
  final Color? backgroundColor;
  final double displacement;
  final double edgeOffset;
  final RefreshIndicatorTriggerMode triggerMode;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color ?? theme.secondary,
      backgroundColor: backgroundColor ?? theme.backgroundElevated,
      displacement: displacement,
      edgeOffset: edgeOffset,
      triggerMode: triggerMode,
      child: child,
    );
  }
}

class ApronSkeleton extends StatefulWidget {
  const ApronSkeleton(
      {this.width = double.infinity,
      this.height = 16,
      this.circle = false,
      this.lines = 1,
      super.key});
  final double width;
  final double height;
  final bool circle;
  final int lines;

  @override
  State<ApronSkeleton> createState() => _ApronSkeletonState();
}

class _ApronSkeletonState extends State<ApronSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final baseColor = theme.backgroundSecondary;
    final softHighlight = Color.lerp(
      baseColor,
      Colors.white,
      theme.brightness == Brightness.dark ? 0.10 : 0.42,
    )!;
    final highlightColor = Color.lerp(
      baseColor,
      Colors.white,
      theme.brightness == Brightness.dark ? 0.18 : 0.62,
    )!;
    Widget block({double? widthFactor}) => FractionallySizedBox(
        widthFactor: widthFactor,
        alignment: Alignment.centerLeft,
        child: Container(
            width: widget.width,
            height: widget.circle ? widget.width : widget.height,
            decoration: BoxDecoration(
                color: baseColor,
                borderRadius: widget.circle ? null : BorderRadius.circular(4),
                shape: widget.circle ? BoxShape.circle : BoxShape.rectangle)));
    final skeleton = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < widget.lines; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == widget.lines - 1 ? 0 : 8),
            child: block(
                widthFactor:
                    i == widget.lines - 1 && widget.lines > 1 ? 0.72 : null),
          ),
      ],
    );
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final progress = _controller.value;
          return LinearGradient(
            // A wider, low-contrast diagonal band reads as a soft sheen rather
            // than a hard-edged horizontal stripe.
            begin: Alignment(-1.8 + progress * 3.6, -1.8),
            end: Alignment(-0.8 + progress * 3.6, -0.8),
            colors: [
              baseColor,
              baseColor,
              softHighlight,
              highlightColor,
              softHighlight,
              baseColor,
            ],
            stops: const [0, 0.28, 0.42, 0.5, 0.58, 0.76],
          ).createShader(bounds);
        },
        child: child,
      ),
      child: skeleton,
    );
  }
}

enum ApronStepStatus { completed, current, pending }

enum ApronStepLabelPlacement { top, bottom, both }

class ApronStep {
  const ApronStep(
      {required this.title,
      this.subtitle,
      this.description,
      this.status,
      this.width});
  final String title;
  final String? subtitle;

  /// Retained as an alias for content written against the earlier Flutter API.
  final String? description;
  final ApronStepStatus? status;
  final double? width;
}

class ApronSteps extends StatelessWidget {
  const ApronSteps(
      {this.steps = const [],
      this.items,
      this.current = 0,
      this.labelPlacement = ApronStepLabelPlacement.bottom,
      super.key});

  /// `items` matches React's API; [steps] remains supported for compatibility.
  final List<ApronStep> steps;
  final List<ApronStep>? items;
  final int current;
  final ApronStepLabelPlacement labelPlacement;

  List<ApronStep> get _items => items ?? steps;

  ApronStepStatus _statusAt(int index) {
    final item = _items[index];
    if (item.status != null) return item.status!;
    if (index < current) return ApronStepStatus.completed;
    if (index == current) return ApronStepStatus.current;
    return ApronStepStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final data = _items;
    if (data.isEmpty) return const SizedBox.shrink();
    final theme = ApronDesignTheme.of(context);
    final completed = theme.brightness == Brightness.dark
        ? ApronColors.success
        : const Color(0xFF16A34A);
    final currentColor = theme.brightness == Brightness.dark
        ? ApronColors.neutral300
        : ApronColors.primary500;
    final pending = theme.brightness == Brightness.dark
        ? ApronColors.neutral600
        : ApronColors.neutral300;
    final pendingText = theme.brightness == Brightness.dark
        ? ApronColors.neutral500
        : ApronColors.neutral400;

    Widget labelFor(int index, {required bool top}) {
      final item = data[index];
      final label = labelPlacement == ApronStepLabelPlacement.both
          ? top
              ? item.title
              : item.subtitle ?? item.description ?? ''
          : item.title;
      final status = _statusAt(index);
      final labelColor = switch (status) {
        ApronStepStatus.completed => completed,
        ApronStepStatus.current => currentColor,
        ApronStepStatus.pending => pendingText,
      };
      return SizedBox(
        width: 88,
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: labelColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    Widget iconFor(ApronStepStatus status) {
      switch (status) {
        case ApronStepStatus.completed:
          return Container(
            width: 25,
            height: 25,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: completed, shape: BoxShape.circle),
            child: const Icon(Icons.check, color: Colors.white, size: 17),
          );
        case ApronStepStatus.current:
          return SizedBox(
            width: 25,
            height: 25,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                    color: theme.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: currentColor, width: 2)),
              ),
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: currentColor, shape: BoxShape.circle)),
              for (final point in const [
                Alignment.topCenter,
                Alignment.bottomCenter,
                Alignment.centerLeft,
                Alignment.centerRight,
              ])
                Align(
                  alignment: point,
                  child: Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                          color: currentColor, shape: BoxShape.circle)),
                ),
            ]),
          );
        case ApronStepStatus.pending:
          return Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: theme.background,
                shape: BoxShape.circle,
                border: Border.all(color: pending, width: 2)),
            child: Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: pending, shape: BoxShape.circle)),
          );
      }
    }

    Widget connector(int index) {
      final status = _statusAt(index);
      final nextStatus = _statusAt(index + 1);
      final gradient = switch ((status, nextStatus)) {
        (ApronStepStatus.completed, ApronStepStatus.completed) =>
          LinearGradient(colors: [completed, completed]),
        (ApronStepStatus.completed, ApronStepStatus.current) =>
          LinearGradient(colors: [completed, currentColor]),
        (ApronStepStatus.current, ApronStepStatus.pending) =>
          LinearGradient(colors: [currentColor, pending]),
        _ => LinearGradient(colors: [pending, pending]),
      };
      return Expanded(
        child: Container(
          height: 4,
          decoration: BoxDecoration(gradient: gradient),
        ),
      );
    }

    Widget buildStep(int index) {
      final status = _statusAt(index);
      final step = data[index];
      return Semantics(
        label: '${step.title}，${switch (status) {
          ApronStepStatus.completed => '已完成',
          ApronStepStatus.current => '当前步骤',
          ApronStepStatus.pending => '未开始',
        }}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (labelPlacement != ApronStepLabelPlacement.bottom)
              Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: labelFor(index, top: true)),
            Row(children: [
              iconFor(status),
              if (index < data.length - 1) connector(index),
            ]),
            if (labelPlacement != ApronStepLabelPlacement.top)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: labelFor(index, top: false)),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < data.length; index++)
          if (data[index].width != null)
            SizedBox(width: data[index].width, child: buildStep(index))
          else
            Expanded(child: buildStep(index)),
      ],
    );
  }
}

enum ApronPopconfirmPlacement { top, bottom }

class ApronPopconfirm extends StatefulWidget {
  const ApronPopconfirm({
    required this.title,
    required this.child,
    this.content,
    this.confirmText = '确定',
    this.cancelText = '取消',
    this.onConfirm,
    this.onCancel,
    this.placement = ApronPopconfirmPlacement.top,
    this.danger = false,
    super.key,
  });

  final String title;
  final String? content;
  final Widget child;
  final String confirmText;
  final String cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final ApronPopconfirmPlacement placement;
  final bool danger;

  @override
  State<ApronPopconfirm> createState() => _ApronPopconfirmState();
}

class _ApronPopconfirmState extends State<ApronPopconfirm> {
  static _ApronPopconfirmState? _active;
  final GlobalKey _panelKey = GlobalKey();
  OverlayEntry? _entry;
  double? _measuredPanelHeight;

  bool get _isOpen => _entry != null;

  void _toggle() {
    if (_isOpen) {
      _close();
      return;
    }
    _active?._close();
    _active = this;
    _entry = OverlayEntry(builder: _buildOverlay);
    Overlay.of(context).insert(_entry!);
    setState(() {});
  }

  void _close() {
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
    if (identical(_active, this)) _active = null;
    if (mounted) setState(() {});
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final theme = ApronDesignTheme.of(context);
    return Positioned.fill(
      child: LayoutBuilder(builder: (context, constraints) {
        final target = this.context.findRenderObject();
        if (target is! RenderBox) {
          return const SizedBox.shrink();
        }
        final targetRect = target.localToGlobal(Offset.zero) & target.size;
        final viewport = MediaQuery.sizeOf(overlayContext);
        const edge = 12.0;
        const arrowHeight = 8.0;
        final panelWidth = (viewport.width - edge * 2).clamp(0.0, 300.0);
        final panelHeight = _measuredPanelHeight ?? 152.0;
        final popupHeight = panelHeight + arrowHeight;
        final aboveRoom = targetRect.top - edge;
        final belowRoom = viewport.height - targetRect.bottom - edge;
        var placeAbove = widget.placement == ApronPopconfirmPlacement.top;
        if (placeAbove && aboveRoom < popupHeight && belowRoom > aboveRoom) {
          placeAbove = false;
        } else if (!placeAbove &&
            belowRoom < popupHeight &&
            aboveRoom > belowRoom) {
          placeAbove = true;
        }
        final left = (targetRect.center.dx - panelWidth / 2)
            .clamp(edge, viewport.width - edge - panelWidth);
        final preferredTop = placeAbove
            ? targetRect.top - popupHeight - 4
            : targetRect.bottom + 4;
        final top = preferredTop.clamp(
          edge,
          (viewport.height - edge - popupHeight).clamp(edge, viewport.height),
        );
        final arrowLeft =
            (targetRect.center.dx - left - 8).clamp(18.0, panelWidth - 34);
        final panel = Container(
          key: _panelKey,
          width: panelWidth,
          constraints: BoxConstraints(
              maxHeight: viewport.height - edge * 2 - arrowHeight),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: BoxDecoration(
            color: theme.backgroundElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.title,
                    style: TextStyle(
                        color: theme.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                if (widget.content != null) ...[
                  const SizedBox(height: 10),
                  Text(widget.content!,
                      style: TextStyle(color: theme.text, fontSize: 14)),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ApronButton(
                      size: ApronButtonSize.sm,
                      variant: ApronButtonVariant.standard,
                      onPressed: () {
                        _close();
                        widget.onCancel?.call();
                      },
                      child: Text(widget.cancelText),
                    ),
                    const SizedBox(width: 8),
                    ApronButton(
                      size: ApronButtonSize.sm,
                      variant: ApronButtonVariant.primary,
                      danger: widget.danger,
                      onPressed: () {
                        _close();
                        widget.onConfirm?.call();
                      },
                      child: Text(widget.confirmText),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final render = _panelKey.currentContext?.findRenderObject();
          if (render is RenderBox &&
              (_measuredPanelHeight == null ||
                  (_measuredPanelHeight! - render.size.height).abs() > .5)) {
            _measuredPanelHeight = render.size.height;
            _entry?.markNeedsBuild();
          }
        });
        return Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: left,
              top: top,
              width: panelWidth,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!placeAbove) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: arrowLeft),
                          child: _arrow(theme.backgroundElevated, top: false),
                        ),
                      ),
                      panel,
                    ] else ...[
                      panel,
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: arrowLeft),
                          child: _arrow(theme.backgroundElevated, top: true),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _arrow(Color color, {required bool top}) => SizedBox(
        width: 16,
        height: 8,
        child: CustomPaint(painter: _ApronPopconfirmArrowPainter(color, top)),
      );

  @override
  void dispose() {
    if (identical(_active, this)) _active = null;
    _entry?.remove();
    _entry?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.opaque,
        onPointerUp: (_) => _toggle(),
        child: widget.child,
      );
}

class _ApronPopconfirmArrowPainter extends CustomPainter {
  const _ApronPopconfirmArrowPainter(this.color, this.pointsDown);
  final Color color;
  final bool pointsDown;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, pointsDown ? 0 : size.height)
      ..lineTo(size.width / 2, pointsDown ? size.height : 0)
      ..lineTo(size.width, pointsDown ? 0 : size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ApronPopconfirmArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pointsDown != pointsDown;
}

enum ApronDrawerPlacement { left, right, top, bottom }

typedef ApronDrawerAction = void Function(BuildContext context);

class ApronDrawer {
  const ApronDrawer._();

  static double _savedScrollOffset = 0;

  /// Opens an edge drawer. [barrierDismissible] controls whether tapping the
  /// scrim closes it. Top/bottom drawers can show compact header actions.
  ///
  /// Set [keepScrollPlace] to reopen scrollable content at its previous
  /// position. Scrollable children should use the inherited primary
  /// [ScrollController] (the default for vertical lists).
  static Future<T?> show<T>(
      {required BuildContext context,
      required Widget child,
      ApronDrawerPlacement placement = ApronDrawerPlacement.bottom,
      String? title,
      String? leadingButtonText,
      ApronDrawerAction? onLeadingPressed,
      String? trailingButtonText,
      ApronDrawerAction? onTrailingPressed,
      bool barrierDismissible = true,
      double width = 300,
      double? height,
      bool keepScrollPlace = false}) {
    if (!keepScrollPlace) _savedScrollOffset = 0;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: '关闭抽屉',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) {
        final isVertical = placement == ApronDrawerPlacement.top ||
            placement == ApronDrawerPlacement.bottom;
        final alignment = switch (placement) {
          ApronDrawerPlacement.left => Alignment.centerLeft,
          ApronDrawerPlacement.right => Alignment.centerRight,
          ApronDrawerPlacement.top => Alignment.topCenter,
          ApronDrawerPlacement.bottom => Alignment.bottomCenter,
        };
        final shape = RoundedRectangleBorder(
          borderRadius: switch (placement) {
            ApronDrawerPlacement.left =>
              const BorderRadius.horizontal(right: Radius.circular(20)),
            ApronDrawerPlacement.right =>
              const BorderRadius.horizontal(left: Radius.circular(20)),
            ApronDrawerPlacement.top =>
              const BorderRadius.vertical(bottom: Radius.circular(20)),
            ApronDrawerPlacement.bottom =>
              const BorderRadius.vertical(top: Radius.circular(20)),
          },
        );
        return SizedBox.expand(
          child: Align(
            key: const ValueKey('apron_drawer_panel'),
            alignment: alignment,
            child: ConstrainedBox(
              constraints: height == null && isVertical
                  ? BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.78)
                  : const BoxConstraints(),
              child: SizedBox(
                key: const ValueKey('apron_drawer_surface'),
                width: isVertical ? double.infinity : width,
                height: isVertical ? height : double.infinity,
                child: Material(
                  elevation: 12,
                  color: ApronDesignTheme.of(context).backgroundElevated,
                  shape: shape,
                  clipBehavior: Clip.antiAlias,
                  child: SafeArea(
                    top: !isVertical || placement == ApronDrawerPlacement.top,
                    bottom:
                        !isVertical || placement == ApronDrawerPlacement.bottom,
                    left: placement == ApronDrawerPlacement.right,
                    right: placement == ApronDrawerPlacement.left,
                    child: Column(
                      mainAxisSize: height == null && isVertical
                          ? MainAxisSize.min
                          : MainAxisSize.max,
                      children: [
                        if (title != null ||
                            leadingButtonText != null ||
                            trailingButtonText != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                12,
                                placement == ApronDrawerPlacement.bottom
                                    ? 12
                                    : 8,
                                12,
                                8),
                            child: Row(
                              children: [
                                if (isVertical && leadingButtonText != null)
                                  ApronButton(
                                    size: ApronButtonSize.sm,
                                    variant: ApronButtonVariant.standard,
                                    onPressed: onLeadingPressed == null
                                        ? null
                                        : () => onLeadingPressed(context),
                                    child: Text(leadingButtonText),
                                  )
                                else if (isVertical && title != null)
                                  const SizedBox(width: 64),
                                Expanded(
                                  child: Text(title ?? '',
                                      textAlign: isVertical
                                          ? TextAlign.center
                                          : TextAlign.left,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color:
                                              ApronDesignTheme.of(context).text,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600)),
                                ),
                                if (isVertical && trailingButtonText != null)
                                  ApronButton(
                                    size: ApronButtonSize.sm,
                                    onPressed: onTrailingPressed == null
                                        ? null
                                        : () => onTrailingPressed(context),
                                    child: Text(trailingButtonText),
                                  )
                                else if (isVertical && title != null)
                                  const SizedBox(width: 64),
                              ],
                            ),
                          ),
                        if (height == null && isVertical)
                          Flexible(
                            fit: FlexFit.loose,
                            child: _ApronDrawerScrollScope(
                              keepScrollPlace: keepScrollPlace,
                              child: child,
                            ),
                          )
                        else
                          Expanded(
                            child: _ApronDrawerScrollScope(
                              keepScrollPlace: keepScrollPlace,
                              child: isVertical
                                  ? child
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: child,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          SlideTransition(
              position: Tween<Offset>(
                      begin: switch (placement) {
                        ApronDrawerPlacement.left => const Offset(-1, 0),
                        ApronDrawerPlacement.right => const Offset(1, 0),
                        ApronDrawerPlacement.top => const Offset(0, -1),
                        ApronDrawerPlacement.bottom => const Offset(0, 1),
                      },
                      end: Offset.zero)
                  .animate(CurvedAnimation(
                      parent: animation, curve: Curves.easeOutCubic)),
              child: child),
    );
  }
}

enum ApronActionSheetItemType { menu, link }

@immutable
class ApronActionSheetItem {
  const ApronActionSheetItem({
    required this.title,
    this.type = ApronActionSheetItemType.menu,
    this.icon,
    this.destructive = false,
    this.onPressed,
  });

  final String title;
  final ApronActionSheetItemType type;
  final IconData? icon;
  final bool destructive;
  final VoidCallback? onPressed;
}

/// Presents menu and link actions in a content-sized bottom drawer.
class ApronActionSheet {
  const ApronActionSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required List<ApronActionSheetItem> items,
    String cancelText = '取消',
    VoidCallback? onCancel,
  }) {
    final theme = ApronDesignTheme.of(context);
    return ApronDrawer.show<T>(
      context: context,
      placement: ApronDrawerPlacement.bottom,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.backgroundSecondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      _ApronActionSheetRow(
                        item: items[index],
                        onTap: () {
                          Navigator.of(context).pop<T>();
                          items[index].onPressed?.call();
                        },
                      ),
                      if (index < items.length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: theme.border,
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.backgroundSecondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _ApronActionSheetRow(
                  item: ApronActionSheetItem(title: cancelText),
                  onTap: () {
                    Navigator.of(context).pop<T>();
                    onCancel?.call();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApronActionSheetRow extends StatelessWidget {
  const _ApronActionSheetRow({required this.item, required this.onTap});

  final ApronActionSheetItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final foreground = item.destructive ? theme.danger : theme.text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.zero,
        highlightColor: theme.secondary.withValues(alpha: 0.12),
        splashColor: theme.secondary.withValues(alpha: 0.16),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icon != null) ...[
                    Icon(item.icon, size: 20, color: foreground),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: foreground, fontSize: 16),
                  ),
                  if (item.type == ApronActionSheetItemType.link) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.open_in_new,
                        size: 16, color: theme.textSecondary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ApronDrawerScrollScope extends StatefulWidget {
  const _ApronDrawerScrollScope({
    required this.keepScrollPlace,
    required this.child,
  });

  final bool keepScrollPlace;
  final Widget child;

  @override
  State<_ApronDrawerScrollScope> createState() =>
      _ApronDrawerScrollScopeState();
}

class _ApronDrawerScrollScopeState extends State<_ApronDrawerScrollScope> {
  late final ScrollController _controller = ScrollController(
    initialScrollOffset:
        widget.keepScrollPlace ? ApronDrawer._savedScrollOffset : 0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
        controller: _controller,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (widget.keepScrollPlace && notification.depth == 0) {
              ApronDrawer._savedScrollOffset = notification.metrics.pixels;
            }
            return false;
          },
          child: widget.child,
        ),
      );
}
