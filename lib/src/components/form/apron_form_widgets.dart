import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../button/apron_button.dart';
import '../feedback/apron_feedback_widgets.dart';
import '../../theme/apron_design_theme.dart';

class ApronForm extends StatelessWidget {
  const ApronForm(
      {required this.child, this.onChanged, this.autovalidateMode, super.key});
  final Widget child;
  final VoidCallback? onChanged;
  final AutovalidateMode? autovalidateMode;
  @override
  Widget build(BuildContext context) => Form(
      onChanged: onChanged, autovalidateMode: autovalidateMode, child: child);
}

class ApronCheckbox extends StatelessWidget {
  const ApronCheckbox(
      {required this.value,
      required this.onChanged,
      this.label,
      this.enabled = true,
      this.labelClickable = false,
      this.indeterminate = false,
      super.key});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final bool enabled;
  final bool labelClickable;
  final bool indeterminate;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final active = enabled && onChanged != null;
    final foreground = !active
        ? (theme.brightness == Brightness.dark
            ? ApronColors.neutral600
            : ApronColors.neutral400)
        : theme.brightness == Brightness.dark
            ? ApronColors.primary200
            : ApronColors.primary500;
    final hiddenNativeMarkColor = active
        ? ApronColors.success
        : indeterminate || !value
            ? (theme.brightness == Brightness.dark
                ? ApronColors.neutral800
                : ApronColors.neutral100)
            : (theme.brightness == Brightness.dark
                ? ApronColors.neutral700
                : ApronColors.neutral200);
    final control = InkWell(
      onTap: !active ? null : () => onChanged!(indeterminate ? true : !value),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Transform.scale(
            scale: 1.4,
            child: IgnorePointer(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Checkbox(
                    value: indeterminate ? null : value,
                    tristate: indeterminate,
                    onChanged:
                        active ? (v) => onChanged?.call(v ?? false) : null,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: !active
                          ? (theme.brightness == Brightness.dark
                              ? ApronColors.neutral700
                              : ApronColors.neutral200)
                          : theme.brightness == Brightness.dark
                              ? ApronColors.neutral600
                              : ApronColors.neutral300,
                      width: 1.5,
                    ),
                    fillColor: WidgetStateProperty.resolveWith((states) {
                      if (indeterminate && active) return ApronColors.success;
                      if (states.contains(WidgetState.disabled)) {
                        return states.contains(WidgetState.selected)
                            ? (theme.brightness == Brightness.dark
                                ? ApronColors.neutral700
                                : ApronColors.neutral200)
                            : (theme.brightness == Brightness.dark
                                ? ApronColors.neutral800
                                : ApronColors.neutral100);
                      }
                      return states.contains(WidgetState.selected)
                          ? ApronColors.success
                          : (theme.brightness == Brightness.dark
                              ? ApronColors.neutral800
                              : Colors.white);
                    }),
                    checkColor: hiddenNativeMarkColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  if (value || indeterminate)
                    Icon(
                      indeterminate ? Icons.remove : Icons.check,
                      size: 12,
                      color: active ? Colors.white : ApronColors.neutral400,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final alignedControl = label == null
        ? control
        : Transform.translate(
            offset: const Offset(0, -10),
            child: control,
          );
    return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          alignedControl,
          if (label != null) ...[
            const SizedBox(width: 4),
            if (labelClickable)
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: active
                    ? () => onChanged!(indeterminate ? true : !value)
                    : null,
                child: DefaultTextStyle.merge(
                    style: TextStyle(color: foreground), child: label!),
              )
            else
              DefaultTextStyle.merge(
                  style: TextStyle(color: foreground), child: label!),
          ],
        ]);
  }
}

class ApronRadio<T> extends StatelessWidget {
  const ApronRadio(
      {required this.value,
      required this.groupValue,
      required this.onChanged,
      this.label,
      this.labelClickable = false,
      super.key});
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget? label;
  final bool labelClickable;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final enabled = onChanged != null;
    final selected = value == groupValue;
    final foreground = !enabled
        ? (theme.brightness == Brightness.dark
            ? ApronColors.neutral600
            : ApronColors.neutral400)
        : theme.brightness == Brightness.dark
            ? ApronColors.primary200
            : ApronColors.primary500;
    final control = InkWell(
      onTap: enabled ? () => onChanged?.call(value) : null,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Transform.scale(
            scale: 1.4,
            child: IgnorePointer(
              child: Radio<T>(
                value: value,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return selected
                        ? (theme.brightness == Brightness.dark
                            ? ApronColors.neutral600
                            : ApronColors.neutral400)
                        : (theme.brightness == Brightness.dark
                            ? ApronColors.neutral700
                            : ApronColors.neutral200);
                  }
                  return states.contains(WidgetState.selected)
                      ? ApronColors.success
                      : (theme.brightness == Brightness.dark
                          ? ApronColors.neutral600
                          : ApronColors.neutral300);
                }),
              ),
            ),
          ),
        ),
      ),
    );
    final alignedControl = label == null
        ? control
        : Transform.translate(
            offset: const Offset(0, -10),
            child: control,
          );
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (selected) => onChanged?.call(selected),
      child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            alignedControl,
            if (label != null) ...[
              const SizedBox(width: 4),
              if (labelClickable)
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: enabled ? () => onChanged?.call(value) : null,
                  child: DefaultTextStyle.merge(
                      style: TextStyle(color: foreground), child: label!),
                )
              else
                DefaultTextStyle.merge(
                    style: TextStyle(color: foreground), child: label!),
            ],
          ]),
    );
  }
}

