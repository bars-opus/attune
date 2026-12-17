import 'package:attune/i10n/generated/app_localizations.dart';
// Pool plan Task 30: the Pool topic is listed with the games, says how to
// aim, pull and spin, gives every foul in the game's own sentences
// (PoolStrings), says a pause ends the game, and its numbers are the ones
// the referee uses (supabase/migrations/2027011310090*_pool_*.sql).
import 'dart:io';

import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../features/games/support/en.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Future<BuildContext> _context(WidgetTester tester) async {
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
  return context;
}

DocumentationModule get _pool => DocumentationRegistry.getById('pool')!;

/// Every string a reader sees in the topic.
List<String> _texts(BuildContext context) {
  final m = _pool;
  return [
    m.getTitle(context),
    m.getSubtitle(context),
    for (final s in m.getSections(context)) ...[
      s.title,
      s.subtitle ?? '',
      for (final c in s.contents) ...[c.title, c.content, ...?c.bulletPoints],
    ],
    for (final f in m.getFAQs(context)) ...[f.question, f.answer],
  ].where((t) => t.isNotEmpty).toList();
}

String _migration(String name) =>
    File('supabase/migrations/$name').readAsStringSync();

void main() {
  setUp(DocumentationRegistry.initialize);

  testWidgets('listed, in Doing things together, next to the games', (
    tester,
  ) async {
    final context = await _context(tester);
    final ids = DocumentationRegistry.getAllModules().map((m) => m.id).toList();
    expect(ids, contains('pool'));
    expect(DocumentationRegistry.requiredFlags('pool'), isEmpty);
    expect(documentationGroupOf['pool'], DocumentationGroup.together);
    expect(DocumentationRegistry.getRelatedModuleIds('games').last, 'pool');
    final m = _pool;
    expect(m.getTitle(context), PoolStrings.title(en));
    expect(m.getSubtitle(context), PoolStrings.tagline(en));
    expect(m.icon, Icons.circle_outlined);
    // The next order after Chess's 20 (and 21) that no topic uses.
    expect(m.order, 22);
  });

  testWidgets('every section has content, and the questions are asked', (
    tester,
  ) async {
    final context = await _context(tester);
    final sections = _pool.getSections(context);
    expect(sections.map((s) => s.title), [
      'Playing',
      'Taking a shot',
      'The rules',
      'Fouls',
      'How a game ends',
      'Your partner\'s shots and past games',
    ]);
    for (final s in sections) {
      expect(s.contents, isNotEmpty, reason: s.id);
      for (final c in s.contents) {
        expect(
          (c.content + (c.bulletPoints ?? const []).join()).trim(),
          isNotEmpty,
          reason: '${s.id}/${c.id}',
        );
      }
    }
    expect(_pool.getFAQs(context).map((f) => f.question), [
      'Can I take a shot back?',
      'What if my shot does not send?',
      'Why do I have to call a pocket?',
    ]);
  });

  testWidgets('says how to aim, pull and spin, in the game\'s own words', (
    tester,
  ) async {
    final context = await _context(tester);
    final all = _texts(context).join('\n');
    // The five sentences of How to play, word for word.
    for (final line in PoolStrings.howToPlay(en)) {
      expect(all, contains(line));
    }
    // The two switches, by the names the settings show.
    expect(all, contains(PoolStrings.aimLine(en)));
    expect(all, contains(PoolStrings.stepControls(en)));
    expect(all, contains(PoolStrings.aimAt(en)));
  });

  testWidgets('every foul in the sentence the game says it with', (
    tester,
  ) async {
    final context = await _context(tester);
    final all = _texts(context).join('\n');
    for (final code in PoolStrings.foulCodes) {
      if (code == 'wrong_ball_first') {
        for (final r in PoolRefusal.values) {
          expect(all, contains(PoolStrings.refusal(en, r)), reason: r.name);
        }
      } else {
        final said = PoolStrings.foulSaid(en, code, mine: true);
        expect(said, isNot('That shot was a foul.'), reason: code);
        expect(all, contains(said), reason: code);
      }
    }
  });

  testWidgets('a pause ends the game', (tester) async {
    final context = await _context(tester);
    final all = _texts(context).join('\n');
    expect(
      all,
      contains(
        'If your shared space is paused or ended, a game of pool in play '
        'ends with no winner.',
      ),
    );
  });

  testWidgets('full sentences: no colon fragment, never "opponent"', (
    tester,
  ) async {
    final context = await _context(tester);
    final texts = _texts(context);
    expect(texts, isNotEmpty);
    for (final t in texts) {
      expect(t.contains(':'), isFalse, reason: 'a colon in "$t"');
      expect(t.toLowerCase().contains('opponent'), isFalse, reason: t);
      expect(t.contains('Partner'), isFalse, reason: 'say "your partner": $t');
    }
  });

  testWidgets('its numbers are the ones the referee uses', (tester) async {
    final context = await _context(tester);
    final all = _texts(context).join('\n');
    final sessions = _migration('20270113100900_pool_schema_and_sessions.sql');

    // A game with no shot for 14 days ends (pool_inactivity()).
    final inactivity = RegExp(
      r"pool_inactivity\(\)\s*RETURNS interval[\s\S]*?interval '(\d+) days'",
    ).firstMatch(sessions);
    expect(inactivity, isNotNull);
    expect(all, contains('${inactivity!.group(1)} days'));

    // 200 shots is a draw (pool_shot_limit()).
    final limit = RegExp(
      r'pool_shot_limit\(\)\s*RETURNS integer[\s\S]*?SELECT (\d+)',
    ).firstMatch(sessions);
    expect(limit, isNotNull);
    expect(all, contains('${limit!.group(1)} shots'));

    // An invitation nobody answers lapses after 48 hours.
    expect(sessions, contains("s.created_at < now() - interval '48 hours'"));
    expect(all, contains('48 hours'));
  });
}
