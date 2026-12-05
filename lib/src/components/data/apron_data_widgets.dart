import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart' as barcode;
import 'package:qr/qr.dart';

import '../../theme/apron_design_theme.dart';

final ValueNotifier<double> _previewScaleNotifier = ValueNotifier<double>(1);
final TransformationController _previewTransformController =
    TransformationController();

/// Small count, text, or dot marker displayed over a child.
class ApronBadge extends StatelessWidget {
  const ApronBadge({
    required this.child,
    this.dot = false,
    this.count,
    this.overflowCount = 99,
    this.content,
    super.key,
  });

  final Widget child;
  final bool dot;
  final int? count;
  final int overflowCount;
  final String? content;

  @override
  Widget build(BuildContext context) {
    final show = dot || content != null || (count ?? 0) > 0;
    if (!show) return child;
    final label = content ??
        ((count ?? 0) > overflowCount ? '$overflowCount+' : '$count');
    final marker = Container(
      constraints: BoxConstraints(
        minWidth: dot ? 10 : 18,
        minHeight: dot ? 10 : 18,
      ),
      padding: EdgeInsets.symmetric(horizontal: dot ? 0 : 5),
      decoration: BoxDecoration(
        color: ApronColors.error,
        shape: dot ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: dot ? null : BorderRadius.circular(10),
        border: Border.all(
            color: ApronDesignTheme.of(context).background, width: 2),
      ),
      alignment: Alignment.center,
      child: dot
          ? const SizedBox(width: 4, height: 4)
          : Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 10)),
    );
    return Align(
      alignment: Alignment.topLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topLeft,
        children: [
          child,
          Positioned(
            right: -7,
            top: -7,
            child: IgnorePointer(child: marker),
          ),
        ],
      ),
    );
  }
}

/// Themed card container.
class ApronCard extends StatelessWidget {
  const ApronCard(
      {required this.child, this.padding = EdgeInsets.zero, super.key});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.backgroundElevated,
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

class ApronCardHeader extends StatelessWidget {
  const ApronCardHeader({this.title, this.extra, this.child, super.key});
  final Widget? title;
  final Widget? extra;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.border)),
      ),
      child: Row(
        children: [
          if (title != null)
            Expanded(
                child: DefaultTextStyle.merge(
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    child: title!)),
          if (child != null) child!,
          if (extra != null) extra!,
        ],
      ),
    );
  }
}

class ApronCardBody extends StatelessWidget {
  const ApronCardBody({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: child);
}

class ApronCardFooter extends StatelessWidget {
  const ApronCardFooter({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration:
          BoxDecoration(border: Border(top: BorderSide(color: theme.border))),
      child: child,
    );
  }
}

/// Empty content placeholder.
class ApronEmpty extends StatelessWidget {
  const ApronEmpty(
      {this.description = '暂无数据', this.icon, this.action, super.key});
  final String description;
  final Widget? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 200),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme(
                data: IconThemeData(color: theme.textDisabled, size: 44),
                child: icon ?? const Icon(Icons.inbox_outlined)),
            const SizedBox(height: 10),
            Text(description,
                style: TextStyle(color: theme.textSecondary, fontSize: 14)),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}

/// Compact status or category label.
class ApronTag extends StatefulWidget {
  const ApronTag(
      {required this.child,
      this.primary = false,
      this.closable = false,
      this.onClose,
      super.key});
  final Widget child;
  final bool primary;
  final bool closable;
  final VoidCallback? onClose;

  @override
  State<ApronTag> createState() => _ApronTagState();
}

class _ApronTagState extends State<ApronTag> {
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final theme = ApronDesignTheme.of(context);
    final color = widget.primary ? theme.primaryForeground : theme.text;
    return Container(
      height: 30,
      padding: EdgeInsets.only(
        left: 12,
        right: widget.closable ? 6 : 12,
      ),
      decoration: BoxDecoration(
        color: widget.primary ? theme.primary : theme.disabledBackground,
        border: widget.primary
            ? null
            : Border.all(
                color: theme.brightness == Brightness.dark
                    ? ApronColors.neutral600
                    : theme.disabledBorder),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        DefaultTextStyle.merge(
            style: TextStyle(color: color, fontSize: 12), child: widget.child),
        if (widget.closable) ...[
          const SizedBox(width: 6),
          InkWell(
            onTap: () {
              widget.onClose?.call();
              setState(() => _visible = false);
            },
            customBorder: const CircleBorder(),
            child: SizedBox.square(
              dimension: 18,
              child: Icon(Icons.close, size: 12, color: color),
            ),
          ),
        ],
      ]),
    );
  }
}

