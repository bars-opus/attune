import 'package:attune/i10n/generated/app_localizations.dart';
// Subscriptions phase 3, Task 7: the manual's Plans topic shows only while
// subscriptions_enabled is on; Pulse and the Reflection Journal each say
// what Plus adds there, under the same flag.
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _flag = 'subscriptions_enabled';

Future<BuildContext> _context(WidgetTester tester, Set<String> flags) async {
  late BuildContext context;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentationFlagsProvider.overrideWith((ref) async => flags),
      ],
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,         home: Consumer(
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
  for (final s in DocumentationRegistry.getById(topic)!.getSections(context))
    ...s.contents,
];

String _all(BuildContext context, String topic) =>
    _contents(context, topic).map((c) => '${c.title} ${c.content}').join(' ');

void main() {
  setUp(DocumentationRegistry.initialize);

  test('Plans is listed only while subscriptions are on', () {
    expect(DocumentationRegistry.requiredFlags('plans'), [_flag]);
    expect(
      DocumentationRegistry.visibleModules(const {}).map((m) => m.id),
      isNot(contains('plans')),
    );
    expect(
      DocumentationRegistry.visibleModules(const {_flag}).map((m) => m.id),
      contains('plans'),
    );
    expect(documentationGroupOf['plans'], DocumentationGroup.startHere);
  });

  test('the Pulse and Journal passages declare the flag', () {
    for (final id in ['pulsePlus', 'journalPlus']) {
      expect(DocumentationRegistry.passageVisible(id, const {}), isFalse);
      expect(DocumentationRegistry.passageVisible(id, const {_flag}), isTrue);
    }
  });

  testWidgets('Plans says what is free, what Plus adds, and what never '
      'changes', (tester) async {
    final c = await _context(tester, const {_flag});
    final text = _all(c, 'plans');
    for (final words in [
      'free month',
      'One Couples plan covers',
      'Restore purchases',
      'Settings > Plan',
      'never part of a plan',
      'stays yours',
    ]) {
      expect(text, contains(words), reason: words);
    }
    expect(text, isNot(contains('both of you')));
  });

  testWidgets('Pulse and Journal say what Plus adds only under the flag', (
    tester,
  ) async {
    var c = await _context(tester, const {});
    expect(_all(c, 'pulse'), isNot(contains('Plus')));
    expect(_all(c, 'reflectionJournal'), isNot(contains('Solo')));

    c = await _context(tester, const {_flag});
    expect(_all(c, 'pulse'), contains('Your weeks'));
    expect(_all(c, 'reflectionJournal'), contains('Solo'));
  });

  testWidgets('plans_reminders_and_endings: the free month reminders and '
      'what happens when a plan or a relationship ends', (tester) async {
    final c = await _context(tester, const {_flag});
    final ids = _contents(c, 'plans').map((x) => x.id).toList();
    expect(ids, containsAll(['plans_reminders', 'plans_relationship_ends']));
    final text = _all(c, 'plans');
    for (final words in [
      'two reminders',
      'only by name',
      'never named to your partner',
      'relationship ends',
      'Solo',
    ]) {
      expect(text, contains(words), reason: words);
    }
    for (final banned in ['hurry', 'last chance', "don't miss", 'days left']) {
      expect(text.toLowerCase(), isNot(contains(banned)), reason: banned);
    }
  });
}
