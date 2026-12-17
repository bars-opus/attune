import 'package:attune/i10n/generated/app_localizations.dart';
// Contacts phase 4 (docs/superpowers/specs/2026-12-11-contacts-design.md):
// the Contacts topic is always listed (the block has no flag); sharing in
// the chat shows only while chat_contact_sharing is on, a contact on a to-do
// only while planning_workspace_r1 is on, and the privacy promises are there.
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_groups.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

List<ManualContent> _contents(BuildContext context) => [
  for (final s in DocumentationRegistry.getById(
    'contacts',
  )!.getSections(context))
    ...s.contents,
];

String _allText(BuildContext context) {
  final m = DocumentationRegistry.getById('contacts')!;
  return [
    m.getTitle(context),
    m.getSubtitle(context),
    for (final s in m.getSections(context)) ...[
      s.title,
      s.subtitle ?? '',
      for (final c in s.contents) ...[c.title, c.content, ...?c.bulletPoints],
    ],
    for (final f in m.getFAQs(context)) ...[f.question, f.answer],
  ].join('\n');
}

void main() {
  setUp(DocumentationRegistry.initialize);

  test('always listed, in Doing things together, next to Planning', () {
    expect(DocumentationRegistry.requiredFlags('contacts'), isEmpty);
    expect(
      DocumentationRegistry.visibleModules(const {}).map((m) => m.id),
      contains('contacts'),
    );
    expect(documentationGroupOf['contacts'], DocumentationGroup.together);
    expect(
      DocumentationRegistry.getRelatedModuleIds('contacts'),
      containsAll(['planning', 'chat']),
    );
    expect(
      DocumentationRegistry.getRelatedModuleIds('planning'),
      contains('contacts'),
    );
  });

  test('the chat passage needs chat_contact_sharing', () {
    expect(
      DocumentationRegistry.passageVisible('contactSharing', const {}),
      isFalse,
    );
    expect(
      DocumentationRegistry.passageVisible('contactSharing', const {
        'chat_contact_sharing',
      }),
      isTrue,
    );
    expect(
      DocumentationRegistry.allRequiredFlags,
      contains('chat_contact_sharing'),
    );
  });

  testWidgets('chat and to-do parts follow their flags', (tester) async {
    for (final chat in [false, true]) {
      for (final r1 in [false, true]) {
        final context = await _context(tester, {
          if (chat) 'chat_contact_sharing',
          if (r1) 'planning_workspace_r1',
        });
        final ids = _contents(context).map((c) => c.id).toSet();
        final reason = 'chat $chat, r1 $r1';
        expect(ids.contains('contacts_chat_send'), chat, reason: reason);
        expect(ids.contains('contacts_todo'), r1, reason: reason);
        // Always: the block, the table column and privacy.
        expect(
          ids,
          containsAll([
            'contacts_block_add',
            'contacts_table_column',
            'contacts_privacy_points',
          ]),
          reason: reason,
        );
        final use = _contents(
          context,
        ).firstWhere((c) => c.id == 'contacts_block_use');
        expect(use.content.contains('Send in chat'), chat, reason: reason);
      }
    }
  });

  testWidgets('names the five template blocks and the privacy promises', (
    tester,
  ) async {
    final context = await _context(tester, const {
      'chat_contact_sharing',
      'planning_workspace_r1',
    });
    final text = _allText(context);
    for (final title in [
      'Suppliers',
      'Trip contacts',
      'Midwife & hospital',
      'Who to call',
      'Useful numbers',
    ]) {
      expect(text, contains(title));
    }
    expect(text, contains("never asks to read your phone's contacts"));
    expect(text, contains('only gets the one person you pick'));
    expect(text, contains('never appear in notifications'));
    expect(text.toLowerCase(), isNot(contains('both of you')));
    expect(text.toLowerCase(), isNot(contains('you both')));
  });
}