/// Rating control or read-only rating display.
class ApronRate extends StatelessWidget {
  const ApronRate(
      {required this.value,
      this.onChanged,
      this.count = 5,
      this.allowHalf = false,
      super.key})
      : assert(count > 0);
  final double value;
  final ValueChanged<double>? onChanged;
  final int count;
  final bool allowHalf;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 1; index <= count; index++)
            GestureDetector(
              onTap:
                  onChanged == null ? null : () => onChanged!(index.toDouble()),
              onHorizontalDragUpdate: onChanged == null
                  ? null
                  : (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box == null) return;
                      final local = box.globalToLocal(details.globalPosition);
                      final unit = (local.dx / (count * 26)).clamp(0, 1);
                      final next = unit * count;
                      onChanged!(allowHalf
                          ? (next * 2).round() / 2
                          : next.roundToDouble());
                    },
              child: Icon(
                value >= index
                    ? Icons.star
                    : allowHalf && value >= index - 0.5
                        ? Icons.star_half
                        : Icons.star_border,
                color: const Color(0xFFF5A623),
                size: 24,
              ),
            ),
        ],
      );
}

/// Selectable image preview overlay with zoom and pan gestures.
class ApronImage extends StatefulWidget {
  const ApronImage(
      {required this.image,
      this.width,
      this.height,
      this.preview = false,
      this.fit = BoxFit.cover,
      super.key});
  final ImageProvider<Object> image;
  final double? width;
  final double? height;
  final bool preview;
  final BoxFit fit;

  @override
  State<ApronImage> createState() => _ApronImageState();
}

class _ApronImageState extends State<ApronImage> {
  bool _imageLoaded = false;

  @override
  void didUpdateWidget(covariant ApronImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _imageLoaded = false;
  }

