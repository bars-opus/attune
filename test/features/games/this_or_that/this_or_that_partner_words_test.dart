import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_custom_providers.dart'
    as custom;
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_source_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_custom_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// The partner as the router and providers pass them: a name, or the
/// stand-in "Partner" when none was found.
const Map<String, String> _names = {'unknown': 'Partner', 'known': 'Ama'};

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    List<Override> overrides = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          thisOrThatRepositoryProvider.overrideWithValue(
            MockThisOrThatRepository(),
          ),
          currentUserIdProvider.overrideWithValue('user-a'),
          ...overrides,
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the next-card chooser', () {
    const expected = {'unknown': "Your partner's deck", 'known': "Ama's deck"};
    for (final MapEntry(key: which, value: name) in _names.entries) {
      testWidgets('names the partner\'s deck, name $which', (tester) async {
        await pump(
          tester,
          QuestionSourceScreen(
            sessionId: 'session-1',
            nextRound: 4,
            totalRounds: 10,
            isChooser: true,
            chooserName: 'You',
            currentUserId: 'user-a',
            partnerUserId: 'user-b',
            partnerName: name,
          ),
        );
        await tester.tap(find.text('Our questions'));
        await tester.pumpAndSettle();

        expect(find.text('My deck'), findsOneWidget);
        expect(find.text(expected[which]!), findsOneWidget);
        expect(find.textContaining('Partner'), findsNothing);
      });
    }
  });

  group('waiting on the partner to choose the next card', () {
    const expected = {
      'unknown': 'Your partner is picking the next deck',
      'known': 'Ama is picking the next deck',
    };
    for (final MapEntry(key: which, value: name) in _names.entries) {
      testWidgets('says who is choosing, name $which', (tester) async {
        await pump(
          tester,
          QuestionSourceScreen(
            sessionId: 'session-1',
            nextRound: 4,
            totalRounds: 10,
            isChooser: false,
            // The router passes the partner's name as the chooser's.
            chooserName: name,
            currentUserId: 'user-a',
            partnerUserId: 'user-b',
            partnerName: name,
          ),
          overrides: [
            gameSessionLiveProvider.overrideWith(
              (_, __) => const Stream<void>.empty(),
            ),
            sessionProvider.overrideWith(
              (_, __) async => thisOrThatSession(currentRound: 3),
            ),
          ],
        );

        expect(find.text(expected[which]!), findsOneWidget);
        expect(find.textContaining('Partner'), findsNothing);
      });
    }
  });

  group('the question decks', () {
    const expected = {
      'unknown': (
        tab: 'Your partner',
        empty: 'Your partner has not shared a question yet',
      ),
      'known': (tab: 'Ama', empty: 'Ama has not shared a question yet'),
    };
    // Unknown is a provider with no name at all, as well as the stand-in.
    final reads = <String, String?>{'unknown': null, 'known': 'Ama'};
    for (final MapEntry(key: which, value: name) in reads.entries) {
      testWidgets('name the partner\'s deck, name $which', (tester) async {
        await pump(
          tester,
          const ThisOrThatCustomListScreen(),
          overrides: [
            custom.myThisOrThatCustomQuestionsProvider.overrideWith(
              (_) async => const [],
            ),
            custom.partnerThisOrThatCustomQuestionsProvider.overrideWith(
              (_) async => const [],
            ),
            custom.partnerNameProvider.overrideWith((_) async => name),
          ],
        );

        final words = expected[which]!;
        expect(find.text(words.tab), findsOneWidget);
        await tester.tap(find.text(words.tab));
        await tester.pumpAndSettle();
        expect(find.text(words.empty), findsOneWidget);
        expect(find.textContaining('Partner'), findsNothing);
      });
    }
  });
}
