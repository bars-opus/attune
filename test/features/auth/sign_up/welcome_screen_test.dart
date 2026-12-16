// Spec 1 W2a: WL1 Welcome and RI-1/RI-2. Owner 2026-11-26: Welcome is the
// path question. Owner 2026-11-27: a card only selects (and opens up with
// its line ending in Read more); Continue starts sign-up on that path.
import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/services/shared_preferences_service.dart'
    hide preferencesServiceProvider;
import 'package:attune/features/auth/sign_up/data/path_docs.dart';
import 'package:attune/features/auth/sign_up/domain/country_names.dart';
import 'package:attune/features/auth/sign_up/domain/invite_code.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/invite_landing_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/welcome_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_typed_text.dart';
import 'package:attune/features/onboarding/data/onboarding_store.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

/// First launch is marked done only when [gate] completes (review M-1).
class _SlowFirstLaunch extends PreferencesService {
  _SlowFirstLaunch(super.prefs, this.gate);

  final Completer<void> gate;

  @override
  Future<void> setFirstLaunchCompleted() async {
    await gate.future;
    await super.setFirstLaunchCompleted();
  }
}

/// Picks [card] and taps Continue.
Future<void> _pickAndContinue(WidgetTester tester, String card) async {
  await tester.ensureVisible(find.text(card));
  await tester.tap(find.text(card));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
}

final _realOpener = legalPageOpener;