  void _markImageLoaded() {
    if (_imageLoaded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_imageLoaded) setState(() => _imageLoaded = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final placeholderColor = theme.brightness == Brightness.dark
        ? const Color(0xFF3F3F46)
        : const Color(0xFFF4F4F5);
    Widget placeholder({
      required bool failed,
      double? progress,
    }) =>
        Container(
          width: widget.width,
          height: widget.height,
          color: placeholderColor,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 42,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!failed)
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 2,
                        color: theme.textDisabled,
                        backgroundColor:
                            theme.textDisabled.withValues(alpha: 0.18),
                      ),
                    Icon(
                      failed
                          ? Icons.broken_image_outlined
                          : Icons.image_outlined,
                      color: theme.textDisabled,
                      size: 24,
                    ),
                  ],
                ),
              ),
              if (!failed) ...[
                const SizedBox(height: 8),
                Text('图片加载中',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13)),
              ] else ...[
                const SizedBox(height: 8),
                Text('图片加载失败',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13)),
              ],
            ],
          ),
        );
    final displayed = SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          ColoredBox(color: placeholderColor),
          Image(
            image: widget.image,
            width: double.infinity,
            height: double.infinity,
            fit: widget.fit,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) {
                _markImageLoaded();
                return AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: child,
                );
              }
              return placeholder(failed: false);
            },
            errorBuilder: (context, error, stackTrace) =>
                placeholder(failed: true),
          ),
        ],
      ),
    );
    if (!widget.preview || !_imageLoaded) return displayed;
    return GestureDetector(
      onTap: () {
        _previewScaleNotifier.value = 1;
        _previewTransformController.value = Matrix4.identity();
        showDialog<void>(
          context: context,
          barrierColor: Colors.black87,
          builder: (dialogContext) => Dialog.fullscreen(
            backgroundColor: Colors.transparent,
            child: Builder(builder: (dialogContext) {
              var viewportSize = Size.zero;
              var gestureStartScale = 1.0;
              var gesturePan = Offset.zero;
              return Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final viewport = Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        );
                        viewportSize = viewport;
                        return InteractiveViewer(
                          transformationController: _previewTransformController,
                          constrained: false,
                          clipBehavior: Clip.none,
                          boundaryMargin: EdgeInsets.symmetric(
                            horizontal: viewport.width,
                            vertical: viewport.height,
                          ),
                          // The controller matrix already scales around the
                          // viewport center; a RenderTransform alignment here
                          // would apply a second, platform-sensitive offset.
                          alignment: null,
                          minScale: 0.5,
                          maxScale: 6,
                          onInteractionStart: (_) {
                            final matrix = _previewTransformController.value;
                            gestureStartScale = matrix.getMaxScaleOnAxis();
                            gesturePan = _previewPan(matrix, viewport);
                          },
                          onInteractionUpdate: (details) {
                            final scale = (gestureStartScale * details.scale)
                                .clamp(0.5, 6.0);
                            gesturePan += details.focalPointDelta;
                            _previewTransformController.value =
                                _previewTransform(scale, gesturePan, viewport);
                            _previewScaleNotifier.value = scale;
                          },
                          child: SizedBox.fromSize(
                            size: viewport,
                            child: Center(
                              child: Image(
                                image: widget.image,
                                width: viewport.width,
                                height: viewport.height,
                                fit: BoxFit.contain,
                                alignment: Alignment.center,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  final value =
                                      progress.expectedTotalBytes == null
                                          ? null
                                          : progress.cumulativeBytesLoaded /
                                              progress.expectedTotalBytes!;
                                  return SizedBox.fromSize(
                                    size: viewport,
                                    child: ColoredBox(
                                      color: Colors.black54,
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircularProgressIndicator(
                                              value: value,
                                              color: Colors.white70,
                                              backgroundColor: Colors.white24,
                                            ),
                                            const SizedBox(height: 12),
                                            const Text('图片加载中',
                                                style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 13)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ValueListenableBuilder<double>(
                          valueListenable: _previewScaleNotifier,
                          builder: (context, scale, _) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: '缩小',
                                onPressed: () {
                                  final next = _nextPreviewScale(
                                      _previewScaleNotifier.value, -1);
                                  _previewScaleNotifier.value = next;
                                  _previewTransformController.value =
                                      _previewTransform(
                                          next, gesturePan, viewportSize);
                                },
                                icon: const Icon(Icons.remove,
                                    color: Colors.white),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '${(scale * 100).round()}%',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
                                ),
                              ),
                              IconButton(
                                tooltip: '放大',
                                onPressed: () {
                                  final next = _nextPreviewScale(
                                      _previewScaleNotifier.value, 1);
                                  _previewScaleNotifier.value = next;
                                  _previewTransformController.value =
                                      _previewTransform(
                                          next, gesturePan, viewportSize);
                                },
                                icon:
                                    const Icon(Icons.add, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                      right: 16,
                      top: 16,
                      child: IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close, color: Colors.white))),
                ],
              );
            }),
          ),
        );
      },
      child: displayed,
    );
  }

  static double _nextPreviewScale(double current, int direction) {
    const step = 0.2;
    final relativeStep = (current - 1) / step;
    final nextIndex = direction > 0
        ? (relativeStep + 1e-6).floor() + 1
        : (relativeStep - 1e-6).ceil() - 1;
    return (1 + nextIndex * step).clamp(0.5, 6.0);
  }

  static Offset _previewPan(Matrix4 matrix, Size viewport) {
    final scale = matrix.getMaxScaleOnAxis();
    return Offset(
      matrix.storage[12] - viewport.width / 2 * (1 - scale),
      matrix.storage[13] - viewport.height / 2 * (1 - scale),
    );
  }

  static Matrix4 _previewTransform(double scale, Offset pan, Size viewport) {
    final centerX = viewport.width / 2;
    final centerY = viewport.height / 2;
    return Matrix4.identity()
      ..translateByDouble(centerX + pan.dx, centerY + pan.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-centerX, -centerY, 0, 1);
  }
}

/// Simple anchored popover shown when its trigger is tapped.
class ApronPopover extends StatelessWidget {
  const ApronPopover(
      {required this.child,
      required this.content,
      this.label = '更多信息',
      super.key});
  final Widget child;
  final Widget content;
  final String label;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
        tooltip: label,
        itemBuilder: (context) =>
            [PopupMenuItem<void>(enabled: false, child: content)],
        child: child,
      );
}

/// Hover/tap tooltip wrapper.
class ApronTooltip extends StatelessWidget {
  const ApronTooltip({required this.message, required this.child, super.key});
  final String message;
  final Widget child;
  @override
  Widget build(BuildContext context) => Tooltip(message: message, child: child);
}

