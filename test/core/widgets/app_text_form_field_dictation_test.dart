// Dictation (plan 2026-12-03, Task 9): AppTextFormField(dictation: true).
// Off (the default) the field is exactly as before; on, it hosts the mic,
// keeps the heard words before any save reads the text, and grows a compact
// field to the mic's 48dp.
import 'package:attune/app/app.dart' show appLocalizationsDelegates;
import 'package:attune/app/theme/design_tokens.dart';
import 'dart:async';

import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dictation/support/dictation_test_overrides.dart';
import '../dictation/support/fake_dictation_service.dart';

Widget _app(Widget body, {FakeDictationService? fake, bool flag = true}) {
  final app = MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: body)),
  );
  if (fake == null) return app;
  return ProviderScope(
    overrides: dictationTestOverrides(fake, flag: flag),
    child: app,
  );
}

Future<void> _start(WidgetTester tester, FakeDictationService fake) async {
  await tester.tap(find.byType(DictationMicButton));
  await tester.pump();
  await tester.pump();
  fake.emitStarted();
  await tester.pump();
}

double _textWidth(WidgetTester tester) =>
    tester.getSize(find.byType(EditableText)).width;

void main() {
  testWidgets('dictation off: identical to before', (tester) async {
    final c = TextEditingController(text: 'x');
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(AppTextFormField(label: 'Title', controller: c), fake: FakeDictationService()),
    );
    await tester.pump();
    expect(find.byType(DictationMicButton), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration?.suffixIcon, isNull);
    expect(field.onTapOutside, isNull);
    expect(field.showCursor, isNull);
    expect(field.scrollController, isNull);
    expect(field.decoration?.hintText, isNull);
  });

  testWidgets(
    'dictation on, flag off or no ProviderScope: no mic and no reserved space',
    (tester) async {
      await tester.pumpWidget(_app(const AppTextFormField(label: 'Title')));
      final plain = _textWidth(tester);

      final c1 = DictationTextEditingController();
      addTearDown(c1.dispose);
      await tester.pumpWidget(
        _app(AppTextFormField(label: 'Title', controller: c1, dictation: true)),
      );
      expect(find.byType(DictationMicButton), findsNothing);
      expect(_textWidth(tester), plain);

      final c2 = DictationTextEditingController();
      addTearDown(c2.dispose);
      await tester.pumpWidget(
        _app(
          AppTextFormField(label: 'Title', controller: c2, dictation: true),
          fake: FakeDictationService(),
          flag: false,
        ),
      );
      await tester.pump();
      expect(find.byType(DictationMicButton), findsNothing);
      expect(_textWidth(tester), plain);
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.suffixIcon,
        isNull,
      );
    },
  );

  testWidgets(
    'dictation on: a mic named Dictate at the end; an existing suffix stays after it',
    (tester) async {
      final handle = tester.ensureSemantics();
      final c = DictationTextEditingController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _app(
          AppTextFormField(
            label: 'Title',
            controller: c,
            dictation: true,
            suffixIcon: const Icon(Icons.close_rounded),
          ),
          fake: FakeDictationService(),
        ),
      );
      await tester.pump();
      expect(find.byType(DictationMicButton), findsOneWidget);
      expect(find.bySemanticsLabel('Dictate'), findsOneWidget);
      final mic = tester.getCenter(find.byType(DictationMicButton));
      final close = tester.getCenter(find.byIcon(Icons.close_rounded));
      expect(mic.dx, lessThan(close.dx));
      expect(tester.getSize(find.byType(DictationMicButton)), const Size(48, 48));
      handle.dispose();
    },
  );

  testWidgets('final words land at the cursor and onChanged fires once with them', (
    tester,
  ) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController(text: 'Buy eggs');
    addTearDown(c.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: 'Item',
          controller: c,
          dictation: true,
          onChanged: changes.add,
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('and');
    fake.emitWords('and milk');
    await tester.pump();
    expect(c.text, 'Buy eggs');
    expect(changes, isEmpty);
    fake.emitWords('and milk', isFinal: true);
    await tester.pump();
    expect(c.text, 'Buy eggs and milk');
    expect(changes, ['Buy eggs and milk']);
  });

  testWidgets('Save tapped mid-dictation saves the heard words', (tester) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    String? saved;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            AppTextFormField(label: 'What for', controller: c, dictation: true),
            TextButton(onPressed: () => saved = c.text, child: const Text('Save')),
          ],
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('buy milk');
    await tester.pump();
    expect(c.text, isEmpty, reason: 'provisional words are painted only');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(saved, 'Buy milk');
    expect(fake.cancelCalls, 1);
  });

  testWidgets('focus moving away keeps the heard words', (tester) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    final other = FocusNode();
    addTearDown(other.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            AppTextFormField(label: 'Title', controller: c, dictation: true),
            Focus(focusNode: other, child: const SizedBox(height: 10)),
          ],
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('weekend away');
    await tester.pump();
    other.requestFocus();
    await tester.pump();
    expect(c.text, 'Weekend away');
    expect(c.isDictating, isFalse);
  });

  testWidgets('Done gives onFieldSubmitted the text with the dictated words', (
    tester,
  ) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    final submitted = <String>[];
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: 'Title',
          controller: c,
          dictation: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: submitted.add,
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('picnic by the lake');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, ['Picnic by the lake']);
    expect(c.text, 'Picnic by the lake');
  });

  testWidgets('a compact field grows to 48 only with dictation on', (
    tester,
  ) async {
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: '',
          controller: c,
          isSmall: true,
          height: FormTokens.compactFieldHeight,
        ),
        fake: FakeDictationService(),
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(find.byType(TextFormField)).height,
      FormTokens.compactFieldHeight,
    );
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: '',
          controller: c,
          isSmall: true,
          height: FormTokens.compactFieldHeight,
          dictation: true,
        ),
        fake: FakeDictationService(),
      ),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(TextFormField)).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an owned controller supports dictation', (tester) async {
    final fake = FakeDictationService();
    final changes = <String>[];
    await tester.pumpWidget(
      _app(
        AppTextFormField(label: 'Note', dictation: true, onChanged: changes.add),
        fake: fake,
      ),
    );
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller,
      isA<DictationTextEditingController>(),
    );
    await _start(tester, fake);
    fake.emitWords('call mum', isFinal: true);
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Call mum',
    );
    expect(changes, ['Call mum']);
  });

  testWidgets('the hint steps aside and the caret hides while words show', (
    tester,
  ) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: 'Title',
          hintText: 'Name this plan',
          controller: c,
          dictation: true,
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    TextField field() => tester.widget<TextField>(find.byType(TextField));
    expect(field().decoration?.hintText, 'Name this plan');
    await _start(tester, fake);
    fake.emitWords('beach day');
    await tester.pump();
    expect(field().decoration?.hintText, isNull);
    expect(field().showCursor, isFalse);
    fake.emitWords('beach day', isFinal: true);
    await tester.pump();
    expect(field().decoration?.hintText, 'Name this plan');
    expect(field().showCursor, isNull);
  });

  testWidgets('words past the edge of a one-line field stay in view', (
    tester,
  ) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 220,
          child: AppTextFormField(label: 'Title', controller: c, dictation: true),
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords(
      'a long weekend away by the sea with the whole family and the dog',
    );
    await tester.pump(); // the words are laid out; the field follows them
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 200));
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(EditableText),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.pixels, greaterThan(0));
    expect(scrollable.position.pixels, scrollable.position.maxScrollExtent);
  });

  testWidgets('removing the field while dictating stops cleanly', (tester) async {
    final fake = FakeDictationService();
    await tester.pumpWidget(
      _app(const AppTextFormField(label: 'Note', dictation: true), fake: fake),
    );
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('half a thought');
    await tester.pump();
    await tester.pumpWidget(_app(const SizedBox(), fake: fake));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(fake.cancelCalls, 1);
    // Late results reach nothing.
    fake.emitWords('more', isFinal: true);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('obscured fields never take dictation', (tester) async {
    expect(
      () => AppTextFormField(label: 'PIN', obscureText: true, dictation: true),
      throwsAssertionError,
    );
    expect(
      () => AppTextFormField(
        label: 'Title',
        controller: TextEditingController(),
        dictation: true,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('Escape or other keys pass through untouched (no ProviderScope)', (
    tester,
  ) async {
    // A dictation field without a scope behaves as a plain field.
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(AppTextFormField(label: 'Title', controller: c, dictation: true)),
    );
    await tester.enterText(find.byType(TextField), 'typed');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(c.text, 'typed');
  });

  group('the flag as the app starts (review fix I8)', () {
    Future<Widget> realFlag(Widget body, Map<String, Object> stored, Completer<bool> read) async {
      SharedPreferences.setMockInitialValues(stored);
      final prefs = await SharedPreferences.getInstance();
      return ProviderScope(
        overrides: [
          ...dictationTestOverrides(FakeDictationService(), overrideFlag: false),
          sharedPreferencesProvider.overrideWithValue(prefs),
          dictationFlagReaderProvider.overrideWithValue(() => read.future),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: body)),
        ),
      );
    }

    testWidgets('cold start with the flag known on: the mic is there on the first frame', (tester) async {
      final c = DictationTextEditingController();
      addTearDown(c.dispose);
      final read = Completer<bool>();
      await tester.pumpWidget(await realFlag(
        AppTextFormField(label: 'Title', controller: c, dictation: true),
        {kDictationFlagCacheKey: true},
        read,
      ));
      expect(find.byType(DictationMicButton), findsOneWidget);
      // Offline: the read fails; the mic stays.
      read.completeError(Exception('offline'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(DictationMicButton), findsOneWidget);
    });

    testWidgets('nothing known yet: the mic\'s place is kept, and it fades in without moving the text', (tester) async {
      final c = DictationTextEditingController();
      addTearDown(c.dispose);
      final read = Completer<bool>();
      await tester.pumpWidget(await realFlag(
        AppTextFormField(
          label: '',
          controller: c,
          dictation: true,
          isSmall: true,
          height: FormTokens.compactFieldHeight,
        ),
        {},
        read,
      ));
      expect(find.byType(DictationMicButton), findsNothing);
      final width = _textWidth(tester);
      final height = tester.getSize(find.byType(TextFormField)).height;
      expect(height, kMinInteractiveDimension, reason: 'the compact field already holds the mic');
      read.complete(true);
      await tester.pump();
      await tester.pump();
      expect(find.byType(DictationMicButton), findsOneWidget);
      expect(_textWidth(tester), width, reason: 'no layout jump');
      expect(tester.getSize(find.byType(TextFormField)).height, height);
      final fade = tester.widget<FadeTransition>(find
          .ancestor(of: find.byType(DictationMicButton), matching: find.byType(FadeTransition))
          .first);
      expect(fade.opacity.value, lessThan(1), reason: 'it fades in');
      await tester.pumpAndSettle();
      expect(fade.opacity.value, 1);
    });
  });

  testWidgets('a field\'s maxLength holds for dictated words (owned controller)', (tester) async {
    final fake = FakeDictationService();
    await tester.pumpWidget(
      _app(const AppTextFormField(label: 'Item', dictation: true, maxLength: 12), fake: fake),
    );
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Buy eggs');
    await tester.pump();
    await _start(tester, fake);
    fake.emitWords('and milk', isFinal: true);
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'Buy eggs and');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a field\'s input formatters hold for dictated words', (tester) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController(text: '12');
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _app(
        AppTextFormField(
          label: 'Count',
          controller: c,
          dictation: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        fake: fake,
      ),
    );
    await tester.pump();
    c.selection = const TextSelection.collapsed(offset: 2);
    await _start(tester, fake);
    fake.emitWords('34', isFinal: true);
    await tester.pump();
    expect(c.text, '1234');
    await tester.pump(const Duration(seconds: 1));
  });
}