class ApronSwitch extends StatelessWidget {
  const ApronSwitch(
      {required this.value,
      required this.onChanged,
      this.label,
      this.size = ApronSwitchSize.defaultSize,
      this.variant = ApronSwitchVariant.defaultVariant,
      super.key});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final ApronSwitchSize size;
  final ApronSwitchVariant variant;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final dimensions = switch (size) {
      ApronSwitchSize.defaultSize => (84.0, 40.0, 32.0, 4.0, 44.0),
      ApronSwitchSize.small => (62.0, 30.0, 24.0, 3.0, 32.0),
      ApronSwitchSize.mini => (42.0, 20.0, 16.0, 2.0, 22.0),
    };
    final checkedColor = switch (variant) {
      ApronSwitchVariant.defaultVariant ||
      ApronSwitchVariant.primary =>
        theme.primary,
      ApronSwitchVariant.secondary => theme.secondary,
    };
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (label != null) ...[
        DefaultTextStyle.merge(
            style: TextStyle(color: theme.text), child: label!),
        const SizedBox(width: 10),
      ],
      Semantics(
        toggled: value,
        enabled: onChanged != null,
        child: GestureDetector(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: dimensions.$1,
            height: dimensions.$2,
            padding: EdgeInsets.all(dimensions.$4),
            decoration: BoxDecoration(
              color: onChanged == null
                  ? theme.disabledBackground
                  : value
                      ? checkedColor
                      : (theme.brightness == Brightness.dark
                          ? ApronColors.neutral700
                          : ApronColors.primary50),
              borderRadius: BorderRadius.circular(dimensions.$2),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: dimensions.$3,
                height: dimensions.$3,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 2)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

enum ApronSwitchSize { defaultSize, small, mini }

enum ApronSwitchVariant { defaultVariant, primary, secondary }

enum ApronInputType { text, password, email, number, tel, url, search }

enum ApronInputOtpSize { defaultSize, small }

enum ApronInputOtpStatus { normal, success, error }

class ApronInput extends StatefulWidget {
  const ApronInput(
      {this.controller,
      this.initialValue,
      this.type = ApronInputType.text,
      this.clearable = false,
      this.onClear,
      this.hintText,
      this.label,
      this.required = false,
      this.floatingLabel = false,
      this.errorText,
      this.helperText,
      this.enabled = true,
      this.obscureText = false,
      this.maxLines = 1,
      this.onChanged,
      this.prefix,
      this.suffix,
      this.keyboardType,
      super.key});
  final TextEditingController? controller;
  final String? initialValue;
  final ApronInputType type;
  final bool clearable;
  final VoidCallback? onClear;
  final String? hintText;
  final String? label;
  final bool required;
  final bool floatingLabel;
  final String? errorText;
  final String? helperText;
  final bool enabled;
  final bool obscureText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType? keyboardType;

  @override
  State<ApronInput> createState() => _ApronInputState();
}

class _ApronInputState extends State<ApronInput> {
  bool _focused = false;
  late bool _hasValue;
  late bool _passwordVisible;
  late final TextEditingController _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController(text: widget.initialValue);
    _passwordVisible = false;
    _hasValue = _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_syncControllerValue);
  }

  @override
  void didUpdateWidget(covariant ApronInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldEffectiveController = oldWidget.controller ?? _internalController;
    final newEffectiveController = _effectiveController;
    if (oldEffectiveController != newEffectiveController) {
      oldEffectiveController.removeListener(_syncControllerValue);
      newEffectiveController.addListener(_syncControllerValue);
      _syncControllerValue();
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_syncControllerValue);
    _internalController.dispose();
    super.dispose();
  }

  void _syncControllerValue() {
    final hasValue = _effectiveController.text.isNotEmpty;
    if (hasValue != _hasValue && mounted) {
      setState(() => _hasValue = hasValue);
    }
  }

  void _clear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (!_hasValue && mounted) setState(() {});
  }

