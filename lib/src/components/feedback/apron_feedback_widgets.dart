import 'package:flutter/material.dart';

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
    if (!_visible) return const SizedBox.shrink();
    final theme = ApronDesignTheme.of(context);
    final (color, icon) = switch (widget.type) {
      ApronAlertType.info => (ApronColors.secondary500, Icons.info),
      ApronAlertType.success => (ApronColors.success, Icons.check_circle),
      ApronAlertType.warning => (ApronColors.warning, Icons.warning),
      ApronAlertType.error => (ApronColors.error, Icons.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: theme.backgroundElevated,
          border: Border.all(color: theme.border),
          borderRadius: BorderRadius.circular(6)),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
            child: Text(widget.message, style: TextStyle(color: theme.text))),
        if (widget.closable)
          IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _visible = false),
              icon: Icon(Icons.close, size: 18, color: theme.textSecondary)),
      ]),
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

class ApronSkeleton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    Widget block(double lineWidth) => Container(
        width: lineWidth,
        height: circle ? width : height,
        decoration: BoxDecoration(
            color: theme.backgroundSecondary,
            borderRadius: BorderRadius.circular(circle ? width : 4),
            shape: circle ? BoxShape.circle : BoxShape.rectangle));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < lines; i++)
        Padding(
            padding: EdgeInsets.only(bottom: i == lines - 1 ? 0 : 8),
            child: block(i == lines - 1 && lines > 1 ? width * 0.72 : width))
    ]);
  }
}

class ApronStep {
  const ApronStep({required this.title, this.description});
  final String title;
  final String? description;
}

class ApronSteps extends StatelessWidget {
  const ApronSteps({required this.steps, required this.current, super.key});
  final List<ApronStep> steps;
  final int current;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var index = 0; index < steps.length; index++)
        Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: index <= current
                        ? theme.secondary
                        : theme.backgroundSecondary,
                    shape: BoxShape.circle),
                child: Text('${index + 1}',
                    style: TextStyle(
                        color: index <= current
                            ? Colors.white
                            : theme.textSecondary,
                        fontSize: 12))),
            const SizedBox(height: 6),
            SizedBox(
                width: 66,
                child: Text(steps[index].title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color:
                            index == current ? theme.text : theme.textSecondary,
                        fontSize: 11))),
          ]),
          if (index < steps.length - 1)
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                        height: 1,
                        color:
                            index < current ? theme.secondary : theme.border))),
        ])),
    ]);
  }
}

Future<T?> showApronModal<T>(
        {required BuildContext context,
        required Widget title,
        required Widget child,
        List<Widget> actions = const []}) =>
    showDialog<T>(
      context: context,
      builder: (context) =>
          AlertDialog(title: title, content: child, actions: actions),
    );

Future<bool> showApronPopconfirm(
        {required BuildContext context,
        required String title,
        String confirmText = '确认',
        String cancelText = '取消'}) async =>
    await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(title),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(cancelText)),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(confirmText))
              ],
            )) ??
    false;

class ApronResponsiveModal {
  const ApronResponsiveModal._();
  static Future<T?> show<T>(
      {required BuildContext context,
      required Widget child,
      String? title,
      double breakpoint = 600}) {
    if (MediaQuery.sizeOf(context).width < breakpoint) {
      return showModalBottomSheet<T>(
          context: context,
          isScrollControlled: true,
          builder: (context) => SafeArea(
              child: Padding(padding: const EdgeInsets.all(20), child: child)));
    }
    return showDialog<T>(
        context: context,
        builder: (context) => AlertDialog(
            title: title == null ? null : Text(title), content: child));
  }
}

class ApronDrawer {
  const ApronDrawer._();

  static double _savedScrollOffset = 0;

  /// Opens a drawer from the left.
  ///
  /// Set [keepScrollPlace] to reopen scrollable content at its previous
  /// position. Scrollable children should use the inherited primary
  /// [ScrollController] (the default for vertical lists).
  static Future<T?> show<T>(
      {required BuildContext context,
      required Widget child,
      double width = 300,
      bool keepScrollPlace = false}) {
    if (!keepScrollPlace) _savedScrollOffset = 0;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭抽屉',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
            width: width,
            height: double.infinity,
            child: Material(
                elevation: 12,
                child: SafeArea(
                    child: _ApronDrawerScrollScope(
                        keepScrollPlace: keepScrollPlace, child: child)))),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
                      .animate(CurvedAnimation(
                          parent: animation, curve: Curves.easeOutCubic)),
              child: child),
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

class ApronMessage {
  const ApronMessage._();
  static void show(BuildContext context, String message,
      {ApronAlertType type = ApronAlertType.info}) {
    final color = switch (type) {
      ApronAlertType.info => ApronColors.secondary500,
      ApronAlertType.success => ApronColors.success,
      ApronAlertType.warning => ApronColors.warning,
      ApronAlertType.error => ApronColors.error,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating));
  }
}
