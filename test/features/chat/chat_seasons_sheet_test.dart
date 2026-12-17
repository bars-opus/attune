import 'dart:io';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/day_look/day_effect.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:attune/features/chat/presentation/widgets/chat_background_sheet.dart';
import 'package:attune/features/chat/presentation/widgets/chat_seasons_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Future<SharedPreferences> _pump(
  WidgetTester t, {
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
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
                const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: ChatSeasonsSheet())),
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
    // One card holds every switch (owner 2026-12-10).
    final card = find.byKey(const ValueKey('chat_seasons_card'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byType(InfoRowWidget)),
      findsNWidgets(8),
    );
    // No title on the sheet (owner 2026-12-10).
    expect(find.text('Seasonal patterns'), findsNothing);
    expect(_row(t, 'Anniversary and milestones').toggleValue, isTrue);
    expect(_row(t, 'New Year').toggleValue, isTrue);
    expect(_row(t, "Valentine's Day").toggleValue, isTrue);
    // Every season starts on (owner 2026-12-10).
    for (final title in [
      'Christmas',
      'Easter',
      'Ramadan',
      'Eid al-Fitr',
      'Eid al-Adha',
    ]) {
      expect(_row(t, title).toggleValue, isTrue, reason: title);
    }
    // Below the eight rows now: scroll to it.
    final footer = find.textContaining(
      'Only you see your choices. They stay on this phone.',
    );
    await t.scrollUntilVisible(
      footer,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(footer, findsOneWidget);
    expect(find.textContaining('Umm al-Qura calendar'), findsOneWidget);
  });

  testWidgets("turning Valentine's off is kept on this phone", (t) async {
    final prefs = await _pump(t);
    _row(t, "Valentine's Day").onToggleChanged!(false);
    await t.pumpAndSettle();
    expect(_row(t, "Valentine's Day").toggleValue, isFalse);
    expect(prefs.getStringList('chat_seasons'), [
      for (final s in ChatSeason.values)
        if (s != ChatSeason.valentines) s.name,
    ]);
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

  testWidgets('no photo note with the pattern', (t) async {
    await _pump(t);
    expect(find.byKey(const ValueKey('chat_seasons_photo_note')), findsNothing);
  });

  testWidgets('with your photo, a note says what still comes', (t) async {
    final dir = Directory.systemTemp.createTempSync('seasons_note');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/bg.jpg')..writeAsBytesSync([1]);
    await _pump(t, initial: {'chat_background_photo_path': photo.path});
    expect(
      find.text(
        'Using your photo. On the day the garland, greeting and moment still '
        "come; the day's pattern shows when you turn on Show pattern for "
        'your photo.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with the pattern over your photo, no note', (t) async {
    final dir = Directory.systemTemp.createTempSync('seasons_note_on');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/bg.jpg')..writeAsBytesSync([1]);
    await _pump(
      t,
      initial: {
        'chat_background_photo_path': photo.path,
        'chat_background_photo_pattern': true,
      },
    );
    expect(find.byKey(const ValueKey('chat_seasons_photo_note')), findsNothing);
  });

  testWidgets('every season has a Preview under it', (t) async {
    await _pump(t);
    for (final season in ChatSeason.values) {
      expect(
        find.byKey(ValueKey('chat_season_preview_${season.name}')),
        findsOneWidget,
        reason: season.name,
      );
    }
  });

  testWidgets('Preview is text only, starting under the title', (t) async {
    await _pump(t);
    final button = find.byKey(const ValueKey('chat_season_preview_newYear'));
    expect(
      find.descendant(of: button, matching: find.byType(Icon)),
      findsNothing,
    );
    final label = find.descendant(of: button, matching: find.text('Preview'));
    final title = find.text('New Year');
    expect(
      (t.getTopLeft(label).dx - t.getTopLeft(title).dx).abs(),
      lessThan(1),
    );
  });

  Future<void> openPreview(WidgetTester t, ChatSeason season) async {
    final button = find.byKey(ValueKey('chat_season_preview_${season.name}'));
    await t.ensureVisible(button);
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
  }

  AttuneChatWallpaper previewWallpaper(WidgetTester t) =>
      t.widget<AttuneChatWallpaper>(
        find.byKey(const ValueKey('chat_season_preview_wallpaper')),
      );

  testWidgets('Preview shows that season on the Attune pattern', (t) async {
    await _pump(t, initial: {'chat_seasons': ['christmas']});
    await openPreview(t, ChatSeason.christmas);
    expect(find.byType(ChatSeasonPreviewScreen), findsOneWidget);
    final wall = previewWallpaper(t);
    expect(wall.patternAsset, ChatPatternKey.christmas.asset);
    expect(wall.photo, isNull);
    expect(wall.showPattern, isTrue);
    expect(find.text('Merry Christmas'), findsOneWidget);
    // On, on the pattern: nothing keeps it from showing.
    expect(find.byKey(const ValueKey('chat_season_preview_note')), findsNothing);
  });

  testWidgets('both Eids preview the Eid tile', (t) async {
    await _pump(t);
    await openPreview(t, ChatSeason.eidAlAdha);
    expect(previewWallpaper(t).patternAsset, ChatPatternKey.eid.asset);
    expect(find.text('Eid Mubarak'), findsOneWidget);
  });

  testWidgets('a season that is off says to turn it on', (t) async {
    // Everything starts on (owner 2026-12-10): this person turned it off.
    await _pump(t, initial: {'chat_seasons': ['newYear']});
    await openPreview(t, ChatSeason.ramadan);
    expect(previewWallpaper(t).patternAsset, ChatPatternKey.ramadan.asset);
    expect(
      find.text('Turn this on to see it in your chat on the day.'),
      findsOneWidget,
    );
  });

  testWidgets('with Plain, it still shows and says why it would not', (
    t,
  ) async {
    await _pump(
      t,
      initial: {
        'chat_seasons': ['easter'],
        'chat_pattern_shown': false,
      },
    );
    await openPreview(t, ChatSeason.easter);
    expect(previewWallpaper(t).showPattern, isTrue);
    expect(
      find.text(
        'Your chat stays Plain. The garland, greeting and moment still come '
        'on the day; choose the Attune pattern to see the pattern too.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('over your photo, the season shows on the photo', (t) async {
    final dir = Directory.systemTemp.createTempSync('seasons_preview');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/bg.jpg')..writeAsBytesSync([1]);
    await _pump(
      t,
      initial: {
        'chat_seasons': ['christmas'],
        'chat_background_photo_path': photo.path,
        'chat_background_photo_pattern': true,
        'chat_background_photo_pattern_opacity': 0.3,
      },
    );
    await openPreview(t, ChatSeason.christmas);
    final wall = previewWallpaper(t);
    expect(wall.photo, isA<FileImage>());
    expect(wall.photoPattern, isTrue);
    expect(wall.photoPatternOpacity, 0.3);
    expect(wall.patternAsset, ChatPatternKey.christmas.asset);
    expect(find.byKey(const ValueKey('chat_season_preview_note')), findsNothing);
  });

  testWidgets('photo without the pattern: shown anyway, with a note', (
    t,
  ) async {
    final dir = Directory.systemTemp.createTempSync('seasons_preview_off');
    addTearDown(() => dir.deleteSync(recursive: true));
    final photo = File('${dir.path}/bg.jpg')..writeAsBytesSync([1]);
    await _pump(
      t,
      initial: {
        'chat_seasons': ['christmas'],
        'chat_background_photo_path': photo.path,
      },
    );
    await openPreview(t, ChatSeason.christmas);
    expect(previewWallpaper(t).photoPattern, isTrue);
    expect(
      find.text(
        'Your photo stays. The garland, greeting and moment still come on the '
        'day; turn on Show pattern for your photo to see the pattern too.',
      ),
      findsOneWidget,
    );
  });
  // Day touches in the preview (owner 2026-12-10).
  testWidgets('Preview shows the day touches for that season', (t) async {
    await _pump(t, initial: {'chat_seasons': ['christmas']});
    await openPreview(t, ChatSeason.christmas);
    final look = dayLookFor(ChatPatternKey.christmas)!;
    expect(previewWallpaper(t).patternTint, look.tint(Brightness.light));
    expect(
      find.byKey(const ValueKey('chat_season_preview_garland')),
      findsOneWidget,
    );
    expect(find.text('On Conversations and in your chat'), findsOneWidget);
    expect(find.byKey(const ValueKey('day-hat-santa')), findsOneWidget);
    expect(find.text('Merry Christmas, my love'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('chat_season_preview_reaction')),
        matching: find.text(look.emoji),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Play the moment plays the day effect again', (t) async {
    await _pump(t, initial: {'chat_seasons': ['easter']});
    await openPreview(t, ChatSeason.easter);
    final layer = t.state<DayEffectLayerState>(find.byType(DayEffectLayer));
    // The welcome play has finished by the time the page settles.
    expect(layer.playing, isNull);
    final play = find.byKey(const ValueKey('chat_season_preview_play'));
    await t.ensureVisible(play);
    await t.tap(play);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(layer.playing, DayEffect.blossoms);
    await t.pumpAndSettle();
    expect(layer.playing, isNull);
  });

  testWidgets('with reduce motion, no Play the moment', (t) async {
    await _pump(t, initial: {'chat_seasons': ['christmas']});
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpAndSettle();
    await openPreview(t, ChatSeason.christmas);
    expect(
      find.byKey(const ValueKey('chat_season_preview_play')),
      findsNothing,
    );
    // The still touches stay.
    expect(find.byKey(const ValueKey('day-hat-santa')), findsOneWidget);
  });

  for (final (key, pattern, greeting) in const [
    ('anniversary', ChatPatternKey.anniversary, 'Happy anniversary, my love'),
    ('milestone', ChatPatternKey.milestone, 'Day 1,000 together, my love'),
    ('birthday', ChatPatternKey.birthday, 'Happy birthday, my love'),
  ]) {
    testWidgets('$key has a Preview with its day touches', (t) async {
      await _pump(t);
      final button = find.byKey(ValueKey('chat_season_preview_$key'));
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      await t.tap(button);
      await t.pumpAndSettle();
      expect(previewWallpaper(t).patternAsset, pattern.asset);
      expect(find.text(greeting), findsOneWidget);
      expect(find.byKey(const ValueKey('day-hat-party')), findsOneWidget);
      // On by default: nothing keeps it from showing.
      expect(
        find.byKey(const ValueKey('chat_season_preview_note')),
        findsNothing,
      );
    });
  }
}