  TextInputType get _keyboardType =>
      widget.keyboardType ??
      switch (widget.type) {
        ApronInputType.email => TextInputType.emailAddress,
        ApronInputType.number =>
          const TextInputType.numberWithOptions(decimal: true, signed: true),
        ApronInputType.tel => TextInputType.phone,
        ApronInputType.url => TextInputType.url,
        ApronInputType.search => TextInputType.text,
        ApronInputType.password || ApronInputType.text => TextInputType.text,
      };

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final fillColor = !widget.enabled
        ? theme.disabledBackground
        : _focused || _hasValue
            ? theme.brightness == Brightness.dark
                ? ApronColors.neutral900
                : Colors.white
            : theme.brightness == Brightness.dark
                ? ApronColors.neutral800
                : ApronColors.primary50;
    final borderRadius = BorderRadius.circular(20);
    final isPassword =
        widget.type == ApronInputType.password || widget.obscureText;
    final showClear = widget.clearable && _hasValue && widget.enabled;
    OutlineInputBorder outline(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );
    final input = Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: TextFormField(
        controller: _effectiveController,
        enabled: widget.enabled,
        obscureText: isPassword && !_passwordVisible,
        maxLines: isPassword ? 1 : widget.maxLines,
        keyboardType: _keyboardType,
        onChanged: (value) {
          if (value.isNotEmpty != _hasValue) {
            setState(() => _hasValue = value.isNotEmpty);
          }
          widget.onChanged?.call(value);
        },
        style: TextStyle(
            color: theme.text, fontSize: widget.maxLines > 1 ? 18 : 16),
        decoration: InputDecoration(
          labelText: widget.floatingLabel ? widget.label : null,
          hintText: widget.hintText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          prefixIcon: widget.prefix,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPassword && widget.enabled)
                IconButton(
                  tooltip: _passwordVisible ? '隐藏密码' : '显示密码',
                  onPressed: () =>
                      setState(() => _passwordVisible = !_passwordVisible),
                  icon: Icon(
                    _passwordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                  color: theme.textSecondary,
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 40),
                ),
              if (widget.suffix != null) widget.suffix!,
              if (showClear)
                IconButton(
                  tooltip: '清除',
                  onPressed: _clear,
                  icon: const Icon(Icons.highlight_off_outlined, size: 20),
                  color: theme.textSecondary,
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 40),
                ),
            ],
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 42, minHeight: 40),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 42, minHeight: 40),
          isDense: true,
          filled: true,
          fillColor: fillColor,
          hintStyle: TextStyle(
              color: theme.textDisabled,
              fontSize: widget.maxLines > 1 ? 18 : 16),
          helperStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
          errorStyle: const TextStyle(
              color: ApronColors.error, fontSize: 12, height: 1.4),
          contentPadding: EdgeInsets.symmetric(
              horizontal: widget.prefix == null ? 16 : 8,
              vertical: widget.maxLines > 1 ? 12 : 10),
          border: outline(theme.border),
          enabledBorder: outline(widget.errorText == null
              ? theme.brightness == Brightness.dark
                  ? ApronColors.neutral700
                  : ApronColors.primary50
              : ApronColors.error),
          focusedBorder: outline(
              widget.errorText == null ? theme.primary : ApronColors.error),
          floatingLabelStyle: TextStyle(
            color: widget.errorText != null
                ? ApronColors.error
                : _focused
                    ? theme.primary
                    : theme.textSecondary,
            fontSize: 16,
          ),
          errorBorder: outline(ApronColors.error),
          focusedErrorBorder: outline(ApronColors.error, width: 1.5),
          disabledBorder: outline(theme.disabledBorder),
        ),
      ),
    );
    final content = widget.label == null || widget.floatingLabel
        ? input
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    if (widget.required)
                      const TextSpan(
                          text: ' *',
                          style: TextStyle(color: ApronColors.error)),
                  ],
                ),
                style: TextStyle(color: theme.text, fontSize: 14),
              ),
              const SizedBox(height: 8),
              input,
            ],
          );
    return TapRegion(
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      child: content,
    );
  }
}

