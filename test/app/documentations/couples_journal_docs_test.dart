import 'package:attune/i10n/generated/app_localizations.dart';
// The Couples journal topic: what Planning's help button opens. It names
// every related topic in its own text with a link, so someone who never
// finds the Related tab still gets there.
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/core/utils/exports/export_screens.dart' show BottomSheetUtils;
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Set<String> flags) => ProviderScope(
  overrides: [documentationFlagsProvider.overrideWith((ref) async => flags)],
  child: ScreenUtilInit(
    designSize: const Size(375, 812),
    builder:
        (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,           home: Scaffold(
            body: DocumentationTabView(module: CouplesJournalDocs()),
          ),
        ),
  ),
);

Finder _link(String title) => find.widgetWithText(InfoRowWidget, title);

Future<void> _scrollTo(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).last);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
}

void main() {
  setUp(DocumentationRegistry.initialize);

  test(
    'Planning, the calendar, the map, the reflection journal and endings are related',
    () {
      expect(DocumentationRegistry.getRelatedModuleIds('couplesJournal'), [
        'planning',
        'together',
        'coupleMap',
        'reflectionJournal',
        'relationshipLifecycle',
      ]);
    },
  );

  testWidgets('its own text links every related topic', (t) async {
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,         home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final linked = [
      for (final s in CouplesJournalDocs().getSections(context))
        for (final c in s.contents)
          if (c.type == ManualContentType.link) c.linkedModuleId,
    ];
    expect(
      linked.toSet(),
      DocumentationRegistry.getRelatedModuleIds('couplesJournal').toSet(),
    );
  });

  // Owner 2026-11-28: a link opens its topic in a sheet of its own, over
  // this one; from there a related topic takes that sheet's place, so there
  // are never more than two and swiping down returns to where you began.
  testWidgets('related sheets stack two deep, never three', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          documentationFlagsProvider.overrideWith(
            (ref) async => {ChatFeatureFlags.coupleMap},
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,                 home: Scaffold(
                  body: Builder(
                    builder:
                        (context) => TextButton(
                          onPressed:
                              () => BottomSheetUtils.showDocumentationBottomSheet<
                                void
                              >(
                                context: context,
                                showButtons: false,
                                widget: DocumentationTabView(
                                  module: CouplesJournalDocs(),
                                ),
                              ),
                          child: const Text('Open'),
                        ),
                  ),
                ),
              ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    List<DocumentationTabView> views() =>
        t.widgetList<DocumentationTabView>(find.byType(DocumentationTabView)).toList();

    await _scrollTo(t, _link('Planning'));
    await t.tap(_link('Planning'));
    await t.pumpAndSettle();
    expect(views().map((v) => v.module.id), ['couplesJournal', 'planning']);

    // Planning's own Related tab, then the calendar: it replaces Planning.
    await t.tap(find.text('Related').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Together calendar').last);
    await t.pumpAndSettle();
    expect(views().map((v) => v.module.id), ['couplesJournal', 'together']);
    expect(find.textContaining('Back to'), findsNothing);
  });

  testWidgets('a link to a switched-off feature is left out', (t) async {
    await t.pumpWidget(_app(const {}));
    await t.pumpAndSettle();
    await _scrollTo(t, _link('Pausing, ending and your space'));
    expect(_link('Your map'), findsNothing);
  });

  testWidgets('it says how to search your plans', (t) async {
    late BuildContext context;
    await t.pumpWidget(MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Builder(builder: (c) {
      context = c;
      return const SizedBox();
    })));
    final text = [
      for (final s in CouplesJournalDocs().getSections(context))
        for (final c in s.contents) c.content,
    ].join(' ');
    expect(text, contains('tap the search circle'));
    expect(text, contains("never searched"));
  });
}