void main() {
  test('country lists read as a sentence', () {
    String name(String iso) =>
        countryNameFor(iso, special: const {'GB': 'the UK', 'US': 'the US'});
    String pair(String a, String b) => '$a and $b';
    expect(formatCountryList(const [], nameOf: name, pair: pair), '');
    expect(formatCountryList(const ['GH'], nameOf: name, pair: pair), 'Ghana');
    expect(
      formatCountryList(const ['GB', 'GH'], nameOf: name, pair: pair),
      'the UK and Ghana',
    );
    expect(
      formatCountryList(const ['GH', 'KE', 'GB'], nameOf: name, pair: pair),
      'Ghana, Kenya and the UK',
    );
    expect(countryNameFor('zz'), 'ZZ');
  });

  test('invite codes: six of A-Z and 2-9, any case, spaces ignored', () {
    expect(normalizeInviteCode('k7p 2qm'), 'K7P2QM');
    expect(normalizeInviteCode('K7P2Q'), isNull);
    expect(
      normalizeInviteCode('K7P2Q0'),
      isNull,
      reason: '0 is not in the set',
    );
    expect(normalizeInviteCode('K7P2QM1'), isNull);
  });

  testWidgets('asks what brings you, three paths, nothing preselected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    expect(find.text('How would you like to use Attune?'), findsOneWidget);
    for (final label in [
      'With my partner. A private space for the two of you.',
      "To meet someone. A few introductions a day. Only when it's mutual.",
      'Just for me. A private journal, quizzes and Healing, single or not.',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(
      find.text(
        'Your phone number is required to sign in.\nAttune is for adults 18+.',
      ),
      findsOneWidget,
    );
    await expectFlowGuidelines(tester);
    semantics.dispose();
  });

  testWidgets('the intro has the other ways in: none of them here', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    for (final gone in [
      'Get started',
      'I already have an account',
      'Read Opinions first',
    ]) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
  });

  // Owner 2026-11-27: no invite link on Welcome (the fallback lives on R1's
  // "My partner already invited me", and the code is in the message and on
  // the invite page).
  testWidgets('Welcome has no invite link', (tester) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    expect(find.text('I have an invite'), findsNothing);
  });

  for (final (card, target) in [
    ('With my partner', '/signup?entry=new&path=relationship'),
    ('To meet someone', '/signup?entry=new&path=dating'),
    ('Just for me', '/signup?entry=new&path=justMe'),
  ]) {
    testWidgets('"$card" then Continue marks first launch done and opens $target', (
      tester,
    ) async {
      final h = await pumpFlowScreen(
        tester,
        () => const WelcomeScreen(),
        routing: RoutingNotifier(isFirstLaunch: true, flowV2: true),
      );
      expect(PreferencesService(h.prefs).isFirstLaunch, isTrue);
      await _pickAndContinue(tester, card);
      await tester.pumpAndSettle();
      expect(h.location, target);
      expect(find.byType(BottomSheet), findsNothing, reason: 'no preview');
      expect(PreferencesService(h.prefs).isFirstLaunch, isFalse);
      expect(h.routing.isFirstLaunch, isFalse);
    });
  }

  // Fix round I-2: the guest tab's Get started opens Welcome with its own
  // back, which A1's Back then returns to.
  testWidgets('a back given to Welcome goes on to sign-up', (tester) async {
    final h = await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(backTo: '/home?tab=chat'),
    );
    await _pickAndContinue(tester, 'Just for me');
    await tester.pumpAndSettle();
    final uri = Uri.parse(h.location);
    expect(uri.path, '/signup');
    expect(uri.queryParameters, {
      'entry': 'new',
      'back': '/home?tab=chat',
      'path': 'justMe',
    });
  });

  testWidgets('with nothing under it, a given back is where Back goes', (
    tester,
  ) async {
    final h = await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(backTo: '/home?tab=chat'),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(h.location, '/home?tab=chat');
  });

  // Fix round M-3: one navigation and one count, however fast the taps.
  testWidgets('a second tap while leaving does nothing', (tester) async {
    final gate = Completer<void>();
    final h = await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(),
      routing: RoutingNotifier(isFirstLaunch: true, flowV2: true),
      overrides: [
        preferencesServiceProvider.overrideWith(
          (ref) => _SlowFirstLaunch(ref.watch(sharedPreferencesProvider), gate),
        ),
      ],
    );
    await _pickAndContinue(tester, 'With my partner');
    await tester.pump();
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(h.location, '/signup?entry=new&path=relationship');
    expect(h.metrics, ['welcome_preview:relationship']);
  });

  testWidgets('back with nothing under Welcome opens the intro', (
    tester,
  ) async {
    final h = await pumpFlowScreen(tester, () => const WelcomeScreen());
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(h.location, '/start');
  });

  // Owner 2026-12-15: Back from the name step comes back to Welcome with
  // the path still chosen, not cleared.
  testWidgets('a path handed back to Welcome is still chosen', (tester) async {
    await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(path: AppPath.dating),
    );
    final continueButton = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Continue'), matching: find.byType(FilledButton)),
    );
    expect(continueButton.onPressed, isNotNull, reason: 'the path is chosen');
    expect(
      find.textContaining("A few introductions a day. Only when it's mutual."),
      findsOneWidget,
      reason: 'the chosen card is open',
    );
  });

  testWidgets('a card selects without leaving; another card changes it', (
    tester,
  ) async {
    final h = await pumpFlowScreen(tester, () => const WelcomeScreen());
    final start = h.location;
    FilledButton continueButton() => tester.widget<FilledButton>(
      find.ancestor(of: find.text('Continue'), matching: find.byType(FilledButton)),
    );
    expect(continueButton().onPressed, isNull, reason: 'nothing picked yet');
    expect(find.textContaining('Read more'), findsNothing);
    expect(find.textContaining('A private space for the two of you.'), findsNothing);

    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    expect(h.location, start, reason: 'no navigation on select');
    expect(find.textContaining('A private space for the two of you.'), findsOneWidget);
    expect(find.textContaining('Read more'), findsOneWidget);
    expect(continueButton().onPressed, isNotNull);

    await tester.tap(find.text('Just for me'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A private space for the two of you.'), findsNothing);
    expect(find.textContaining('A private journal, quizzes and Healing, single or not.'), findsOneWidget);
    expect(find.textContaining('Read more'), findsOneWidget);
    expect(h.location, start);
  });

  testWidgets('a picked card opens as the manual\'s drawer: it grows '
      'through the middle, then settles', (tester) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    final card = find.ancestor(
      of: find.text('With my partner'),
      matching: find.byType(CardInkWell),
    );
    final closed = tester.getSize(card).height;
    await tester.tap(find.text('With my partner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final mid = tester.getSize(card).height;
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    final open = tester.getSize(card).height;
    expect(mid, greaterThan(closed));
    expect(mid, lessThan(open));
    expect(find.byType(DrawerSection), findsNWidgets(3));
  });

  testWidgets('picked, the icon rises into its circle from below', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    double iconY() => tester.getCenter(find.byIcon(Icons.favorite_outline)).dy;
    final rest = iconY();
    await tester.tap(find.text('With my partner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(iconY(), greaterThan(rest), reason: 'still coming up');
    await tester.pumpAndSettle();
    expect(iconY(), moreOrLessEquals(rest));
    expect(
      find.ancestor(
        of: find.byIcon(Icons.favorite_outline),
        matching: find.byType(ClipOval),
      ),
      findsOneWidget,
      reason: 'the circle hides it until it is in',
    );
  });

  testWidgets('picking a card ticks once; tapping it again does not', (
    tester,
  ) async {
    final haptics = FakeHaptics();
    await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(),
      overrides: [hapticsProvider.overrideWithValue(haptics)],
    );
    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    expect(haptics.lightCount, 1);
    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    expect(haptics.lightCount, 1, reason: 'already picked');
    await tester.tap(find.text('Just for me'));
    await tester.pumpAndSettle();
    expect(haptics.lightCount, 2);
  });

  testWidgets('Read more opens the path in detail, and stays on Welcome', (
    tester,
  ) async {
    final h = await pumpFlowScreen(tester, () => const WelcomeScreen());
    final start = h.location;
    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('Read more'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(h.location, start);
    expect(h.metrics, isEmpty);
  });

  testWidgets('the question types itself in, read out whole from the start', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    // pumpFlowScreen settles; replay the first frames on a fresh Welcome.
    await tester.pumpWidget(const SizedBox());
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    expect(find.bySemanticsLabel('How would you like to use Attune?'), findsOneWidget);
    final title = tester.widget<RichText>(
      find.descendant(
        of: find.byType(FlowTypedText),
        matching: find.byType(RichText),
      ),
    );
    final spans = (title.text as TextSpan).children!.first as TextSpan;
    final typed = spans.children!.first as TextSpan;
    expect(typed.text, 'How would you like to use Attune?', reason: 'done typing');
    semantics.dispose();
  });

  testWidgets('the three cards rise in and end fully shown', (tester) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    final fades = tester.widgetList<FadeTransition>(
      find.ancestor(
        of: find.byType(CardInkWell),
        matching: find.byType(FadeTransition),
      ),
    );
    final cardFades = fades.where((f) => f.opacity is CurvedAnimation);
    expect(cardFades, hasLength(3));
    for (final fade in cardFades) {
      expect(fade.opacity.value, 1);
    }
  });

  group('the way in from the intro', () {
    Widget build(double value, {bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Builder(
        builder:
            (context) => WelcomeScreen.transition(
              context,
              AlwaysStoppedAnimation(value),
              const AlwaysStoppedAnimation(0),
              const SizedBox(key: Key('page')),
            ),
      ),
    );

    testWidgets('a cross-fade, not a slide: hidden, then fully in', (
      tester,
    ) async {
      // The outer fade is the way in; the inner one is Welcome stepping
      // aside when sign-up covers it (owner 2026-11-28).
      await tester.pumpWidget(build(0));
      expect(tester.widget<FadeTransition>(find.byType(FadeTransition).first).opacity.value, 0);
      expect(find.byType(SlideTransition), findsNothing);
      await tester.pumpWidget(build(1));
      expect(tester.widget<FadeTransition>(find.byType(FadeTransition).first).opacity.value, 1);
      expect(tester.widget<ScaleTransition>(find.byType(ScaleTransition)).scale.value, 1);
    });

    testWidgets('with reduce motion the page is simply there', (tester) async {
      await tester.pumpWidget(build(0, reduceMotion: true));
      expect(find.byType(FadeTransition), findsNothing);
      expect(find.byKey(const Key('page')), findsOneWidget);
    });
  });

  testWidgets('with reduce motion the question is there at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: FlowTypedText('How would you like to use Attune?'),
        ),
      ),
    );
    final rich = tester.widget<RichText>(find.byType(RichText));
    final typed = ((rich.text as TextSpan).children!.first as TextSpan)
        .children!
        .first as TextSpan;
    expect(typed.text, 'How would you like to use Attune?');
  });

  testWidgets('mid-typing, part of the question is shown and none reflows', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: FlowTypedText('How would you like to use Attune?')),
      ),
    );
    final full = tester.getSize(find.byType(RichText));
    await tester.pump(const Duration(milliseconds: 300));
    final rich = tester.widget<RichText>(find.byType(RichText));
    final typed = ((rich.text as TextSpan).children!.first as TextSpan)
        .children!
        .first as TextSpan;
    expect(typed.text!.length, inExclusiveRange(0, 26));
    expect(tester.getSize(find.byType(RichText)), full);
    await tester.pumpAndSettle();
  });

  // Owner 2026-11-27: Read more is a manual topic with Documentation and
  // FAQs tabs that says what the way is and what you get.
  for (final (card, line, question) in [
    (
      'With my partner',
      'You and your partner share a private space',
      'Does AI read our chat?',
    ),
    ('To meet someone', "This is Attune's dating", 'Is this swiping?'),
    (
      'Just for me',
      'A private space for your own life',
      'I have a partner. Can I still choose this?',
    ),
  ]) {
    testWidgets('"$card" Read more explains it, with its FAQs', (tester) async {
      await pumpFlowScreen(tester, () => const WelcomeScreen());
      await tester.tap(find.text(card));
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring('Read more'));
      await tester.pumpAndSettle();
      expect(find.text('Guide'), findsOneWidget);
      expect(find.text('FAQs'), findsOneWidget);
      expect(find.textContaining(line, findRichText: true), findsWidgets);
      await tester.tap(find.text('FAQs'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
    });
  }

  // AI is named in the consent step's terms: only after you both agree.
  testWidgets('the partner topic names AI with its consent condition', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => const WelcomeScreen());
    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('Read more'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('only after you both agree', findRichText: true),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.textContaining('only after you both agree', findRichText: true),
      findsWidgets,
    );
  });

  // Gated features are named only while their flag is on.
  testWidgets('a switched-off feature is left out of the partner topic', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    List<String> bullets(Set<String> enabled) => [
      for (final s in WithYourPartnerDocs(enabled: enabled).getSections(
        context,
      ))
        for (final c in s.contents) ...?c.bulletPoints,
    ];
    expect(bullets(const {}).join(' '), isNot(contains('Streaks')));
    expect(bullets(const {}).join(' '), isNot(contains('Your map')));
    expect(
      bullets(const {
        'chat_ephemeral_video',
        'chat_video_sharing',
        'couple_map_enabled',
      }).join(' '),
      allOf(contains('Streaks'), contains('Your map')),
    );
  });

  testWidgets('RI-2 asks for the code, refuses a bad one, then shows RI-1', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final h = await pumpFlowScreen(tester, () => const InviteLandingScreen());
    expect(find.text('Enter your invite code'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Codes have 6 letters and numbers. Check it with the person who sent it.',
      ),
      findsOneWidget,
    );
    await expectFlowGuidelines(tester);

    await tester.enterText(find.byType(TextField), 'k7p 2qm');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text("You've been invited to Attune"), findsOneWidget);
    expect(
      OnboardingStore(
        h.prefs,
        scope: OnboardingStore.anonymousScope,
      ).pendingInviteCode,
      'K7P2QM',
    );
    expect(
      find.textContaining('invited you to a private space'),
      findsOneWidget,
    );

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(h.location, '/signup?entry=invite');
    semantics.dispose();
  });

  testWidgets(
    'RI-1 with a code from a link names nobody and offers both ways in',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await pumpFlowScreen(
        tester,
        () => const InviteLandingScreen(),
        prefsValues: {
          'attune.onboarding.anonymous.pending_invite':
              '{"code":"K7P2QM","stored_at":"${DateTime.now().toUtc().toIso8601String()}"}',
        },
      );
      expect(find.text("You've been invited to Attune"), findsOneWidget);
      await expectFlowGuidelines(tester);
      semantics.dispose();
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();
      expect(h.location, '/signup?entry=returning');
    },
  );

  // Batch 2 additions (not in the Task 3 brief).

  // Owner 2026-11-27: Terms and Privacy open the full pages on the website.
  for (final (link, url) in [
    ('Terms', 'https://barsopus.com/attune/terms'),
    ('Privacy', 'https://barsopus.com/attune/privacy'),
  ]) {
    testWidgets('Welcome\'s $link link opens $url', (tester) async {
      final opened = <Uri>[];
      legalPageOpener = (url) async {
        opened.add(url);
        return true;
      };
      addTearDown(() => legalPageOpener = _realOpener);
      await pumpFlowScreen(tester, () => const WelcomeScreen());
      await tester.ensureVisible(find.text(link));
      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse(url)]);
      expect(find.byType(BottomSheet), findsNothing);
    });
  }

  // Ruling C6, now the fallback: when the page cannot open, the shared
  // read-only legal sheet does.
  for (final (link, title) in [
    ('Terms', 'Terms of Service'),
    ('Privacy', 'Privacy Policy'),
  ]) {
    testWidgets('Welcome\'s $link link falls back to $title', (tester) async {
      legalPageOpener = (_) async => false;
      addTearDown(() => legalPageOpener = _realOpener);
      await pumpFlowScreen(tester, () => const WelcomeScreen());
      await tester.ensureVisible(find.text(link));
      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(find.text('I Agree'), findsNothing);
    });
  }

  // Batch 1 review M-4: every failed submit is read out, even the same one.
  testWidgets('RI-2 reads out the same bad code again', (tester) async {
    await pumpFlowScreen(tester, () => const InviteLandingScreen());
    const message =
        'Codes have 6 letters and numbers. Check it with the person who sent it.';
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements().map((a) => a.message), [message]);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements().map((a) => a.message), [message]);
  });

  // Batch 2 fix round 1.

  for (final (card, key) in [
    ('With my partner', 'welcome_preview:relationship'),
    ('To meet someone', 'welcome_preview:dating'),
    ('Just for me', 'welcome_preview:just_me'),
  ]) {
    testWidgets('"$card" counts $key (M-3)', (tester) async {
      final h = await pumpFlowScreen(tester, () => const WelcomeScreen());
      await _pickAndContinue(tester, card);
      await tester.pumpAndSettle();
      expect(h.metrics, [key]);
    });
  }

  testWidgets('leaving survives Welcome closing mid-write (M-1)', (
    tester,
  ) async {
    final gate = Completer<void>();
    final h = await pumpFlowScreen(
      tester,
      () => const WelcomeScreen(),
      routing: RoutingNotifier(isFirstLaunch: true, flowV2: true),
      overrides: [
        preferencesServiceProvider.overrideWith(
          (ref) => _SlowFirstLaunch(ref.watch(sharedPreferencesProvider), gate),
        ),
      ],
    );
    await _pickAndContinue(tester, 'Just for me');
    await tester.pump();
    // Something else (an invite link, the flag going off) moves on while the
    // write is still going.
    h.router.go('/elsewhere');
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.routing.isFirstLaunch, isFalse);
    expect(PreferencesService(h.prefs).isFirstLaunch, isFalse);
  });
}
