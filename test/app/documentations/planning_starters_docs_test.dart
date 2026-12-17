import 'package:attune/i10n/generated/app_localizations.dart';
// Planning personalised starters (plan 2026-12-03, Phase 2): the manual says
// the starter categories fit About us (stage, how you live, children) and
// names the To-dos category. "you both" / "both of you" is guarded for the
// whole Planning topic in planning_todos_docs_test.dart.
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _context(WidgetTester tester) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,       home: Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    ),
  );
  return context;
}

void main() {
  setUp(DocumentationRegistry.initialize);

  testWidgets('Starter categories: fitted to About us, with To-dos', (
    tester,
  ) async {
    final context = await _context(tester);
    final sections = DocumentationRegistry.getById(
      'planning',
    )!.getSections(context);
    final section = sections.where((s) => s.id == 'planning_starters');
    expect(
      section,
      hasLength(1),
      reason: 'section planning_starters not found',
    );
    final s = section.single;
    expect(s.title, 'Starter categories');
    expect(s.order, 5);
    expect(
      sections.last,
      same(s),
      reason: 'after To-dos and reminders; earlier sections keep their order',
    );
    expect(
      [for (final c in s.contents) c.id],
      [
        'planning_starters_fit',
        'planning_starters_todos',
        'planning_starters_events',
        'planning_starters_changes',
        'planning_starters_ideas',
      ],
    );
    expect(s.contents.last.type, ManualContentType.tip);
    final text = [for (final c in s.contents) c.content].join('\n');
    for (final phrase in [
      'About us',
      'To-dos',
      'Every couple gets Events',
      'what you\'re celebrating',
      'customary rites',
      'Baby',
      'Next visit',
      'Family',
      'Suggested for you',
    ]) {
      expect(text, contains(phrase), reason: phrase);
    }
    expect(text, contains('Nothing is ever removed, hidden or moved for you.'));
    // Final fix pass M5: what the server actually guarantees.
    for (final phrase in [
      'when it fits what you shared',
      "isn't added if your journal already has one like it",
      'Events, Baby, Family and Next visit can be deleted',
      "they won't come back",
      'even without an owner or a date',
    ]) {
      expect(text, contains(phrase), reason: phrase);
    }
    expect(text, isNot(contains('Every journal gets a To-dos category')));
    expect(text, isNot(contains('are there unless you live apart')));
  });
}
