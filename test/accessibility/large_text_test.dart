// Spec 5 (R5-13, F16): at large text sizes Together rows wrap instead of
// truncating to one line; targets stay labelled and at least 44 dp. The
// games hub's cards are checked in games_hub_test. Reduced motion is
// honoured (I7).
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:io';

import 'package:attune/core/ui/motion/stagger.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _long = 'Dinner at the place by the water we keep meaning to try again';

TogetherItem _item() => TogetherItem(
  kind: TogetherItemKind.event,
  id: 'e1',
  date: DateTime(2026, 11, 2),
  startsAt: DateTime(2026, 11, 2, 19),
  endsAt: DateTime(2026, 11, 2, 21),
  allDay: false,
  title: _long,
  participantIds: const ['ama', 'kofi'],
  createdBy: 'ama',
);

Future<void> _pump(WidgetTester t, Widget w, {double scale = 2.0}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: SingleChildScrollView(child: w)),
      ),
    ),
  ));
  await t.pump();
}

void main() {
  testWidgets('an agenda row wraps at 2x text and stays a labelled 44 dp target', (t) async {
    await _pump(t, TogetherItemRow(item: _item(), me: 'ama', partnerName: 'Kofi', onTap: () {}));
    expect(t.takeException(), isNull);
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.titleMaxLines, 2);
    expect(row.subTitleMaxLines, 3);
    await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('at normal size the agenda row keeps its one-line look', (t) async {
    await _pump(t, TogetherItemRow(item: _item(), me: 'ama', partnerName: 'Kofi'), scale: 1.0);
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.titleMaxLines, 1);
    expect(row.subTitleMaxLines, 1);
  });

  test('ritual rows use the same large-text lines', () {
    final src = File('lib/features/together/presentation/screens/together_screen.dart').readAsStringSync();
    final at = src.indexOf('Widget _ritualRow(');
    final body = src.substring(at, src.indexOf('String _dayLabel', at));
    expect(body, contains('togetherRowLines(context)'));
  });

  testWidgets('W10a: a row keeps a long trailing value and wraps at 2x', (t) async {
    Widget row() => InfoRowWidget(
      icon: Icons.notifications_none,
      title: 'Remind me to write',
      subtitle: _long,
      trailing: const Text('Sundays at 9:45 PM'),
      onTap: () {},
    );
    await _pump(t, row());
    expect(t.takeException(), isNull);
    expect(t.widget<Text>(find.text(_long)).maxLines, 6);
    await _pump(t, row(), scale: 1.0);
    expect(t.widget<Text>(find.text(_long)).maxLines, 3);
  });

  testWidgets('Stagger renders at rest under reduced motion (I7)', (t) async {
    await t.pumpWidget(MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(body: Stagger(children: const [Text('a', key: ValueKey('a')), Text('b', key: ValueKey('b'))])),
      ),
    ));
    await t.pump();
    for (final f in t.widgetList<FadeTransition>(find.byType(FadeTransition))) {
      expect(f.opacity.value, 1.0);
    }
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
