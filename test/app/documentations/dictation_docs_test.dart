import 'package:attune/i10n/generated/app_localizations.dart';
// Dictation (plan 2026-12-03, Task 15): the manual explains the mic in
// Planning and the Reflection Journal only while the `dictation` flag is
// on, discloses how speech becomes text, and never says "you both".
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _ids = {
  'planning': ['planning_dictation', 'planning_dictation_privacy'],
  'reflectionJournal': ['journal_dictation', 'journal_dictation_privacy'],
};

Future<BuildContext> _context(WidgetTester tester, Set<String> flags) async {
  late BuildContext context;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [documentationFlagsProvider.overrideWith((ref) async => flags)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (c, ref, _) {
            ref.watch(documentationFlagsProvider);
            context = c;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return context;
}

List<ManualContent> _contents(BuildContext context, String topic) => [
      for (final s in DocumentationRegistry.getById(topic)!.getSections(context)) ...s.contents,
    ];

void main() {
  setUp(DocumentationRegistry.initialize);

  test('the dictation passage needs the dictation flag', () {
    expect(DocumentationRegistry.passageVisible('dictation', const {}), isFalse);
    expect(DocumentationRegistry.passageVisible('dictation', const {'dictation'}), isTrue);
    expect(DocumentationRegistry.allRequiredFlags, contains('dictation'));
  });

  testWidgets('dictation passages show only with the flag', (tester) async {
    for (final on in [false, true]) {
      final context = await _context(tester, on ? const {'dictation'} : const {});
      for (final MapEntry(key: topic, value: ids) in _ids.entries) {
        final present = _contents(context, topic).map((c) => c.id).toSet();
        for (final id in ids) {
          expect(present.contains(id), on, reason: '$topic $id with the flag ${on ? 'on' : 'off'}');
        }
      }
    }
    final context = await _context(tester, const {'dictation'});
    final planning = _contents(context, 'planning');
    final journal = _contents(context, 'reflectionJournal');
    ManualContent byId(List<ManualContent> all, String id) => all.firstWhere((c) => c.id == id);
    expect(byId(planning, 'planning_dictation').title, 'Talk instead of typing');
    expect(byId(planning, 'planning_dictation_privacy').type, ManualContentType.tip);
    expect(byId(journal, 'journal_dictation').title, 'Talk instead of typing');
    expect(byId(journal, 'journal_dictation_privacy').type, ManualContentType.tip);
    // The platform fallback (Open question 1, recommended: allowed) is
    // disclosed in both tips.
    for (final tip in [byId(planning, 'planning_dictation_privacy'), byId(journal, 'journal_dictation_privacy')]) {
      expect(tip.content, contains("Attune doesn't record or keep anything you say."));
      expect(tip.content, contains("Apple's or Google's speech service"));
    }
  });

  testWidgets('no "both of you" or "you both" in either topic', (tester) async {
    final context = await _context(tester, const {'dictation'});
    for (final topic in _ids.keys) {
      final module = DocumentationRegistry.getById(topic)!;
      final text = [
        for (final s in module.getSections(context)) ...[
          s.title,
          s.subtitle,
          for (final c in s.contents) ...[c.title, c.content, ...?c.bulletPoints],
        ],
        for (final f in module.getFAQs(context)) ...[f.question, f.answer],
      ].join('\n').toLowerCase();
      expect(text, isNot(contains('both of you')), reason: topic);
      expect(text, isNot(contains('you both')), reason: topic);
    }
  });

  testWidgets('ids are new and unique', (tester) async {
    final context = await _context(tester, const {'dictation'});
    final all = <String>[
      for (final m in DocumentationRegistry.getAllModules())
        for (final s in m.getSections(context)) ...[s.id, for (final c in s.contents) c.id],
    ];
    expect(all.toSet().length, all.length, reason: 'no id is used twice');
    for (final ids in _ids.values) {
      for (final id in ids) {
        expect(all.where((x) => x == id), hasLength(1), reason: id);
      }
    }
  });
}
