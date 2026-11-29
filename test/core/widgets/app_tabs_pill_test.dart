// Owner 2026-11-28: the manual's tabs as a pill. The selected tab is a
// white pill on a neutral track, labels only, and it moves on a tap.
import 'package:attune/core/widgets/app_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Host extends StatefulWidget {
  const _Host();
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with SingleTickerProviderStateMixin {
  late final TabController controller = TabController(length: 2, vsync: this);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SimpleTabs(
    controller: controller,
    style: const AppTabsStyle(pill: true),
    tabs: const [
      AppTabItem(label: 'Documentation', icon: Icons.article),
      AppTabItem(label: 'FAQs', icon: Icons.help_outline),
    ],
  );
}

void main() {
  testWidgets('a white pill on a neutral track, labels only; a tap moves it', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(home: Scaffold(body: _Host())),
      ),
    );
    final theme = Theme.of(tester.element(find.byType(_Host)));
    final bar = tester.widget<TabBar>(find.byType(TabBar));
    final pill = bar.indicator! as BoxDecoration;
    expect(pill.color, theme.colorScheme.surface);
    expect(bar.dividerColor, Colors.transparent);
    expect(find.byIcon(Icons.article), findsNothing, reason: 'labels only');

    final faqsBefore = tester.getCenter(find.text('FAQs'));
    await tester.tap(find.text('FAQs'));
    await tester.pumpAndSettle();
    final state = tester.state<_HostState>(find.byType(_Host));
    expect(state.controller.index, 1);
    expect(tester.getCenter(find.text('FAQs')), faqsBefore);
  });
}
