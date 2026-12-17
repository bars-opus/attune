// The In a hard moment manual (owner 2026-12-16): Read more on the sheet
// opens it, so its FAQs explain what a hard moment is and walk through
// real situations with the tools' own phrases. It quotes only reviewed
// wording (Spec 8): the first pause message, the reply, the repair
// phrases, the needs; never a [DRAFT] text.
import 'package:attune/app/documentations/user_manual/data/hard_moment_docs.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/conflict_toolkit/data/toolkit_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


void main() {
  late BuildContext ctx;

  Future<void> grab(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
  }

  String allText() {
    final docs = HardMomentDocs();
    return [
      for (final s in docs.getSections(ctx))
        for (final c in s.contents) ...[
          c.title,
          c.content,
          ...?c.bulletPoints,
        ],
      for (final f in docs.getFAQs(ctx)) ...[f.question, f.answer],
    ].join('\n');
  }

  testWidgets('the FAQs say what a hard moment is, walk through each tool '
      'in a real situation, and say what to do if you feel unsafe', (
    tester,
  ) async {
    await grab(tester);
    final questions = HardMomentDocs().getFAQs(ctx).map((f) => f.question);
    for (final q in const [
      'What counts as a hard moment?',
      'When is it time to take a pause?',
      'How might I use the repair phrases?',
      'What does a good apology sound like?',
      'How do I bring something up without starting a fight?',
      "What if my partner doesn't respond the way I hoped?",
      'What if I feel unsafe?',
    ]) {
      expect(questions, contains(q));
    }
    final orders = HardMomentDocs().getFAQs(ctx).map((f) => f.order).toList();
    expect(orders.toSet().length, orders.length, reason: 'unique order');
  });

  testWidgets('every repair phrase is shown in use', (tester) async {
    await grab(tester);
    final repair = HardMomentDocs()
        .getFAQs(ctx)
        .firstWhere((f) => f.question == 'How might I use the repair phrases?')
        .answer;
    for (final p in repairPhrases(_l10n)) {
      expect(repair, contains('"$p"'), reason: p);
    }
  });

  testWidgets('only reviewed wording: no draft pause text, the examples '
      'are what the tools really build', (tester) async {
    await grab(tester);
    final text = allText();
    expect(text, isNot(contains('[DRAFT]')));
    expect(text, contains(kPauseTexts[1]!));
    for (final n in const [2, 3]) {
      final draft = kPauseTexts[n]!.replaceFirst('[DRAFT] ', '');
      expect(text, isNot(contains(draft)), reason: 'pause $n');
    }
    expect(
      text,
      contains(
        assembleApology(
_l10n,
          did: 'forgot to pick you up from the station',
          cost: 'you waited in the cold for forty minutes and felt like an '
              'afterthought',
          repair: 'set a reminder for every Thursday',
          different: 'check the calendar before I say yes to anything else',
        )!,
      ),
    );
    expect(
      text,
      contains(
        assembleConversationStart(
_l10n,
          observation: "weekend plans get made before we've talked",
          feeling: 'left out',
          need: 'fairness',
          request: 'check with me before saying yes',
        )!,
      ),
    );
  });

  testWidgets('where to find it matches the heart menu (owner 2026-12-16)', (
    tester,
  ) async {
    await grab(tester);
    expect(allText(), isNot(contains('open Quick actions and choose "In a hard')));
    expect(allText(), contains('tap the heart at the top and choose "In a hard moment"'));
  });
}
