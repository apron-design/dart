import 'package:flutter/material.dart';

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
      super.key});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final bool enabled;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: !enabled || onChanged == null ? null : () => onChanged!(!value),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Checkbox(
              value: value,
              onChanged: enabled ? (v) => onChanged?.call(v ?? false) : null),
          if (label != null) label!,
        ]),
      );
}

class ApronRadio<T> extends StatelessWidget {
  const ApronRadio(
      {required this.value,
      required this.groupValue,
      required this.onChanged,
      this.label,
      super.key});
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget? label;
  @override
  Widget build(BuildContext context) => RadioGroup<T>(
        groupValue: groupValue,
        onChanged: (selected) => onChanged?.call(selected),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Radio<T>(value: value),
          if (label != null) label!,
        ]),
      );
}

class ApronSwitch extends StatelessWidget {
  const ApronSwitch(
      {required this.value, required this.onChanged, this.label, super.key});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        if (label != null) ...[label!, const SizedBox(width: 8)],
        Switch(value: value, onChanged: onChanged),
      ]);
}

class ApronInput extends StatelessWidget {
  const ApronInput(
      {this.controller,
      this.initialValue,
      this.hintText,
      this.label,
      this.enabled = true,
      this.obscureText = false,
      this.maxLines = 1,
      this.onChanged,
      this.prefix,
      this.suffix,
      super.key});
  final TextEditingController? controller;
  final String? initialValue;
  final String? hintText;
  final String? label;
  final bool enabled;
  final bool obscureText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final Widget? suffix;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      enabled: enabled,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      onChanged: onChanged,
      style: TextStyle(color: theme.text, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: prefix,
        suffixIcon: suffix,
        filled: true,
        fillColor: theme.backgroundElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: theme.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: theme.border)),
      ),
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
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        initialValue: value,
        items: items,
        onChanged: onChanged,
        hint: hint == null ? null : Text(hint!),
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        ),
      );
}

/// Two-level cascading option selector.
class ApronCascader extends StatelessWidget {
  const ApronCascader(
      {required this.options,
      required this.value,
      required this.onChanged,
      this.hint = '请选择',
      super.key});
  final Map<String, List<String>> options;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;
  final String hint;
  @override
  Widget build(BuildContext context) {
    final parent = value.isEmpty ? null : value.first;
    final child = value.length < 2 ? null : value[1];
    return Row(children: [
      Expanded(
          child: DropdownButtonFormField<String>(
        initialValue: options.containsKey(parent) ? parent : null,
        decoration:
            InputDecoration(hintText: hint, border: const OutlineInputBorder()),
        items: [
          for (final key in options.keys)
            DropdownMenuItem(value: key, child: Text(key))
        ],
        onChanged: (next) => onChanged(next == null ? [] : [next]),
      )),
      if (parent != null) ...[
        const SizedBox(width: 8),
        Expanded(
            child: DropdownButtonFormField<String>(
          initialValue: options[parent]?.contains(child) == true ? child : null,
          decoration: const InputDecoration(
              hintText: '请选择', border: OutlineInputBorder()),
          items: [
            for (final item in options[parent] ?? const [])
              DropdownMenuItem(value: item, child: Text(item))
          ],
          onChanged: (next) =>
              onChanged(next == null ? [parent] : [parent, next]),
        )),
      ],
    ]);
  }
}

class ApronCalendar extends StatelessWidget {
  const ApronCalendar(
      {required this.initialDate,
      required this.onChanged,
      this.firstDate,
      this.lastDate,
      super.key});
  final DateTime initialDate;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return CalendarDatePicker(
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(today.year - 5),
      lastDate: lastDate ?? DateTime(today.year + 5),
      onDateChanged: onChanged,
    );
  }
}

class ApronDatePicker extends StatelessWidget {
  const ApronDatePicker(
      {required this.value,
      required this.onChanged,
      this.label = '选择日期',
      super.key});
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String label;
  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return OutlinedButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 5),
          lastDate: DateTime(now.year + 5),
        );
        onChanged(date);
      },
      icon: const Icon(Icons.calendar_month_outlined),
      label: Text(value == null
          ? label
          : '${value!.year}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')}'),
      style: OutlinedButton.styleFrom(
          foregroundColor: theme.text, side: BorderSide(color: theme.border)),
    );
  }
}

class ApronInputOtp extends StatelessWidget {
  const ApronInputOtp(
      {required this.controller, this.length = 6, this.onChanged, super.key});
  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: length * 48,
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: length,
          textAlign: TextAlign.center,
          onChanged: onChanged,
          decoration:
              const InputDecoration(counterText: '', hintText: '••••••'),
        ),
      );
}
