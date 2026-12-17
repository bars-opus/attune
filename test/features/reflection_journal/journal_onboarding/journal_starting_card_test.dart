// Journal onboarding Spec 3: the Patterns tab's "Where you're starting"
// card, while there aren't enough entries. It offers the two ungated
// quizzes (What feels loving, attachment), never the clinical-gated two,
// and shows a finished one as a first private insight, in self-facing
// words.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_starting_point_card.dart'
    show journalStartCrossFade;
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_journal.dart';
import 'support/onboarding_journal_app.dart';

const _cardTitle = "Where you're starting";
const _notEnough = 'Not enough entries yet';
const _lovingLine = 'What feels loving to you: words and time together.';
const _attachmentLine =
    'How you tend to connect: you feel everything deeply in relationships '
    '— the warmth, the connection, and the uncertainty.';

class _Patterns extends FakeJournalRepository {
  _Patterns(this.status) : super(now: DateTime.now());

  final String status;

  @override
  Future<({String status, String? summary, int entryCount})>
  getPatterns() async => (
    status: status,
    summary: 'A summary of your entries.',
    entryCount: 9,
  );
}

final _loving = LoveLanguageResult(
  ratings: const {
    LovingWay.words: LovingRating.aLot,
    LovingWay.time: LovingRating.aLot,
    LovingWay.gifts: LovingRating.notReally,
  },
  moments: const {},
  updatedAt: DateTime.utc(2026, 12, 1),
);

final _attachment = AttachmentResult(
  anxietyScore: 80,
  avoidanceScore: 20,
  resultType: 'anxious',
  displayName: 'Anxious',
  poeticDescription: '',
  practiceBullets: const [],
  securePercentage: 0,
  anxiousPercentage: 0,
  avoidantPercentage: 0,
  fearfulPercentage: 0,
);

Map<String, QuizCompletionStatus> _statuses({
  bool loving = false,
  bool attachment = false,
  bool gated = false,
  LoveLanguageResult? lovingResult,
  AttachmentResult? attachmentResult,
}) => {
  'attachment':
      attachment || attachmentResult != null
          ? QuizCompletionStatus(
            completed: true,
            displayName: 'Anxious',
            result: attachmentResult ?? _attachment,
          )
          : QuizCompletionStatus(completed: false),
  'love_language':
      loving || lovingResult != null
          ? QuizCompletionStatus(
            completed: true,
            displayName: (lovingResult ?? _loving).summaryFor(
              lookupAppLocalizations(const Locale('en')),
            ),
            loveLanguageResult: lovingResult ?? _loving,
          )
          : QuizCompletionStatus(completed: false),
  'communication': QuizCompletionStatus(
    completed: gated,
    displayName: gated ? 'Direct' : null,
  ),
  'conflict': QuizCompletionStatus(
    completed: gated,
    displayName: gated ? 'Collaborating' : null,
  ),
};

Future<OnboardingJournal> _patterns(
  WidgetTester t, {
  Map<String, QuizCompletionStatus>? statuses,
  Future<Map<String, QuizCompletionStatus>> Function()? quizzes,
  bool flag = true,
  String status = 'insufficient_evidence',
  double textScale = 1.0,
}) async {
  final h = await pumpOnboardingJournal(
    t,
    repo: _Patterns(status),
    flag: () => flag,
    // Asked already: the journal itself opens.
    prefsValues: {'attune.flow.$fakeJournalUser.journal_purpose': 'skipped'},
    quizzes: quizzes ?? () async => statuses ?? _statuses(),
    textScale: textScale,
  );
  await t.tap(find.text('Patterns'));
  await t.pumpAndSettle();
  return h;
}

Finder _gatedWords() => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      RegExp(
        'communication|conflict',
        caseSensitive: false,
      ).hasMatch(w.data ?? ''),
);

