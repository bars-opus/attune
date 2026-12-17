import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/day_look/day_effect.dart';
import 'package:attune/features/chat/presentation/day_look/day_greeting.dart';
import 'package:attune/features/chat/presentation/day_look/day_hat.dart';
import 'package:attune/features/chat/presentation/day_look/day_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

final _now = DateTime(2026, 12, 25, 10);

Message _message(
  String text, {
  String id = 'm1',
  String? client,
  DateTime? at,
  bool mine = false,
  bool deleted = false,
}) => Message(
  id: id,
  clientMessageId: client ?? 'c-$id',
  relationshipId: 'rel-1',
  senderId: mine ? 'me' : 'partner',
  content: text,
  createdAt: at ?? _now.subtract(const Duration(seconds: 5)),
  status: MessageStatus.sent,
  isMine: mine,
  deletedAt: deleted ? _now : null,
);

Widget _layer(GlobalKey<DayEffectLayerState> key, {bool still = false}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Scaffold(
          body: Stack(
            children: [
              const Text('chat'),
              Positioned.fill(child: DayEffectLayer(key: key)),
            ],
          ),
        ),
      ),
    );

final _effect = find.byKey(const ValueKey('day-effect'));

void main() {
  group('the day effect', () {
    for (final key in ChatPatternKey.values) {
      if (key == ChatPatternKey.standard) continue;
      testWidgets('${key.name}: plays about three and a half seconds, '
          'then leaves nothing behind', (tester) async {
        final layer = GlobalKey<DayEffectLayerState>();
        await tester.pumpWidget(_layer(layer));
        expect(_effect, findsNothing);
        layer.currentState!.play(dayLookFor(key)!);
        await tester.pump();
        expect(_effect, findsOneWidget);
        expect(layer.currentState!.playing, dayLookFor(key)!.effect);
        // Every stage paints.
        for (var i = 0; i < 36; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(milliseconds: 200));
        expect(_effect, findsNothing);
        expect(layer.currentState!.playing, isNull);
        expect(tester.takeException(), isNull);
      });
    }

    test("Valentine's: gift boxes, not petals (owner 2026-12-10)", () {
      expect(dayLookFor(ChatPatternKey.valentines)!.effect, DayEffect.gifts);
    });

    test("a birthday: the milestone's party, with a cake", () {
      final birthday = dayLookFor(ChatPatternKey.birthday)!;
      final milestone = dayLookFor(ChatPatternKey.milestone)!;
      expect(birthday.effect, DayEffect.birthdayCake);
      expect(birthday.garland, milestone.garland);
      expect(birthday.hat, DayHat.party);
      expect(birthday.emoji, '🎂');
      expect(isDayGreeting(birthday, 'Happy birthday my love!'), isTrue);
    });

    testWidgets('DayMomentStage: play from the builder, a touch fades it', (
      tester,
    ) async {
      late void Function(DayLook) play;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DayMomentStage(
            builder: (context, p) {
              play = p;
              return const Scaffold(body: Text('screen'));
            },
          ),
        ),
      );
      play(dayLookFor(ChatPatternKey.valentines)!);
      await tester.pump();
      expect(_effect, findsOneWidget);
      await tester.tap(find.text('screen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(_effect, findsNothing);
    });

    testWidgets('it never takes a touch', (tester) async {
      final layer = GlobalKey<DayEffectLayerState>();
      await tester.pumpWidget(_layer(layer));
      layer.currentState!.play(dayLookFor(ChatPatternKey.christmas)!);
      await tester.pump();
      expect(
        find.ancestor(of: _effect, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
      await tester.pump(DayEffectLayer.duration);
      await tester.pump();
    });

    testWidgets('a touch fades it out early', (tester) async {
      final layer = GlobalKey<DayEffectLayerState>();
      await tester.pumpWidget(_layer(layer));
      layer.currentState!.play(dayLookFor(ChatPatternKey.newYear)!);
      await tester.pump(const Duration(milliseconds: 500));
      layer.currentState!.skip();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(_effect, findsNothing);
    });

    testWidgets('reduce motion: it does not play', (tester) async {
      final layer = GlobalKey<DayEffectLayerState>();
      await tester.pumpWidget(_layer(layer, still: true));
      layer.currentState!.play(dayLookFor(ChatPatternKey.milestone)!);
      await tester.pump();
      expect(_effect, findsNothing);
    });
  });

  group('greetings', () {
    final christmas = dayLookFor(ChatPatternKey.christmas)!;
    final valentines = dayLookFor(ChatPatternKey.valentines)!;

    test('a greeting is found in any case, spacing or apostrophe', () {
      expect(isDayGreeting(christmas, 'Merry Christmas!!'), isTrue);
      expect(isDayGreeting(christmas, 'merry   CHRISTMAS my love 🎄'), isTrue);
      expect(isDayGreeting(christmas, 'Happy Christmas x'), isTrue);
      expect(isDayGreeting(valentines, 'Happy Valentine’s babe'), isTrue);
      expect(isDayGreeting(valentines, "happy valentine's"), isTrue);
      expect(
        isDayGreeting(christmas, 'what do you want for christmas'),
        isFalse,
      );
      expect(isDayGreeting(christmas, 'merry christmases'), isFalse);
    });

    test('a new greeting plays once, sent or arriving', () {
      final watch = DayGreetingWatch();
      final hello = _message('hello', id: 'm0');
      final greeting = _message('Merry Christmas ❤️', id: 'm1');
      expect(
        watch.shouldPlay(christmas, [hello], [hello, greeting], _now),
        isTrue,
      );
      // The same list again: already played.
      expect(
        watch.shouldPlay(christmas, [hello], [hello, greeting], _now),
        isFalse,
      );
    });

    test(
      'my own greeting plays once, not again when the server confirms it',
      () {
        final watch = DayGreetingWatch();
        final sending = _message(
          'Merry Christmas',
          id: 'local-1',
          client: 'c-9',
          mine: true,
        );
        final confirmed = _message(
          'Merry Christmas',
          id: 'server-1',
          client: 'c-9',
          mine: true,
        );
        expect(watch.shouldPlay(christmas, const [], [sending], _now), isTrue);
        expect(
          watch.shouldPlay(christmas, [sending], [confirmed], _now),
          isFalse,
        );
      },
    );

    test('history loading in, an old greeting or a deleted one: nothing', () {
      final watch = DayGreetingWatch();
      final old = _message(
        'Merry Christmas',
        id: 'm-old',
        at: _now.subtract(const Duration(hours: 3)),
      );
      expect(watch.shouldPlay(christmas, const [], [old], _now), isFalse);
      final deleted = _message('Merry Christmas', id: 'm-del', deleted: true);
      expect(watch.shouldPlay(christmas, const [], [deleted], _now), isFalse);
    });

    test('an ordinary day: nothing', () {
      final watch = DayGreetingWatch();
      final greeting = _message('Merry Christmas');
      expect(watch.shouldPlay(null, const [], [greeting], _now), isFalse);
    });
  });

  group('reactions', () {
    test('an ordinary day: the everyday six', () {
      expect(dayReactionEmojis(null), ['❤️', '👍', '😂', '🥹', '🤗', '😢']);
    });

    test('a special day: its emoji first, the bar the same width', () {
      final emojis = dayReactionEmojis(dayLookFor(ChatPatternKey.easter));
      expect(emojis.first, '🐣');
      expect(emojis, hasLength(6));
      expect(emojis, isNot(contains('😢')));
    });
  });

  group('the header hat', () {
    Widget hatted(DayLook? look, {bool still = false}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: DayLookScope(
          look: look,
          child: const Center(
            child: DayHatted(
              size: 40,
              child: SizedBox(width: 40, height: 40, child: Text('avatar')),
            ),
          ),
        ),
      ),
    );

    testWidgets('an ordinary day: just the avatar', (tester) async {
      await tester.pumpWidget(hatted(null));
      expect(
        find.byWidgetPredicate(
          (w) => w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('day-hat'),
        ),
        findsNothing,
      );
      expect(find.text('avatar'), findsOneWidget);
    });

    for (final key in ChatPatternKey.values) {
      if (key == ChatPatternKey.standard) continue;
      testWidgets('${key.name}: the avatar wears its hat', (tester) async {
        final look = dayLookFor(key)!;
        await tester.pumpWidget(hatted(look));
        await tester.pump(const Duration(milliseconds: 700));
        expect(
          find.byKey(ValueKey('day-hat-${look.hat.name}')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the faith days wear a badge, not a hat', (tester) async {
      for (final key in [ChatPatternKey.ramadan, ChatPatternKey.eid]) {
        expect(dayLookFor(key)!.hat, DayHat.crescent);
      }
    });

    testWidgets('reduce motion: the hat is just there', (tester) async {
      await tester.pumpWidget(
        hatted(dayLookFor(ChatPatternKey.christmas), still: true),
      );
      expect(find.byKey(const ValueKey('day-hat-santa')), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    });
  });
}