class ApronSelect<T> extends StatelessWidget {
  const ApronSelect(
      {required this.value,
      required this.items,
      required this.onChanged,
      this.hint,
      super.key});
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final radius = BorderRadius.circular(20);
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color),
        );
    final selectedIndex = items.indexWhere((item) => item.value == value);
    String labelOf(Widget child) => child is Text ? child.data ?? '' : '';
    return InkWell(
      borderRadius: radius,
      onTap: onChanged == null || items.isEmpty
          ? null
          : () async {
              final index = FixedExtentScrollController(
                  initialItem: selectedIndex < 0 ? 0 : selectedIndex);
              var draft = selectedIndex < 0 ? 0 : selectedIndex;
              final result = await ApronDrawer.show<int>(
                context: context,
                placement: ApronDrawerPlacement.bottom,
                title: hint ?? '请选择',
                leadingButtonText: '取消',
                onLeadingPressed: (ctx) => Navigator.of(ctx).pop(),
                trailingButtonText: '确定',
                onTrailingPressed: (ctx) => Navigator.of(ctx).pop(draft),
                child: StatefulBuilder(
                  builder: (context, setState) => SizedBox(
                    height: 216,
                    child: ListWheelScrollView.useDelegate(
                      controller: index,
                      itemExtent: 48,
                      diameterRatio: 1.8,
                      physics: const FixedExtentScrollPhysics(),
                      onSelectedItemChanged: (value) => setState(() {
                        draft = value;
                      }),
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: items.length,
                        builder: (ctx, i) {
                          final distance = (i - draft).abs();
                          final selected = i == draft;
                          return Center(
                            child: Opacity(
                              opacity: selected
                                  ? 1
                                  : distance == 1
                                      ? .62
                                      : .34,
                              child: DefaultTextStyle.merge(
                                style: TextStyle(
                                  color: theme.text,
                                  fontSize: selected ? 17 : 16,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                child: items[i].child,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
              index.dispose();
              if (result != null && result < items.length) {
                onChanged?.call(items[result].value);
              }
            },
      child: InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: theme.brightness == Brightness.dark
              ? ApronColors.neutral800
              : ApronColors.primary50,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: outline(theme.border),
          enabledBorder: outline(theme.border),
          focusedBorder: outline(theme.primary),
          suffixIcon: const Icon(Icons.unfold_more),
        ),
        child: Text(
            selectedIndex < 0
                ? hint ?? '请选择'
                : labelOf(items[selectedIndex].child),
            style: TextStyle(
                color: selectedIndex < 0 ? theme.textDisabled : theme.text)),
      ),
    );
  }
}

/// Two-level cascading option selector.
class ApronCascader extends StatelessWidget {
  const ApronCascader(
      {required this.options,
      required this.value,
      required this.onChanged,
      this.hint = '请选择',
      this.threeLevelOptions,
      super.key});
  final Map<String, List<String>> options;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;
  final String hint;
  final Map<String, Map<String, List<String>>>? threeLevelOptions;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final parents = threeLevelOptions?.keys.toList() ?? options.keys.toList();
    OutlineInputBorder outline() => OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: theme.border),
        );
    final displayed = value.isEmpty ? hint : value.join(' / ');
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        var draft = List<String>.of(value);
        if (parents.isNotEmpty) {
          final first = draft.isNotEmpty && parents.contains(draft.first)
              ? draft.first
              : parents.first;
          if (threeLevelOptions == null) {
            final seconds = options[first] ?? const <String>[];
            final second = draft.length > 1 && seconds.contains(draft[1])
                ? draft[1]
                : (seconds.isEmpty ? null : seconds.first);
            draft = [first, if (second != null) second];
          } else {
            final secondMap =
                threeLevelOptions![first] ?? const <String, List<String>>{};
            final seconds = secondMap.keys.toList();
            final second = draft.length > 1 && seconds.contains(draft[1])
                ? draft[1]
                : (seconds.isEmpty ? null : seconds.first);
            final thirds = second == null
                ? const <String>[]
                : secondMap[second] ?? const <String>[];
            final third = draft.length > 2 && thirds.contains(draft[2])
                ? draft[2]
                : (thirds.isEmpty ? null : thirds.first);
            draft = [
              first,
              if (second != null) second,
              if (third != null) third
            ];
          }
        }
        final result = await ApronDrawer.show<List<String>>(
          context: context,
          placement: ApronDrawerPlacement.bottom,
          title: hint,
          leadingButtonText: '取消',
          onLeadingPressed: (ctx) => Navigator.of(ctx).pop(),
          trailingButtonText: '确定',
          onTrailingPressed: (ctx) => Navigator.of(ctx).pop(draft),
          child: StatefulBuilder(builder: (ctx, refresh) {
            final secondMap = threeLevelOptions != null && draft.isNotEmpty
                ? threeLevelOptions![draft[0]] ?? const <String, List<String>>{}
                : const <String, List<String>>{};
            final columns = <List<String>>[
              parents,
              if (threeLevelOptions == null)
                draft.isEmpty
                    ? const <String>[]
                    : options[draft[0]] ?? const <String>[]
              else
                secondMap.keys.toList(),
              if (threeLevelOptions != null)
                draft.length < 2
                    ? const <String>[]
                    : secondMap[draft[1]] ?? const <String>[],
            ];
            return SizedBox(
              height: 216,
              child: Row(children: [
                for (var level = 0; level < columns.length; level++)
                  Expanded(
                    child: _ApronCascaderWheel(
                      key: ValueKey('cascader-level-$level-${columns[level]}'),
                      items: columns[level],
                      selectedIndex: columns[level]
                          .indexOf(draft.length > level ? draft[level] : ''),
                      textColor: theme.text,
                      onChanged: columns[level].isEmpty
                          ? null
                          : (index) => refresh(() {
                                final next = columns[level][index];
                                if (level == 0) {
                                  if (threeLevelOptions == null) {
                                    final children =
                                        options[next] ?? const <String>[];
                                    draft = [
                                      next,
                                      if (children.isNotEmpty) children.first
                                    ];
                                  } else {
                                    final children = threeLevelOptions![next] ??
                                        const <String, List<String>>{};
                                    final second = children.keys.isEmpty
                                        ? null
                                        : children.keys.first;
                                    final thirds = second == null
                                        ? const <String>[]
                                        : children[second] ?? const <String>[];
                                    draft = [
                                      next,
                                      if (second != null) second,
                                      if (thirds.isNotEmpty) thirds.first
                                    ];
                                  }
                                } else if (level == 1) {
                                  final thirds = threeLevelOptions == null
                                      ? const <String>[]
                                      : secondMap[next] ?? const <String>[];
                                  draft = [
                                    draft.first,
                                    next,
                                    if (thirds.isNotEmpty) thirds.first
                                  ];
                                } else {
                                  draft = [draft[0], draft[1], next];
                                }
                              }),
                    ),
                  ),
              ]),
            );
          }),
        );
        if (result != null) onChanged(result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.backgroundSecondary,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: outline(),
            enabledBorder: outline(),
            suffixIcon: const Icon(Icons.unfold_more)),
        child: Text(displayed,
            style: TextStyle(
                color: value.isEmpty ? theme.textDisabled : theme.text)),
      ),
    );
  }
}

class _ApronCascaderWheel extends StatefulWidget {
  const _ApronCascaderWheel({
    required this.items,
    required this.selectedIndex,
    required this.textColor,
    required this.onChanged,
    super.key,
  });

  final List<String> items;
  final int selectedIndex;
  final Color textColor;
  final ValueChanged<int>? onChanged;

  @override
  State<_ApronCascaderWheel> createState() => _ApronCascaderWheelState();
}

