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
    final label = content ??
        ((count ?? 0) > overflowCount ? '$overflowCount+' : '$count');
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topLeft,
      children: [
        child,
        if (show)
          Positioned(
            right: -7,
            top: -7,
            child: Align(
              alignment: Alignment.topRight,
              widthFactor: 1,
              child: Container(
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
                        style:
                            const TextStyle(color: Colors.white, fontSize: 10)),
              ),
            ),
          ),
      ],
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
    final color = widget.primary ? theme.secondary : theme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.primary
            ? theme.secondary.withValues(alpha: 0.1)
            : theme.backgroundSecondary,
        border: Border.all(
            color: widget.primary
                ? theme.secondary.withValues(alpha: 0.4)
                : theme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        DefaultTextStyle.merge(
            style: TextStyle(color: color, fontSize: 12), child: widget.child),
        if (widget.closable) ...[
          const SizedBox(width: 4),
          InkWell(
            onTap: () {
              widget.onClose?.call();
              setState(() => _visible = false);
            },
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(Icons.close, size: 14, color: color),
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
class ApronImage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final displayed = Image(
      image: image,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : SizedBox(
              width: width,
              height: height,
              child: Center(
                child: CircularProgressIndicator(
                  value: progress.expectedTotalBytes == null
                      ? null
                      : progress.cumulativeBytesLoaded /
                          progress.expectedTotalBytes!,
                ),
              ),
            ),
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: width,
        height: height,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
    if (!preview) return displayed;
    return GestureDetector(
      onTap: () {
        _previewScaleNotifier.value = 1;
        _previewTransformController.value = Matrix4.identity();
        showDialog<void>(
          context: context,
          barrierColor: Colors.black87,
          builder: (dialogContext) => Dialog.fullscreen(
            backgroundColor: Colors.transparent,
            child: Stack(children: [
              Center(
                child: InteractiveViewer(
                  transformationController: _previewTransformController,
                  minScale: 0.5,
                  maxScale: 4,
                  onInteractionUpdate: (_) {
                    _previewScaleNotifier.value =
                        _previewTransformController.value.getMaxScaleOnAxis();
                  },
                  child: Image(image: image),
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
                            onPressed: () => _changePreviewScale(context, 0.8),
                            icon: const Icon(Icons.remove, color: Colors.white),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '${(scale * 100).round()}%',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                          IconButton(
                            tooltip: '放大',
                            onPressed: () => _changePreviewScale(context, 1.25),
                            icon: const Icon(Icons.add, color: Colors.white),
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
            ]),
          ),
        );
      },
      child: displayed,
    );
  }

  static void _changePreviewScale(BuildContext context, double factor) {
    final current = _previewScaleNotifier.value;
    final next = (current * factor).clamp(0.5, 4.0);
    _previewScaleNotifier.value = next;
    _previewTransformController.value = Matrix4.identity()
      ..scaleByDouble(next, next, 1, 1);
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
    return SingleChildScrollView(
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
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 40,
                  padding: EdgeInsets.symmetric(horizontal: capsule ? 20 : 15),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: capsule && tabIndex == index
                        ? theme.text
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(capsule ? 20 : 4),
                    border: capsule || tabIndex != index
                        ? null
                        : Border(
                            bottom: BorderSide(color: theme.primary, width: 2)),
                  ),
                  child: Text(
                    tabs[tabIndex],
                    style: TextStyle(
                      color: capsule && tabIndex == index
                          ? theme.background
                          : tabIndex == index
                              ? theme.primary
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
                    if (i < items.length - 1)
                      Positioned(
                        top: 8,
                        bottom: 0,
                        child: Container(width: 1, color: theme.border),
                      ),
                    Positioned(
                      top: 5,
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
                          style: TextStyle(color: theme.text, fontSize: 14)),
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
    return barcode.BarcodeWidget(
      barcode: barcodeFormat,
      data: value,
      width: width,
      height: height,
      drawText: true,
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
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      image.moduleCount != oldDelegate.image.moduleCount;
}
