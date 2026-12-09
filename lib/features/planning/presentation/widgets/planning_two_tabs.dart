import 'package:attune/core/widgets/app_tabs.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:attune/app/theme/design_tokens.dart';

/// Two tabs switched in place (the plan scrolls, so no pager): a Budget's
/// Budget | Breakdown, a Bills block's Bills | Spent (Bills v2).
class PlanningTwoTabs extends StatefulWidget {
  const PlanningTwoTabs({
    super.key,
    required this.tabs,
    required this.first,
    required this.second,
    this.showTabs = true,
  });

  /// The two tabs' labels and icons, in order.
  final List<AppTabItem> tabs;
  final Widget first;
  final Widget second;

  /// Off: only [first], with no tab bar. Turning it on or off keeps [first]
  /// where it is (keyed), so its state and motion aren't started again
  /// (a flag that loads after the screen, owner 2026-12-07).
  final bool showTabs;

  @override
  State<PlanningTwoTabs> createState() => _PlanningTwoTabsState();
}

class _PlanningTwoTabsState extends State<PlanningTwoTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this)..addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.showTabs) ...[
        SimpleTabs(controller: _tabs, scrollable: false, tabs: widget.tabs),
        const Gap(Spacing.lg),
      ],
      if (!widget.showTabs || _tabs.index == 0)
        KeyedSubtree(key: const ValueKey('first'), child: widget.first)
      else
        KeyedSubtree(key: const ValueKey('second'), child: widget.second),
    ],
  );
}