class _ApronCascaderWheelState extends State<_ApronCascaderWheel> {
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(
      initialItem: widget.selectedIndex < 0 ? 0 : widget.selectedIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: 48,
        diameterRatio: 1.8,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: widget.onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.items.length,
          builder: (context, index) {
            final distance = (index - widget.selectedIndex).abs();
            final selected = index == widget.selectedIndex;
            return Center(
              child: Opacity(
                opacity: selected
                    ? 1
                    : distance == 1
                        ? .62
                        : .34,
                child: Text(
                  widget.items[index],
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: selected ? 17 : 16,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        ),
      );
}

enum ApronCalendarSelectionMode { none, single, range }

class ApronCalendarDateRange {
  const ApronCalendarDateRange(
      {required this.start,
      required this.end,
      this.reason,
      this.active = false});
  final DateTime start;
  final DateTime end;
  final String? reason;
  final bool active;
}

typedef ApronCalendarConstraint = Object; // DateTime or ApronCalendarDateRange
typedef ApronCalendarValue = Object?; // DateTime or ApronCalendarDateRange

class ApronCalendar extends StatefulWidget {
  const ApronCalendar(
      {this.month,
      this.selectionMode = ApronCalendarSelectionMode.none,
      this.value,
      this.defaultValue,
      this.availableDates,
      this.disabledDates = const [],
      this.onChanged,
      this.onMonthChanged,
      this.showToday = false,
      this.showBorder = true,
      this.padding = const EdgeInsets.all(16),
      super.key});

  final DateTime? month;
  final ApronCalendarSelectionMode selectionMode;
  final ApronCalendarValue value;
  final ApronCalendarValue defaultValue;
  final List<ApronCalendarConstraint>? availableDates;
  final List<ApronCalendarConstraint> disabledDates;
  final ValueChanged<ApronCalendarValue>? onChanged;
  final ValueChanged<DateTime>? onMonthChanged;
  final bool showToday;
  final bool showBorder;
  final EdgeInsetsGeometry padding;

  @override
  State<ApronCalendar> createState() => _ApronCalendarState();
}

class _ApronCalendarState extends State<ApronCalendar> {
  late DateTime _month = _monthStart(widget.month ?? DateTime.now());
  late ApronCalendarValue _value = widget.defaultValue;
  DateTime? _rangeStart;

  DateTime _monthStart(DateTime date) => DateTime(date.year, date.month);
  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
  bool _sameDay(DateTime a, DateTime b) => _day(a) == _day(b);

  @override
  void didUpdateWidget(covariant ApronCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.month != null && widget.month != oldWidget.month) {
      _month = _monthStart(widget.month!);
    }
  }

  bool _contains(ApronCalendarConstraint constraint, DateTime date) {
    final day = _day(date);
    if (constraint is DateTime) return day == _day(constraint);
    if (constraint is ApronCalendarDateRange) {
      return !day.isBefore(_day(constraint.start)) &&
          !day.isAfter(_day(constraint.end));
    }
    return false;
  }

  ApronCalendarDateRange? _disabledRange(DateTime date) {
    for (final constraint in widget.disabledDates) {
      if (constraint is ApronCalendarDateRange && _contains(constraint, date)) {
        return constraint;
      }
    }
    return null;
  }

  String? _reason(DateTime date) {
    if (_disabledRange(date) case final range?) {
      return range.reason ?? '此日期不可选';
    }
    if (widget.disabledDates.any((constraint) =>
        constraint is DateTime && _contains(constraint, date))) {
      return '此日期不可选';
    }
    if (widget.availableDates != null &&
        !widget.availableDates!
            .any((constraint) => _contains(constraint, date))) {
      return '此日期不在可选范围内';
    }
    return null;
  }

  void _select(DateTime date) {
    if (widget.selectionMode == ApronCalendarSelectionMode.none ||
        _reason(date) != null) {
      return;
    }
    if (widget.selectionMode == ApronCalendarSelectionMode.single) {
      _update(date);
      return;
    }
    final start = _rangeStart;
    if (start == null) {
      _rangeStart = date;
      _update(ApronCalendarDateRange(start: date, end: date));
      return;
    }
    final rangeStart = date.isBefore(start) ? date : start;
    final rangeEnd = date.isBefore(start) ? start : date;
    for (var day = _day(rangeStart);
        !day.isAfter(_day(rangeEnd));
        day = day.add(const Duration(days: 1))) {
      if (_reason(day) != null) return;
    }
    _rangeStart = null;
    _update(ApronCalendarDateRange(start: rangeStart, end: rangeEnd));
  }

  void _update(ApronCalendarValue next) {
    if (widget.value == null) setState(() => _value = next);
    widget.onChanged?.call(next);
  }

  bool _isSelected(DateTime date, ApronCalendarValue value) {
    if (value is DateTime) return _sameDay(value, date);
    if (value is ApronCalendarDateRange) {
      return _sameDay(value.start, date) || _sameDay(value.end, date);
    }
    return false;
  }

  bool _isInRange(DateTime date, ApronCalendarValue value) =>
      value is ApronCalendarDateRange &&
      _day(date).isAfter(_day(value.start)) &&
      _day(date).isBefore(_day(value.end));

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final month = _month;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final startOffset = DateTime(month.year, month.month, 1).weekday % 7;
    final weekCount = ((startOffset + daysInMonth + 6) ~/ 7).clamp(5, 6);
    final gridStart = DateTime(month.year, month.month, 1 - startOffset);
    final days = List.generate(
        weekCount * 7, (index) => gridStart.add(Duration(days: index)));
    final today = _day(DateTime.now());
    final selected = widget.value ?? _value;
    final colors = theme.brightness == Brightness.dark;
    final surface = colors ? ApronColors.neutral800 : Colors.white;
    final border = theme.border;
    final text = theme.text;
    final muted = colors ? ApronColors.neutral400 : ApronColors.neutral400;
    final selectedFill = colors ? Colors.white : ApronColors.primary500;
    final selectedText = colors ? ApronColors.neutral900 : Colors.white;
    final accentFill =
        colors ? const Color(0xFF102A43) : ApronColors.secondary50;
    final accentText =
        colors ? ApronColors.secondary200 : ApronColors.secondary600;

    return Container(
      width: double.infinity,
      padding: widget.padding,
      decoration: widget.showBorder
          ? BoxDecoration(
              color: surface,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(8),
            )
          : BoxDecoration(color: surface),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconButton(
            tooltip: '上个月',
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() {
              _month = DateTime(month.year, month.month - 1);
              widget.onMonthChanged?.call(_month);
            }),
            icon: Icon(Icons.chevron_left, color: muted, size: 20),
          ),
          Expanded(
            child: Text('${month.year}年 ${month.month}月',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: text, fontWeight: FontWeight.w600, fontSize: 16)),
          ),
          IconButton(
            tooltip: '下个月',
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() {
              _month = DateTime(month.year, month.month + 1);
              widget.onMonthChanged?.call(_month);
            }),
            icon: Icon(Icons.chevron_right, color: muted, size: 20),
          ),
        ]),
        const SizedBox(height: 4),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              for (final weekday in ['日', '一', '二', '三', '四', '五', '六'])
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: Center(
                      child: Text(weekday,
                          style: TextStyle(
                              color: muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                ),
            ]),
            for (var week = 0; week < weekCount; week++)
              Row(children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _buildDay(
                      context,
                      date: days[week * 7 + column],
                      currentMonth:
                          days[week * 7 + column].month == month.month,
                      selected: selected,
                      today: today,
                      text: text,
                      muted: muted,
                      selectedFill: selectedFill,
                      selectedText: selectedText,
                      accentFill: accentFill,
                      accentText: accentText,
                    ),
                  ),
              ]),
          ]),
        ),
      ]),
    );
  }

  Widget _buildDay(BuildContext context,
      {required DateTime date,
      required bool currentMonth,
      required ApronCalendarValue selected,
      required DateTime today,
      required Color text,
      required Color muted,
      required Color selectedFill,
      required Color selectedText,
      required Color accentFill,
      required Color accentText}) {
    final reason = _reason(date);
    final disabled = reason != null;
    final range = _disabledRange(date);
    final disabledRule =
        widget.disabledDates.any((constraint) => _contains(constraint, date));
    final rangeStart = selected is ApronCalendarDateRange &&
        _sameDay(date, selected.start) &&
        !_sameDay(selected.start, selected.end);
    final rangeEnd = selected is ApronCalendarDateRange &&
        _sameDay(date, selected.end) &&
        !_sameDay(selected.start, selected.end);
    final inRange = _isInRange(date, selected);
    final chosen = _isSelected(date, selected) || inRange;
    final isToday = widget.showToday && _sameDay(date, today);
    final disabledStyle = disabledRule;
    final background = chosen
        ? selectedFill
        : disabledStyle
            ? range?.active == true
                ? accentFill
                : (ApronDesignTheme.of(context).brightness == Brightness.dark
                    ? ApronColors.neutral700
                    : ApronColors.neutral100)
            : Colors.transparent;
    final foreground = chosen
        ? selectedText
        : disabledStyle
            ? range?.active == true
                ? accentText
                : ApronColors.neutral500
            : disabled
                ? muted.withValues(alpha: 0.55)
                : !currentMonth
                    ? muted.withValues(alpha: 0.65)
                    : isToday
                        ? ApronColors.secondary500
                        : text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Tooltip(
        message: reason ?? '',
        child: InkWell(
          key: ValueKey(
              'calendar-day-${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'),
          onTap: widget.selectionMode == ApronCalendarSelectionMode.none ||
                  disabled
              ? null
              : () => _select(date),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: disabledStyle ? 40 : 36,
            decoration: BoxDecoration(
              color: background,
              borderRadius: !inRange && !rangeStart && !rangeEnd
                  ? BorderRadius.circular(6)
                  : BorderRadius.horizontal(
                      left: rangeStart ? const Radius.circular(6) : Radius.zero,
                      right: rangeEnd ? const Radius.circular(6) : Radius.zero,
                    ),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${date.day}',
                  style: TextStyle(
                      color: foreground,
                      fontSize: 14,
                      fontWeight: chosen || isToday
                          ? FontWeight.w600
                          : FontWeight.normal)),
              if (disabledStyle && range?.reason != null)
                Text(range!.reason!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(color: foreground, fontSize: 9, height: 1.1)),
            ]),
          ),
        ),
      ),
    );
  }
}

