// Send location, phase 3 (spec 2026-12-11-send-location-design): request
// location. "Request location" in the picker, the request card for each
// side, the first-use note before the first request and the first live
// share, the hour's plain sentence, and the private frequent-request note.
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/location/domain/live_location.dart';
import 'package:attune/features/location/domain/location_request.dart';
import 'package:attune/features/location/presentation/providers/live_location_providers.dart';
import 'package:attune/features/location/presentation/providers/location_safety_providers.dart';
import 'package:attune/features/location/presentation/providers/location_request_providers.dart';
import 'package:attune/features/location/presentation/widgets/frequent_request_note.dart';
import 'package:attune/features/location/presentation/widgets/location_request_bubble.dart';
import 'package:attune/features/location/presentation/widgets/request_location_row.dart';
import 'package:attune/features/location/presentation/widgets/send_location_sheet.dart';
import 'package:attune/features/location/presentation/widgets/share_live_location_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'live_location_fakes.dart';
import 'location_request_fakes.dart';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


const _note =
    'Share your location only because you want to. No one, including your '
    'partner, should pressure you into it. If you feel pressured or unsafe, '
    'help is here.';
const _emergency = 'In an emergency, call your local emergency number.';

void main() {
  late FakeRequestGateway gateway;
  late FakeLocationSafetyNoteStore store;
  late DateTime now;
  late List<String> pushed;

  setUp(() {
    gateway = FakeRequestGateway();
    store = FakeLocationSafetyNoteStore();
    now = DateTime(2026, 12, 11, 9, 0);
    pushed = [];
  });

  /// Hosts [child] under a GoRouter, so the safety link can be followed.
  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    final container = ProviderContainer(
      overrides: [
        liveLocationGatewayProvider.overrideWithValue(gateway),
        locationSafetyNoteStoreProvider.overrideWithValue(store),
        locationNoteUserKeyProvider.overrideWithValue('u1'),
        liveLocationClockProvider.overrideWithValue(() => now),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(body: Center(child: child)),
        ),
        GoRoute(
          path: RouteNames.safetyResources,
          builder: (_, state) {
            pushed.add(state.uri.path);
            return const Scaffold(body: Text('Support resources page'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withScreenUtil(MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router)),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  /// The row inside a sheet, as the picker hosts it; returns what the
  /// sheet handed back.
  Widget inSheet(Widget row, void Function(SendLocationResult?) onResult) =>
      Builder(
        builder:
            (context) => TextButton(
              onPressed: () async {
                onResult(
                  await showModalBottomSheet<SendLocationResult>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => Material(child: row),
                  ),
                );
              },
              child: const Text('open'),
            ),
      );

  group('wording', () {
    test('the card reads from each side, with a fallback name', () {
      expect(
        locationRequestCardText(_l10n, isMine: false, partnerName: 'Kofi'),
        'Kofi would like to know where you are',
      );
      expect(
        locationRequestCardText(_l10n, isMine: true, partnerName: 'Ama'),
        'You asked Ama where they are',
      );
      expect(
        locationRequestCardText(_l10n, isMine: false, partnerName: 'Your partner'),
        'Your partner would like to know where you are',
      );
      expect(
        locationRequestCardText(_l10n, isMine: true, partnerName: null),
        'You asked your partner where they are',
      );
    });

    test('the hour reads as a plain sentence with the app\'s time format', () {
      final at = DateTime(2026, 12, 11, 9, 40);
      expect(
        locationRequestTooSoonSentence(_l10n, at),
        'You asked a little while ago. You can ask again after '
        '${MyDateFormat.toTime(at)}.',
      );
    });
  });

  group('Request location in the picker', () {
    testWidgets('the first request shows the first-use note; Continue sends '
        'and closes the picker', (tester) async {
      SendLocationResult? result;
      await pump(
        tester,
        inSheet(
          const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
          (r) => result = r,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final row = find.text('Request location');
      expect(row, findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();

      expect(find.text(_note), findsOneWidget);
      // Fix pass (final review M-12): the asker reads it too.
      expect(find.text('Before you ask or share'), findsOneWidget);
      expect(find.textContaining(_emergency), findsOneWidget);
      expect(gateway.names, isEmpty, reason: 'nothing sent before Continue');

      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(gateway.names, ['send_location_request']);
      expect(gateway.calls.single.$2['p_relationship_id'], 'rel-1');
      expect(result?.requestSent, isTrue);
      expect(store.seen, contains('u1'));
    });

    testWidgets('"Not now" sends nothing, and the note comes back next time', (
      tester,
    ) async {
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(gateway.names, isEmpty);
      expect(store.seen, isEmpty);

      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsOneWidget);
    });

    testWidgets('once seen, the note is not shown again', (tester) async {
      store.seen.add('u1');
      SendLocationResult? result;
      await pump(
        tester,
        inSheet(
          const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
          (r) => result = r,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsNothing);
      expect(gateway.names, ['send_location_request']);
      expect(result?.requestSent, isTrue);
    });

    testWidgets('within the hour it says when they can ask again', (
      tester,
    ) async {
      store.seen.add('u1');
      final next = DateTime(2026, 12, 11, 9, 40);
      gateway.sendAnswer = {
        'status': 'too_soon',
        'next_at': next.toUtc().toIso8601String(),
      };
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'You asked a little while ago. You can ask again after '
          '${MyDateFormat.toTime(next)}.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a refused request (paused, ended, not a couple) says so '
        'plainly', (tester) async {
      store.seen.add('u1');
      gateway.sendAnswer = Exception('location_request:not_open');
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      expect(find.text(locationRequestNotOpenSentence(_l10n)), findsOneWidget);
    });

    testWidgets('the row is a 44 dp target', (tester) async {
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      expect(
        tester.getSize(find.byType(RequestLocationRow)).height,
        greaterThanOrEqualTo(44),
      );
    });
  });

  group('the first-use note', () {
    testWidgets('links to the app\'s safety resources', (tester) async {
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      final link = find.text('See support options');
      expect(link, findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: link,
                matching: find.byWidgetPredicate((w) => w is TextButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(44),
      );
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(pushed, [RouteNames.safetyResources]);
      expect(gateway.names, isEmpty);
    });

    testWidgets('shows before the first live share; Not now stops it; '
        'Continue goes on; then never again', (tester) async {
      final live = FakeLiveGateway(now: () => now);
      await pump(
        tester,
        const ShareLiveLocationRow(relationshipId: 'rel-1', chatName: 'Ama'),
        overrides: [
          liveLocationGatewayProvider.overrideWithValue(live),
          liveLocationTrackerProvider.overrideWithValue(FakeLiveTracker()),
          liveShareDeviceStoreProvider.overrideWithValue(
            FakeLiveShareDeviceStore(),
          ),
        ],
      );

      await tester.tap(find.text('Share live location'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('For 15 minutes'), findsNothing);
      expect(live.calls, isEmpty);

      await tester.tap(find.text('Share live location'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();
      expect(find.text('For 15 minutes'), findsOneWidget);
      // Put the durations away.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Share live location'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsNothing);
      expect(find.text('For 15 minutes'), findsOneWidget);
    });

    testWidgets('large text: the note scrolls and every button stays '
        'reachable', (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(
        tester,
        const RequestLocationRow(relationshipId: 'rel-1', partnerName: 'Ama'),
      );
      await tester.tap(find.text('Request location'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text(_note), findsNothing);
    });
  });

  group('the request card', () {
    testWidgets('the one asked sees who asked and Share my location', (
      tester,
    ) async {
      var opened = 0;
      await pump(
        tester,
        LocationRequestMessageBubble(
          isMine: false,
          partnerName: 'Kofi',
          onShareLocation: () => opened++,
        ),
      );
      expect(
        find.text('Kofi would like to know where you are'),
        findsOneWidget,
      );
      final share = find.text('Share my location');
      expect(share, findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(of: share, matching: find.byType(TextButton)),
            )
            .height,
        greaterThanOrEqualTo(44),
      );
      await tester.tap(share);
      await tester.pumpAndSettle();
      expect(opened, 1);
      // No answered, declined, seen or waiting state on the card.
      expect(
        find.textContaining(
          RegExp('seen|answered|declined|waiting', caseSensitive: false),
        ),
        findsNothing,
      );
    });

    testWidgets('the one asking sees what they asked, and no status', (
      tester,
    ) async {
      await pump(
        tester,
        LocationRequestMessageBubble(
          isMine: true,
          partnerName: 'Ama',
          onShareLocation: () {},
        ),
      );
      expect(find.text('You asked Ama where they are'), findsOneWidget);
      expect(find.text('Share my location'), findsNothing);
      expect(
        find.textContaining(
          RegExp('seen|answered|declined|waiting', caseSensitive: false),
        ),
        findsNothing,
      );
    });
  });

  group('the private frequent-request note', () {
    const text = 'Being asked often where you are? You never have to share.';

    testWidgets('shows when the server says this person was asked 3+ times '
        'in a day, links to support, and can be put away for a day', (
      tester,
    ) async {
      gateway.noteAnswer = true;
      await pump(
        tester,
        const FrequentLocationRequestNote(
          relationshipId: 'rel-1',
          receivedCount: 3,
        ),
      );
      expect(find.text(text), findsOneWidget);
      expect(gateway.names, ['location_requests_note']);
      expect(find.text('See support options'), findsOneWidget);

      final close = find.byTooltip('Dismiss this note');
      expect(tester.getSize(close).height, greaterThanOrEqualTo(44));
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.text(text), findsNothing);
      expect(store.dismissed['u1/rel-1'], now);
    });

    testWidgets('stays put away within the day, back after it', (tester) async {
      gateway.noteAnswer = true;
      store.dismissed['u1/rel-1'] = now.subtract(const Duration(hours: 23));
      final container = await pump(
        tester,
        const FrequentLocationRequestNote(
          relationshipId: 'rel-1',
          receivedCount: 3,
        ),
      );
      expect(find.text(text), findsNothing);

      now = now.add(const Duration(hours: 2));
      container.invalidate(frequentLocationRequestNoteProvider('rel-1'));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    });

    testWidgets('nothing when the server says no (the person asking, or '
        'fewer than 3)', (tester) async {
      gateway.noteAnswer = false;
      await pump(
        tester,
        const FrequentLocationRequestNote(
          relationshipId: 'rel-1',
          receivedCount: 5,
        ),
      );
      expect(find.text(text), findsNothing);
    });

    testWidgets('asks again when a new request arrives', (tester) async {
      gateway.noteAnswer = false;
      final container = await pump(
        tester,
        Consumer(
          builder:
              (_, ref, __) => FrequentLocationRequestNote(
                relationshipId: 'rel-1',
                receivedCount: ref.watch(_countProvider),
              ),
        ),
      );
      expect(find.text(text), findsNothing);
      gateway.noteAnswer = true;
      // A third request reaches the chat: it passes the new count down.
      container.read(_countProvider.notifier).state = 3;
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(gateway.names, [
        'location_requests_note',
        'location_requests_note',
      ]);
    });
  });

  test('live shares stay the 3 choices (phase 2 unchanged)', () {
    expect(LiveShareDuration.values.length, 3);
  });
}

final _countProvider = StateProvider<int>((ref) => 2);
