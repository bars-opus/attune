import 'dart:io';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/widgets/app_radio.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:attune/features/chat/presentation/widgets/chat_background_sheet.dart';
import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:attune/features/settings/data/chat_pattern_preference.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _Choice {
  const _Choice(this.selected);
  final bool selected;
}

void main() {
  late Directory root;
  late File picked;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('chat_bg_sheet');
    picked = File('${root.path}/picked.png')
      ..writeAsBytesSync(img.encodePng(img.Image(width: 2, height: 2)));
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => root.delete(recursive: true));

  Future<ProviderContainer> pump(
    WidgetTester t, {
    Future<File?> Function()? pick,
  }) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        chatBackgroundPhotoProvider.overrideWith(
          (ref) => ChatBackgroundPhotoNotifier(
            prefs,
            directory: () async => Directory('${root.path}/support'),
          ),
        ),
        chatBackgroundPickerProvider.overrideWithValue(
          pick ?? () async => picked,
        ),
      ],
    );
    addTearDown(container.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => const MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(body: ChatBackgroundSheet()),
              ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return container;
  }

  /// Real file work (copy, delete) finishes outside the test clock.
  Future<void> settleIo(WidgetTester t) async {
    // Real copies and deletes: room for a busy machine (full suite).
    for (var i = 0; i < 15; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();
  }

  Future<void> savePhoto(WidgetTester t, ProviderContainer c) async {
    await t.runAsync(
      () => c.read(chatBackgroundPhotoProvider.notifier).save(picked, dim: 0.3),
    );
    await t.pumpAndSettle();
  }

  /// Whether a choice's radio is on; Your photo has no radio, so it
  /// reads as chosen when its row says so.
  _Choice card(WidgetTester t, String label) {
    final row = find.widgetWithText(InfoRowWidget, label);
    final radio = find.descendant(of: row, matching: find.byType(AppRadio));
    if (radio.evaluate().isNotEmpty) {
      return _Choice(t.widget<AppRadio>(radio).selected);
    }
    return _Choice(t.widget<InfoRowWidget>(row).subtitle.startsWith('In use'));
  }

  testWidgets('three choices; the pattern is chosen at first', (t) async {
    await pump(t);
    // One card, like Chat settings (owner 2026-12-10): rows with dividers,
    // radios on the first two, an arrow on Your photo (it opens a page).
    expect(find.byType(CardInkWell), findsOneWidget);
    InfoRowWidget row(String title) =>
        t.widget<InfoRowWidget>(find.widgetWithText(InfoRowWidget, title));
    expect(row('Attune pattern').showDivider, isTrue);
    expect(row('Plain').showDivider, isTrue);
    expect(row('Your photo').showDivider, isFalse);
    expect(row('Attune pattern').leadingWidget, isA<AppRadio>());
    expect(row('Plain').leadingWidget, isA<AppRadio>());
    expect(row('Your photo').leadingWidget, isNull);
    expect(row('Your photo').showTrailingArrow, isTrue);
    expect(row('Attune pattern').showTrailingArrow, isFalse);
    expect(card(t, 'Attune pattern').selected, isTrue);
    expect(card(t, 'Plain').selected, isFalse);
    expect(card(t, 'Your photo').selected, isFalse);
    expect(
      find.text('Only you see your background. Your partner keeps their own.'),
      findsOneWidget,
    );
  });

  testWidgets('Plain turns the pattern off', (t) async {
    final c = await pump(t);
    await t.tap(find.text('Plain'));
    await settleIo(t);
    expect(c.read(chatPatternPreferenceProvider), isFalse);
    expect(card(t, 'Plain').selected, isTrue);
  });

  testWidgets('Your photo: the pick is saved at once, then its preview', (
    t,
  ) async {
    final c = await pump(t);
    await t.tap(find.text('Your photo'));
    await settleIo(t);
    final photo = c.read(chatBackgroundPhotoProvider)!;
    expect(photo.dim, ChatBackgroundPhoto.defaultDim);
    expect(photo.file.existsSync(), isTrue);
    expect(find.byType(ChatBackgroundPreviewScreen), findsOneWidget);
    expect(find.text('Set background'), findsNothing);
    expect(find.text('Choose another photo'), findsOneWidget);

    // Leaving keeps it.
    await t.pageBack();
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider), isNotNull);
    expect(card(t, 'Your photo').selected, isTrue);
    expect(find.text('Choose another photo'), findsNothing);
  });

  testWidgets('the dim panel: rounder corners, a little see-through', (
    t,
  ) async {
    await pump(t);
    await t.tap(find.text('Your photo'));
    await settleIo(t);
    final panel = t.widget<Container>(
      find.byKey(const ValueKey('chat-background-panel')),
    );
    final box = panel.decoration! as BoxDecoration;
    expect(box.borderRadius, BorderRadiusTokens.floatingNavAll);
    expect(box.color!.a, lessThan(1));
    expect(box.color!.a, greaterThan(0.7));
  });

  testWidgets('a cancelled pick changes nothing', (t) async {
    final c = await pump(t, pick: () async => null);
    await t.tap(find.text('Your photo'));
    await t.pumpAndSettle();
    expect(find.byType(ChatBackgroundPreviewScreen), findsNothing);
    expect(c.read(chatBackgroundPhotoProvider), isNull);
  });

  testWidgets('back to the pattern deletes the photo', (t) async {
    final c = await pump(t);
    await savePhoto(t, c);
    final file = c.read(chatBackgroundPhotoProvider)!.file;
    expect(card(t, 'Your photo').selected, isTrue);
    await t.tap(find.text('Attune pattern'));
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider), isNull);
    expect(c.read(chatPatternPreferenceProvider), isTrue);
    expect(file.existsSync(), isFalse);
  });

  testWidgets('no title beside the close', (t) async {
    await pump(t);
    expect(find.text('Chat background'), findsNothing);
  });

  testWidgets('a saved photo: its preview saves the dim as it moves', (
    t,
  ) async {
    var picks = 0;
    final c = await pump(
      t,
      pick: () async {
        picks++;
        return picked;
      },
    );
    await savePhoto(t, c);
    await t.tap(find.text('Your photo'));
    await t.pumpAndSettle();
    expect(picks, 0);
    expect(
      t.widget<AttuneChatWallpaper>(find.byType(AttuneChatWallpaper)).photoDim,
      0.3,
    );
    expect(find.text('Set background'), findsNothing);
    expect(find.text('Choose another photo'), findsOneWidget);

    final slider = t.widget<Slider>(find.byType(Slider));
    slider.onChanged!(0.55);
    slider.onChangeEnd!(0.55);
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider)!.dim, 0.55);
  });

  testWidgets('a saved photo: Choose another photo picks and saves', (t) async {
    var picks = 0;
    final c = await pump(
      t,
      pick: () async {
        picks++;
        return picked;
      },
    );
    await savePhoto(t, c);
    final first = c.read(chatBackgroundPhotoProvider)!.file.path;
    await t.tap(find.text('Your photo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Choose another photo'));
    await settleIo(t);
    expect(picks, 1);
    // Saved at once, and its preview is open again.
    expect(c.read(chatBackgroundPhotoProvider)!.file.path, isNot(first));
    expect(find.byType(ChatBackgroundPreviewScreen), findsOneWidget);
    expect(find.text('Choose another photo'), findsOneWidget);
  });

  testWidgets('a saved photo: a cancelled new pick keeps the old one', (
    t,
  ) async {
    var cancel = false;
    final c = await pump(t, pick: () async => cancel ? null : picked);
    await savePhoto(t, c);
    final first = c.read(chatBackgroundPhotoProvider)!.file.path;
    await t.tap(find.text('Your photo'));
    await t.pumpAndSettle();
    cancel = true;
    await t.tap(find.text('Choose another photo'));
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider)!.file.path, first);
  });

  testWidgets('the choices reach close to the sheet edges', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Builder(
                  builder:
                      (c) => TextButton(
                        onPressed: () => showChatBackgroundSheet(c),
                        child: const Text('open'),
                      ),
                ),
              ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final left = t.getTopLeft(find.byType(CardInkWell).first).dx;
    expect(left, lessThanOrEqualTo(Spacing.sm + Spacing.xs + 1));

    // Only as tall as its choices (owner 2026-12-10): under half the
    // screen, everything still in view, nothing cut off.
    final sheetTop = t.getTopLeft(find.byType(ChatBackgroundSheet)).dy;
    expect(844 - sheetTop, lessThan(844 / 2));
    final note = find.text(
      'Only you see your background. Your partner keeps their own.',
    );
    await t.scrollUntilVisible(
      note,
      50,
      scrollable: find.descendant(
        of: find.byType(ChatBackgroundSheet),
        matching: find.byType(Scrollable),
      ).first,
    );
    await t.ensureVisible(note);
    await t.pumpAndSettle();
    expect(t.getBottomLeft(note).dy, lessThanOrEqualTo(844));
    expect(t.takeException(), isNull);
  });

  testWidgets('Show pattern in the preview: off, then on and saved', (
    t,
  ) async {
    final c = await pump(t);
    await t.tap(find.text('Your photo'));
    await settleIo(t);
    AttuneChatWallpaper wallpaper() =>
        t.widget<AttuneChatWallpaper>(find.byType(AttuneChatWallpaper));
    expect(wallpaper().photoPattern, isFalse);
    final toggle = t.widget<InfoRowWidget>(
      find.byKey(const ValueKey('chat_background_pattern_toggle')),
    );
    expect(toggle.title, 'Show pattern');
    expect(toggle.toggleValue, isFalse);
    toggle.onToggleChanged!(true);
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider)!.showPattern, isTrue);
    expect(wallpaper().photoPattern, isTrue);
  });

  testWidgets('Pattern strength: a slider while Show pattern is on, saved', (
    t,
  ) async {
    final c = await pump(t);
    await t.tap(find.text('Your photo'));
    await settleIo(t);
    final strength = find.byKey(const ValueKey('chat_background_pattern_opacity'));
    expect(strength, findsNothing);
    t
        .widget<InfoRowWidget>(
          find.byKey(const ValueKey('chat_background_pattern_toggle')),
        )
        .onToggleChanged!(true);
    await settleIo(t);
    expect(strength, findsOneWidget);
    final slider = t.widget<Slider>(strength);
    expect(slider.value, ChatBackgroundPhoto.defaultPatternOpacity);
    slider.onChanged!(0.3);
    slider.onChangeEnd!(0.3);
    await settleIo(t);
    expect(c.read(chatBackgroundPhotoProvider)!.patternOpacity, 0.3);
    expect(
      t.widget<AttuneChatWallpaper>(find.byType(AttuneChatWallpaper))
          .photoPatternOpacity,
      0.3,
    );
  });

  testWidgets('the preview: a white title; the slider is Pattern opacity', (
    t,
  ) async {
    await pump(t);
    await t.tap(find.text('Your photo'));
    await settleIo(t);
    final title = t.widget<Text>(
      find.byKey(const ValueKey('chat_background_preview_title')),
    );
    expect(title.data, 'Preview');
    expect(title.style?.color, Colors.white);
    t
        .widget<InfoRowWidget>(
          find.byKey(const ValueKey('chat_background_pattern_toggle')),
        )
        .onToggleChanged!(true);
    await settleIo(t);
    expect(find.text('Pattern opacity'), findsOneWidget);
  });
}