class ApronDatePicker extends StatefulWidget {
  const ApronDatePicker(
      {this.value,
      this.defaultValue,
      required this.onChanged,
      this.label = '选择日期',
      this.selectionMode = ApronCalendarSelectionMode.single,
      this.availableDates,
      this.disabledDates = const [],
      super.key});
  final ApronCalendarValue value;
  final ApronCalendarValue defaultValue;
  final ValueChanged<ApronCalendarValue> onChanged;
  final String label;
  final ApronCalendarSelectionMode selectionMode;
  final List<ApronCalendarConstraint>? availableDates;
  final List<ApronCalendarConstraint> disabledDates;

  @override
  State<ApronDatePicker> createState() => _ApronDatePickerState();
}

class _ApronDatePickerState extends State<ApronDatePicker> {
  late ApronCalendarValue _internalValue = widget.defaultValue;

  ApronCalendarValue get _currentValue => widget.value ?? _internalValue;

  @override
  void didUpdateWidget(covariant ApronDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _internalValue = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final value = _currentValue;
    final modeLabel = widget.selectionMode == ApronCalendarSelectionMode.range
        ? '选择日期区间'
        : widget.label;
    String formatDate(DateTime date) =>
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final buttonLabel = switch (value) {
      DateTime date => formatDate(date),
      ApronCalendarDateRange range =>
        '${formatDate(range.start)} – ${formatDate(range.end)}',
      _ => modeLabel,
    };
    final initialMonth = switch (value) {
      DateTime date => date,
      ApronCalendarDateRange range => range.start,
      _ => DateTime.now(),
    };
    return ApronButton(
      variant: ApronButtonVariant.secondary,
      onPressed: () async {
        ApronCalendarValue draft = value;
        final selected = await ApronDrawer.show<ApronCalendarValue>(
          context: context,
          placement: ApronDrawerPlacement.bottom,
          title: modeLabel,
          leadingButtonText: '取消',
          onLeadingPressed: (drawerContext) =>
              Navigator.of(drawerContext).pop(),
          trailingButtonText: '确定',
          onTrailingPressed: (drawerContext) =>
              Navigator.of(drawerContext).pop(draft),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatefulBuilder(
              builder: (context, setDraft) => ApronCalendar(
                month: initialMonth,
                selectionMode: widget.selectionMode,
                value: draft,
                availableDates: widget.availableDates,
                disabledDates: widget.disabledDates,
                showToday: true,
                showBorder: false,
                padding: EdgeInsets.zero,
                onChanged: (next) => setDraft(() => draft = next),
              ),
            ),
          ),
        );
        if (selected != null) {
          if (widget.value == null) setState(() => _internalValue = selected);
          widget.onChanged(selected);
        }
      },
      leadingIcon:
          Icon(Icons.calendar_month_outlined, color: theme.secondary, size: 18),
      child: Text(buttonLabel),
    );
  }
}

