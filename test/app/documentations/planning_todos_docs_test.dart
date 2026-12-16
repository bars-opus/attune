import 'package:attune/i10n/generated/app_localizations.dart';
// Planning to-dos plan 2026-12-03, Task 12: the manual explains To-dos and
// reminders, after "Building a plan", and the Planning topic never says
// "you both" / "both of you".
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

  testWidgets('To-dos and reminders: one section, after Building a plan', (
    tester,
  ) async {
    final context = await _context(tester);
    final module = DocumentationRegistry.getById('planning')!;
    final sections = module.getSections(context);
    final section = sections.where((s) => s.id == 'planning_todos_reminders');
    expect(
      section,
      hasLength(1),
      reason: 'section planning_todos_reminders not found',
    );
    final s = section.single;
    expect(s.title, 'To-dos and reminders');
    expect(s.subtitle, "What's yours, and a nudge on the day");
    expect(s.icon, Icons.checklist_rounded);
    expect(s.order, 4);
    expect(
      sections.indexOf(s),
      sections.indexWhere((x) => x.id == 'planning_blocks') + 1,
    );
    expect(
      [for (final c in s.contents) c.id],
      [
        'planning_todos_view',
        'planning_todo_reminders',
        'planning_goal_nudges',
        'planning_reminders_quiet',
      ],
    );
    expect(s.contents.last.type, ManualContentType.tip);
    final text = [for (final c in s.contents) c.content].join('\n');
    expect(text, contains('Settings → Notifications'));
    expect(text, contains('In Home & bills it comes the day before.'));
    // Final review I-1: dated bills are in the list, opened, not ticked.
    expect(
      text,
      contains(
        'Bills with a due date in Home & bills are listed too; tap one to open its plan.',
      ),
    );
    // No flag: To-dos ships without a client flag.
    expect(DocumentationRegistry.requiredFlags('planning'), isEmpty);
  });

  testWidgets('the Planning bullet mentions To-dos', (tester) async {
    final context = await _context(tester);
    final module = DocumentationRegistry.getById('planning')!;
    final tabs = module
        .getSections(context)
        .expand((s) => s.contents)
        .firstWhere((c) => c.id == 'planning_tabs');
    expect(
      tabs.bulletPoints!.first,
      '**Planning:** your to-dos, then your categories and plans, with what you worked on recently.',
    );
  });

  testWidgets('no "you both" or "both of you"; ** balanced', (tester) async {
    final context = await _context(tester);
    final module = DocumentationRegistry.getById('planning')!;
    final texts = <String>[
      module.getTitle(context),
      module.getSubtitle(context),
      for (final s in module.getSections(context)) ...[
        s.title,
        s.subtitle ?? '',
        for (final c in s.contents) ...[c.title, c.content, ...?c.bulletPoints],
      ],
      for (final f in module.getFAQs(context)) ...[f.question, f.answer],
    ];
    for (final t in texts) {
      final lower = t.toLowerCase();
      expect(lower.contains('both of you'), isFalse, reason: t);
      expect(lower.contains('you both'), isFalse, reason: t);
      expect('**'.allMatches(t).length.isEven, isTrue, reason: t);
    }
  });
}