/// Basic selectable tabs.
class ApronTabs extends StatelessWidget {
  const ApronTabs(
      {required this.tabs,
      required this.index,
      required this.onChanged,
      this.capsule = false,
      super.key});
  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  final bool capsule;
  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return const SizedBox.shrink();
    final theme = ApronDesignTheme.of(context);
    return Container(
      width: double.infinity,
      decoration: capsule
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: theme.border)),
            ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var tabIndex = 0; tabIndex < tabs.length; tabIndex++)
              Padding(
                padding: EdgeInsets.only(right: capsule ? 4 : 0),
                child: InkWell(
                  onTap: () => onChanged(tabIndex),
                  borderRadius: BorderRadius.circular(capsule ? 20 : 4),
                  splashFactory: NoSplash.splashFactory,
                  overlayColor:
                      const WidgetStatePropertyAll(Colors.transparent),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 40,
                    padding:
                        EdgeInsets.symmetric(horizontal: capsule ? 20 : 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: capsule && tabIndex == index
                          ? theme.text
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(capsule ? 20 : 4),
                    ),
                    child: Text(
                      tabs[tabIndex],
                      style: TextStyle(
                        color: capsule && tabIndex == index
                            ? theme.background
                            : tabIndex == index
                                ? theme.text
                                : theme.textDisabled,
                        fontWeight: tabIndex == index
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ApronTimelineItem {
  const ApronTimelineItem({required this.title, this.subtitle, this.color});
  final String title;
  final String? subtitle;
  final Color? color;
}

/// Vertical timeline of labeled events.
class ApronTimeline extends StatelessWidget {
  const ApronTimeline({required this.items, super.key});
  final List<ApronTimelineItem> items;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < items.length; i++)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 24,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    if (items.length > 1)
                      if (i == 0)
                        Positioned(
                          top: 10,
                          bottom: 0,
                          child: Container(width: 1, color: theme.border),
                        )
                      else if (i == items.length - 1)
                        Positioned(
                          top: 0,
                          height: 10,
                          child: Container(width: 1, color: theme.border),
                        )
                      else
                        Positioned(
                          top: 0,
                          bottom: 0,
                          child: Container(width: 1, color: theme.border),
                        ),
                    Positioned(
                      // The title uses a 20px first line, so center the 6px
                      // node on that line (rather than on a multi-line title).
                      top: 7,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: items[i].color ?? theme.borderHover,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].title,
                          style: TextStyle(
                              color: theme.text, fontSize: 14, height: 1.4)),
                      if (items[i].subtitle != null)
                        Text(items[i].subtitle!,
                            style: TextStyle(
                                color: theme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    ]);
  }
}

/// Lightweight linear barcode representation for local previews.
enum ApronBarcodeFormat { upca, upce, ean13, ean8, code128, code39 }

class ApronBarcode extends StatelessWidget {
  const ApronBarcode(
      {this.value = 'APRONDESIGN',
      this.format = ApronBarcodeFormat.code128,
      this.width = 220,
      this.height = 72,
      super.key});
  final String value;
  final ApronBarcodeFormat format;
  final double width;
  final double height;
  @override
  Widget build(BuildContext context) {
    final barcodeFormat = switch (format) {
      ApronBarcodeFormat.upca => barcode.Barcode.upcA(),
      ApronBarcodeFormat.upce => barcode.Barcode.upcE(),
      ApronBarcodeFormat.ean13 => barcode.Barcode.ean13(),
      ApronBarcodeFormat.ean8 => barcode.Barcode.ean8(),
      ApronBarcodeFormat.code128 => barcode.Barcode.code128(),
      ApronBarcodeFormat.code39 => barcode.Barcode.code39(),
    };
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ColoredBox(
        key: const ValueKey('apron_barcode_white_surface'),
        color: Colors.white,
        child: barcode.BarcodeWidget(
          barcode: barcodeFormat,
          data: value,
          width: width,
          height: height,
          color: Colors.black,
          backgroundColor: Colors.white,
          drawText: true,
          style: const TextStyle(color: Colors.black),
        ),
      ),
    );
  }
}

/// QR Code renderer for two-dimensional codes.
class ApronQrCode extends StatelessWidget {
  const ApronQrCode({
    required this.value,
    this.size = 220,
    super.key,
  });

  final String value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode(4, QrErrorCorrectLevel.M)..addData(value);
    final qrImage = QrImage(qrCode);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _QrPainter(qrImage)),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.image);
  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final moduleSize = size.width / (image.moduleCount + 8);
    final paint = Paint()..color = Colors.black;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (image.isDark(row, column)) {
          canvas.drawRect(
            Rect.fromLTWH((column + 4) * moduleSize, (row + 4) * moduleSize,
                moduleSize, moduleSize),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) {
    if (image.moduleCount != oldDelegate.image.moduleCount) return true;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (image.isDark(row, column) !=
            oldDelegate.image.isDark(row, column)) {
          return true;
        }
      }
    }
    return false;
  }
}
