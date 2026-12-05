import 'package:flutter/material.dart';

import '../../theme/apron_design_theme.dart';

class ApronCollapseItem {
  const ApronCollapseItem(
      {required this.title,
      required this.child,
      this.initiallyExpanded = false});
  final Widget title;
  final Widget child;
  final bool initiallyExpanded;
}

/// Expandable list of content panels.
class ApronCollapse extends StatefulWidget {
  const ApronCollapse({required this.items, this.accordion = false, super.key});
  final List<ApronCollapseItem> items;
  final bool accordion;

  @override
  State<ApronCollapse> createState() => _ApronCollapseState();
}

class _ApronCollapseState extends State<ApronCollapse> {
  late Set<int> _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = {
      for (var index = 0; index < widget.items.length; index++)
        if (widget.items[index].initiallyExpanded) index,
    };
  }

  @override
  void didUpdateWidget(covariant ApronCollapse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _expanded = {
        for (var index = 0; index < widget.items.length; index++)
          if (widget.items[index].initiallyExpanded) index,
      };
    }
  }

  void _toggle(int index) {
    setState(() {
      if (_expanded.contains(index)) {
        _expanded.remove(index);
      } else if (widget.accordion) {
        _expanded = {index};
      } else {
        _expanded.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var index = 0; index < widget.items.length; index++) ...[
            if (index > 0) Divider(height: 1, color: theme.border),
            Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(index),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 15, 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: AnimatedRotation(
                            turns: _expanded.contains(index) ? 0.25 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: Icon(Icons.chevron_right,
                                color: theme.textSecondary, size: 18),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: widget.items[index].title),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Padding(
                    padding: const EdgeInsets.fromLTRB(36, 0, 15, 15),
                    child: Align(
                        alignment: Alignment.centerLeft,
                        child: widget.items[index].child),
                  ),
                  crossFadeState: _expanded.contains(index)
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 180),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