class ApronInputOtp extends StatefulWidget {
  const ApronInputOtp({
    this.controller,
    this.value,
    this.defaultValue = '',
    this.length = 6,
    this.format,
    this.size = ApronInputOtpSize.defaultSize,
    this.square = false,
    this.type = ApronInputType.number,
    this.status = ApronInputOtpStatus.normal,
    this.disabled = false,
    this.autoFocus = false,
    this.onChanged,
    this.onFinish,
    this.onComplete,
    this.onStatusReset,
    super.key,
  });

  final TextEditingController? controller;
  final String? value;
  final String defaultValue;
  final int length;
  final String? format;
  final ApronInputOtpSize size;
  final bool square;
  final ApronInputType type;
  final ApronInputOtpStatus status;
  final bool disabled;
  final bool autoFocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFinish;
  final ValueChanged<String>? onComplete;
  final VoidCallback? onStatusReset;

  @override
  State<ApronInputOtp> createState() => _ApronInputOtpState();
}

class _ApronInputOtpState extends State<ApronInputOtp>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _internalController;
  late final FocusNode _focusNode;
  late final AnimationController _cursorController;
  late final Animation<double> _cursorOpacity;
  bool _focused = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  String get _value => widget.value ?? _effectiveController.text;

  List<String> get _slots =>
      (widget.format ?? '*' * widget.length).split('').toList(growable: false);

  int get _inputCount => _slots.where((slot) => slot == '*').length;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController(text: widget.defaultValue);
    _focusNode = FocusNode()..addListener(_handleFocus);
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1,
    );
    _cursorOpacity = Tween<double>(begin: 0.12, end: 1).animate(
      CurvedAnimation(parent: _cursorController, curve: Curves.easeInOut),
    );
    if (widget.value != null) _internalController.text = widget.value!;
    if (widget.autoFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.disabled) _focusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(covariant ApronInputOtp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _effectiveController.value = TextEditingValue(
        text: widget.value!,
        selection: TextSelection.collapsed(offset: widget.value!.length),
      );
    }
    if (widget.autoFocus && !oldWidget.autoFocus && !widget.disabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocus);
    _focusNode.dispose();
    _cursorController.dispose();
    _internalController.dispose();
    super.dispose();
  }

  void _handleFocus() {
    _focused = _focusNode.hasFocus;
    if (_focused) {
      _cursorController.repeat(reverse: true);
    } else {
      _cursorController
        ..stop()
        ..value = 1;
    }
    setState(() {});
  }

  void _handleChanged(String rawValue, {bool forceControllerUpdate = false}) {
    var next = rawValue.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    if (widget.type == ApronInputType.number) {
      next = next.replaceAll(RegExp(r'[^0-9]'), '');
    }
    if (next.length > _inputCount) next = next.substring(0, _inputCount);
    // The TextField/controller already contains the value accepted by the
    // input formatters. Replacing its TextEditingValue on every keystroke can
    // interrupt Android's composing connection and dismiss the soft keyboard.
    // Only force a controller write for explicit reset actions.
    if (widget.value == null && forceControllerUpdate) {
      _effectiveController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
    if (mounted) setState(() {});
    widget.onChanged?.call(next);
    if (next.length == _inputCount) {
      widget.onFinish?.call(next);
      widget.onComplete?.call(next);
      _focusNode.unfocus();
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        widget.status == ApronInputOtpStatus.error) {
      _handleChanged('', forceControllerUpdate: true);
      widget.onStatusReset?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(_inputCount > 0,
        'ApronInputOtp format must contain at least one * slot.');
    final theme = ApronDesignTheme.of(context);
    final isSmall = widget.size == ApronInputOtpSize.small;
    final slotWidth = isSmall ? 28.0 : 40.0;
    final slotHeight = isSmall ? 40.0 : 60.0;
    final actualHeight = widget.square ? slotWidth : slotHeight;
    final filledValue = _value;
    final format = _slots;
    final cursorIndex = filledValue.length.clamp(0, _inputCount - 1);
    final normalFill = theme.brightness == Brightness.dark
        ? ApronColors.neutral800
        : ApronColors.primary50;
    final normalBorder = theme.brightness == Brightness.dark
        ? ApronColors.neutral700
        : ApronColors.primary50;
    final statusColor = switch (widget.status) {
      ApronInputOtpStatus.normal => theme.primary,
      ApronInputOtpStatus.success => ApronColors.success,
      ApronInputOtpStatus.error => ApronColors.error,
    };
    final display = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var slotIndex = 0; slotIndex < format.length; slotIndex++)
          if (format[slotIndex] == '*')
            _buildSlot(
              context,
              valueIndex:
                  format.take(slotIndex).where((slot) => slot == '*').length,
              value: filledValue,
              cursorIndex: cursorIndex,
              width: slotWidth,
              height: actualHeight,
              focused: _focused,
              disabled: widget.disabled,
              status: widget.status,
              normalFill: normalFill,
              normalBorder: normalBorder,
              statusColor: statusColor,
              textColor: theme.text,
              disabledFill: theme.disabledBackground,
              disabledBorder: theme.disabledBorder,
              disabledText: theme.textDisabled,
            )
          else
            SizedBox(
              width: isSmall ? 12 : 16,
              height: actualHeight,
              child: Center(
                child: Text(format[slotIndex],
                    style: TextStyle(
                        color:
                            widget.disabled ? theme.textDisabled : statusColor,
                        fontSize: isSmall ? 16 : 20,
                        fontWeight: FontWeight.w600)),
              ),
            ),
      ],
    );

    return TapRegion(
      onTapOutside: (_) => _focusNode.unfocus(),
      child: Focus(
        onKeyEvent: (_, event) {
          _handleKeyEvent(event);
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          key: const ValueKey('input_otp_area'),
          onTap: widget.disabled ? null : _focusNode.requestFocus,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Opacity(
                opacity: 0.015,
                child: SizedBox(
                  width: 1,
                  height: actualHeight,
                  child: TextField(
                    controller: _effectiveController,
                    focusNode: _focusNode,
                    enabled: !widget.disabled,
                    autofocus: widget.autoFocus,
                    keyboardType: widget.type == ApronInputType.number
                        ? TextInputType.number
                        : TextInputType.text,
                    // Completion is handled explicitly after all OTP slots are
                    // filled; don't expose an IME action that can prematurely
                    // close the keyboard on mobile.
                    textInputAction: TextInputAction.none,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        widget.type == ApronInputType.number
                            ? RegExp(r'[0-9]')
                            : RegExp(r'[a-zA-Z0-9]'),
                      ),
                      LengthLimitingTextInputFormatter(_inputCount),
                    ],
                    onChanged: _handleChanged,
                    onEditingComplete: () {
                      if (_effectiveController.text.length >= _inputCount) {
                        _focusNode.unfocus();
                      }
                    },
                    decoration: const InputDecoration(
                        counterText: '', border: InputBorder.none),
                  ),
                ),
              ),
              IgnorePointer(child: display),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlot(
    BuildContext context, {
    required int valueIndex,
    required String value,
    required int cursorIndex,
    required double width,
    required double height,
    required bool focused,
    required bool disabled,
    required ApronInputOtpStatus status,
    required Color normalFill,
    required Color normalBorder,
    required Color statusColor,
    required Color textColor,
    required Color disabledFill,
    required Color disabledBorder,
    required Color disabledText,
  }) {
    final char = valueIndex < value.length ? value[valueIndex] : '';
    final active = focused && valueIndex == cursorIndex && !disabled;
    final border = disabled
        ? disabledBorder
        : status == ApronInputOtpStatus.normal
            ? (active ? statusColor : normalBorder)
            : statusColor;
    final fill = disabled
        ? disabledFill
        : active || char.isNotEmpty
            ? (ApronDesignTheme.of(context).brightness == Brightness.dark
                ? ApronColors.neutral900
                : Colors.white)
            : normalFill;
    final color = disabled
        ? disabledText
        : status == ApronInputOtpStatus.normal
            ? textColor
            : statusColor;
    return Container(
      key: ValueKey('input_otp_slot_$valueIndex'),
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: border, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(alignment: Alignment.center, children: [
        Text(char,
            style: TextStyle(
                color: color,
                fontSize: width < 32 ? 16 : 24,
                fontWeight: FontWeight.w600)),
        if (active && char.isEmpty)
          FadeTransition(
            key: const ValueKey('input_otp_cursor'),
            opacity: _cursorOpacity,
            child:
                Container(width: 2, height: height * 0.5, color: statusColor),
          ),
      ]),
    );
  }
}
