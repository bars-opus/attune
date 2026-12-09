import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/widgets/chat_seasons_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _pump(WidgetTester t) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) =>
                const MaterialApp(home: Scaffold(body: ChatSeasonsSheet())),
      ),
    ),
  );
  await t.pumpAndSettle();
  return prefs;
}

InfoRowWidget _row(WidgetTester t, String title) =>
    t.widget<InfoRowWidget>(find.widgetWithText(InfoRowWidget, title));

void main() {
  testWidgets('the switches start at the defaults', (t) async {
    await _pump(t);
    expect(find.text('Seasonal patterns'), findsOneWidget);
    expect(_row(t, 'Anniversary and milestones').toggleValue, isTrue);
    expect(_row(t, 'New Year').toggleValue, isTrue);
    expect(_row(t, "Valentine's Day").toggleValue, isTrue);
    expect(
      find.text('Only you see your choices. They stay on this phone.'),
      findsOneWidget,
    );
  });

  testWidgets("turning Valentine's off is kept on this phone", (t) async {
    final prefs = await _pump(t);
    _row(t, "Valentine's Day").onToggleChanged!(false);
    await t.pumpAndSettle();
    expect(_row(t, "Valentine's Day").toggleValue, isFalse);
    expect(prefs.getStringList('chat_seasons'), ['newYear']);
  });

  testWidgets('anniversary and milestones off is kept too', (t) async {
    final prefs = await _pump(t);
    _row(t, 'Anniversary and milestones').onToggleChanged!(false);
    await t.pumpAndSettle();
    expect(prefs.getBool('chat_pattern_personal'), isFalse);
  });

  testWidgets('one switch per reviewed season, nothing else', (t) async {
    await _pump(t);
    final seasons = ChatSeason.values.where((s) => s.reviewed).length;
    // The personal switch plus one per reviewed season.
    expect(
      t
          .widgetList<InfoRowWidget>(find.byType(InfoRowWidget))
          .where((r) => r.isToggleItem),
      hasLength(1 + seasons),
    );
  });
}
