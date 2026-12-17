import 'package:attune/i10n/generated/app_localizations.dart';
// Chess plan Task 22: the Chess topic is listed with the games, says what
// the game does in full sentences, and its numbers are the ones the
// referee uses (supabase/migrations/2027011310080*_chess_*.sql).
import 'dart:io';

import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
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

DocumentationModule get _chess => DocumentationRegistry.getById('chess')!;

/// Every string a reader sees in the topic.
List<String> _texts(BuildContext context) {
  final m = _chess;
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
    expect(
      DocumentationRegistry.getAllModules().map((m) => m.id),
      contains('chess'),
    );
    expect(DocumentationRegistry.requiredFlags('chess'), isEmpty);
    expect(documentationGroupOf['chess'], DocumentationGroup.together);
    expect(
      DocumentationRegistry.getRelatedModuleIds('games'),
      contains('chess'),
    );
    final m = _chess;
    expect(m.getTitle(context), 'Chess');
    expect(m.getSubtitle(context), 'A real game of chess, at your own pace');
    expect(m.icon, Icons.castle_outlined);
    // The next order after Snakes and Ladders' 18 that no topic uses.
    expect(m.order, 20);
  });

  testWidgets('every section has content, and the three questions are asked', (
    tester,
  ) async {
    final context = await _context(tester);
    final sections = _chess.getSections(context);
    expect(sections.map((s) => s.title), [
      'Playing',
      'Learning as you play',
      'Special moves',
      'How a game ends',
      'Offering a draw',
      'Past games and the move list',
    ]);
    for (final s in sections) {
      expect(s.contents, isNotEmpty, reason: s.id);
      for (final c in s.contents) {
        expect(c.content.trim(), isNotEmpty, reason: '${s.id}/${c.id}');
      }
    }
    expect(_chess.getFAQs(context).map((f) => f.question), [
      'Can I take a move back?',
      'Why did the game end in a draw?',
      'Why can I not castle?',
    ]);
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

    // A game with no move for 14 days ends (chess_inactivity()).
    final inactivity = RegExp(
      r"chess_inactivity\(\)[\s\S]*?interval '(\d+) days'",
    ).firstMatch(_migration('20270113100800_chess_schema_and_sessions.sql'));
    expect(inactivity, isNotNull);
    expect(all, contains('${inactivity!.group(1)} days'));

    // 75 moves each: chess_move_rule_halfmoves() counts half-moves.
    final referee = _migration('20270113100810_chess_moves_referee.sql');
    final halfmoves = RegExp(
      r'chess_move_rule_halfmoves\(\)\s*RETURNS integer[\s\S]*?SELECT (\d+)',
    ).firstMatch(referee);
    expect(halfmoves, isNotNull);
    final moves = int.parse(halfmoves!.group(1)!) ~/ 2;
    expect(all, contains('$moves moves each'));
    expect(ChessStrings.piecesEntries(en).last.body, contains('$moves moves each'));

    // The same position three times.
    final seen = RegExp(r'IF v_seen >= (\d+) THEN').firstMatch(referee);
    expect(seen?.group(1), '3');
    expect(all, contains('three times'));
    expect(ChessStrings.piecesEntries(en).last.body, contains('three times'));
  });
}