void main() {
  testWidgets('flag off: Patterns is as today', (t) async {
    await _patterns(t, flag: false);
    expect(find.text(_notEnough), findsOneWidget);
    expect(find.text(_cardTitle), findsNothing);
  });

  testWidgets('none done: offers What feels loving and attachment', (t) async {
    await _patterns(t);
    expect(find.text(_cardTitle), findsOneWidget);
    expect(find.text('What feels loving'), findsOneWidget);
    expect(find.text('Attachment style'), findsOneWidget);
    expect(find.text('See more'), findsNothing);
    // The empty state stays under it.
    expect(find.text(_notEnough), findsOneWidget);
    expect(_gatedWords(), findsNothing);
  });

  testWidgets('each offer opens its existing quiz', (t) async {
    final h = await _patterns(t);
    await t.tap(find.text('What feels loving'));
    await t.pumpAndSettle();
    expect(find.text('Loving quiz screen'), findsOneWidget);
    h.router.pop();
    await t.pumpAndSettle();
    await t.tap(find.text('Attachment style'));
    await t.pumpAndSettle();
    expect(find.text('Quiz entry screen: attachment'), findsOneWidget);
  });

  testWidgets('coming back from a quiz reads the results again', (t) async {
    final h = await _patterns(t);
    final before = h.quizReads[0];
    await t.tap(find.text('What feels loving'));
    await t.pumpAndSettle();
    h.router.pop();
    await t.pumpAndSettle();
    expect(h.quizReads[0], greaterThan(before));
  });

  testWidgets('one done: its insight, and the other still offered', (t) async {
    await _patterns(t, statuses: _statuses(loving: true));
    expect(find.text(_lovingLine), findsOneWidget);
    expect(find.text('What feels loving'), findsNothing);
    expect(find.text('Attachment style'), findsOneWidget);
    expect(find.text('See more'), findsOneWidget);
    await t.tap(find.text('See more'));
    await t.pumpAndSettle();
    expect(
      find.text('Loving result screen: A lot: words, time together'),
      findsOneWidget,
    );
  });

  // Owner 2026-12-04: the card settles in; a finished quiz's line fades in
  // over its offer.
  testWidgets('the card settles in', (t) async {
    await _patterns(t);
    expect(
      find.ancestor(of: find.text(_cardTitle), matching: find.byType(SettleIn)),
      findsOneWidget,
    );
  });

  testWidgets('a finished quiz\'s line cross-fades over its offer', (t) async {
    var statuses = _statuses();
    final h = await _patterns(t, quizzes: () async => statuses);
    statuses = _statuses(loving: true);
    h.container.invalidate(userQuizzesStatusProvider);
    await t.pump(); // read again
    await t.pump(); // the line arrives
    await t.pump(journalStartCrossFade ~/ 2);
    expect(find.text(_lovingLine), findsOneWidget);
    expect(find.text('What feels loving'), findsOneWidget, reason: 'fading');
    await t.pumpAndSettle();
    expect(find.text(_lovingLine), findsOneWidget);
    expect(find.text('What feels loving'), findsNothing);
    // The other row kept its place.
    expect(find.text('Attachment style'), findsOneWidget);
  });

  testWidgets('reduce motion: the line simply replaces the offer', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    var statuses = _statuses();
    final h = await _patterns(t, quizzes: () async => statuses);
    statuses = _statuses(loving: true);
    h.container.invalidate(userQuizzesStatusProvider);
    await t.pump();
    await t.pump();
    await t.pump();
    expect(find.text(_lovingLine), findsOneWidget);
    expect(find.text('What feels loving'), findsNothing);
  });

  testWidgets('both done: two private insights, nothing offered', (t) async {
    await _patterns(t, statuses: _statuses(loving: true, attachment: true));
    expect(find.text(_lovingLine), findsOneWidget);
    expect(find.text(_attachmentLine), findsOneWidget);
    expect(find.text('What feels loving'), findsNothing);
    expect(find.text('Attachment style'), findsNothing);
    expect(find.text('See more'), findsNWidgets(2));
    // Never a partner (permanent constraint), never a type label.
    expect(
      find.textContaining(RegExp('partner', caseSensitive: false)),
      findsNothing,
    );
    expect(find.text('Anxious'), findsNothing);
    await t.tap(find.text('See more').last);
    await t.pumpAndSettle();
    // The existing result screen, with its full words rebuilt.
    expect(
      find.textContaining('Attachment result screen: Anxious, attachment, '),
      findsOneWidget,
    );
    expect(
      find.text('Attachment result screen: Anxious, attachment, 0'),
      findsNothing,
    );
  });

  testWidgets('the clinical-gated quizzes are never offered or shown', (
    t,
  ) async {
    await _patterns(t, statuses: _statuses(gated: true));
    expect(find.text(_cardTitle), findsOneWidget);
    expect(_gatedWords(), findsNothing);
    expect(find.text('Direct'), findsNothing);
    expect(find.text('Collaborating'), findsNothing);
  });

  testWidgets('while the quizzes load, the card holds a skeleton', (t) async {
    final handle = t.ensureSemantics();
    final read = Completer<Map<String, QuizCompletionStatus>>();
    await _patterns(t, quizzes: () => read.future);
    expect(find.text(_cardTitle), findsOneWidget);
    expect(
      find.bySemanticsLabel("Loading where you're starting"),
      findsOneWidget,
    );
    read.complete(_statuses(loving: true));
    await t.pumpAndSettle();
    expect(find.text(_lovingLine), findsOneWidget);
    handle.dispose();
  });

  testWidgets('quizzes that cannot be read: no card, the empty state stays', (
    t,
  ) async {
    await _patterns(t, quizzes: () => Future.error(Exception('offline')));
    expect(find.text(_cardTitle), findsNothing);
    expect(find.text(_notEnough), findsOneWidget);
  });

  // Owner 2026-12-17: the card stays for everyone, whatever the patterns
  // say, so the results are always reachable here.
  testWidgets('with enough entries, the card stays above the patterns', (
    t,
  ) async {
    await _patterns(t, status: 'completed');
    expect(find.text(_cardTitle), findsOneWidget);
    final summary = find.text('A summary of your entries.');
    expect(summary, findsOneWidget);
    expect(
      t.getTopLeft(find.text(_cardTitle)).dy,
      lessThan(t.getTopLeft(summary).dy),
    );
  });

  for (final status in ['premium', 'paused']) {
    testWidgets('patterns $status: the card stays too', (t) async {
      await _patterns(t, status: status);
      expect(find.text(_cardTitle), findsOneWidget);
    });
  }

  // Safety: after a crisis reading, the support card stands alone.
  testWidgets('support offered: only the support card', (t) async {
    await _patterns(t, status: 'support_offered');
    expect(find.text(_cardTitle), findsNothing);
  });

  testWidgets('fits 200% text and meets the guidelines', (t) async {
    final handle = t.ensureSemantics();
    await _patterns(t, statuses: _statuses(loving: true), textScale: 2.0);
    expect(t.takeException(), isNull);
    expect(find.text(_cardTitle), findsOneWidget);
    expect(
      t.getSemantics(find.text(_cardTitle)),
      matchesSemantics(label: _cardTitle, isHeader: true),
    );
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    // labeledTapTargetGuideline is not checked on the whole screen: the
    // journal's own app bar already fails it with the flag off (its
    // leading circle at the top start has no label). The card's rows are
    // each one labelled button.
    for (final label in [
      '$_lovingLine See more',
      'Attachment style. 25 questions, about 5 minutes',
    ]) {
      final node = t.getSemantics(find.bySemanticsLabel(label));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
      expect(node.getSemanticsData().hasFlag(SemanticsFlag.isButton), isTrue);
    }
    handle.dispose();
  });

  group('fix round 1', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('at ${scale}x text no insight is cut off', (t) async {
        await _patterns(
          t,
          statuses: _statuses(loving: true, attachment: true),
          textScale: scale,
        );
        expect(t.takeException(), isNull);
        for (final line in [_lovingLine, _attachmentLine]) {
          final paragraph = t.renderObject<RenderParagraph>(find.text(line));
          expect(paragraph.didExceedMaxLines, isFalse, reason: line);
        }
        expect(find.text('See more'), findsNWidgets(2));
      });
    }

    testWidgets('the body makes no privacy claim a share could break', (
      t,
    ) async {
      await _patterns(t, statuses: _statuses(loving: true));
      expect(find.text('From your quizzes.'), findsOneWidget);
      expect(find.textContaining('Only you'), findsNothing);
    });

    testWidgets('What feels loving with nothing that helps: no line for it', (
      t,
    ) async {
      await _patterns(
        t,
        statuses: _statuses(
          lovingResult: LoveLanguageResult(
            ratings: const {LovingWay.words: LovingRating.notReally},
            moments: const {},
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
        ),
      );
      expect(find.textContaining('What feels loving'), findsNothing);
      expect(find.text('Attachment style'), findsOneWidget);
    });

    testWidgets('an attachment type with no words: no line for it', (t) async {
      await _patterns(
        t,
        statuses: _statuses(
          loving: true,
          attachmentResult: AttachmentResult(
            anxietyScore: 50,
            avoidanceScore: 50,
            resultType: 'legacy_type',
            displayName: 'Legacy',
            poeticDescription: '',
            practiceBullets: const [],
            securePercentage: 0,
            anxiousPercentage: 0,
            avoidantPercentage: 0,
            fearfulPercentage: 0,
          ),
        ),
      );
      expect(find.textContaining('How you tend to connect'), findsNothing);
      expect(find.text('Secure'), findsNothing);
      expect(find.text('Attachment style'), findsNothing);
      expect(find.text(_lovingLine), findsOneWidget);
      expect(find.text('See more'), findsOneWidget);
    });

    testWidgets('nothing to say for either: no card', (t) async {
      await _patterns(
        t,
        statuses: _statuses(
          lovingResult: LoveLanguageResult(
            ratings: const {},
            moments: const {},
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
          attachmentResult: AttachmentResult(
            anxietyScore: 50,
            avoidanceScore: 50,
            resultType: 'legacy_type',
            displayName: 'Legacy',
            poeticDescription: '',
            practiceBullets: const [],
            securePercentage: 0,
            anxiousPercentage: 0,
            avoidantPercentage: 0,
            fearfulPercentage: 0,
          ),
        ),
      );
      expect(find.text(_cardTitle), findsNothing);
      expect(find.text(_notEnough), findsOneWidget);
    });

    testWidgets('the Patterns list leaves room for the new-entry button', (
      t,
    ) async {
      await _patterns(t);
      final list = t.widget<ListView>(
        find.ancestor(
          of: find.text(_cardTitle),
          matching: find.byType(ListView),
        ),
      );
      expect((list.padding! as EdgeInsets).bottom, greaterThanOrEqualTo(96));
    });
  });
}
