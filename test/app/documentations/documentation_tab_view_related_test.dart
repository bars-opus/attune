import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/app/documentations/user_manual/data/games_docs.dart';
import 'package:attune/app/documentations/user_manual/data/truth_or_dare_docs.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/core/utils/exports/export_screens.dart' show BottomSheetUtils, DocumentationModule;

void main() {
  setUp(() {
    DocumentationRegistry.initialize();
  });

  Widget buildTestable(module) {
    return ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,           home: Scaffold(body: DocumentationTabView(module: module)),
        ),
      ),
    );
  }

  testWidgets('shows a Related tab for a module with related ids', (tester) async {
    await tester.pumpWidget(buildTestable(GamesDocs()));
    await tester.pumpAndSettle();

    expect(find.text('Related'), findsOneWidget);
  });

  testWidgets('shows no Related tab for a module without related ids', (tester) async {
    await tester.pumpWidget(buildTestable(TruthOrDareDocs()));
    await tester.pumpAndSettle();

    expect(find.text('Related'), findsNothing);
  });

  // Owner 2026-11-28: a related topic opens in a sheet of its own over this
  // one, with its full Guide and FAQs; two sheets at most.
  Widget buildInSheet(DocumentationModule module) {
    return ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales,           home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => BottomSheetUtils.showDocumentationBottomSheet<void>(
                  context: context,
                  showButtons: false,
                  widget: DocumentationTabView(module: module),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openRelatedTruthOrDare(WidgetTester tester, {bool fromFaqs = false}) async {
    await tester.pumpWidget(buildInSheet(GamesDocs()));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    if (fromFaqs) {
      await tester.tap(find.text('FAQs'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Related'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Truth or Dare').first);
    await tester.pumpAndSettle();
  }

  testWidgets('a related card opens the topic in its own sheet, over this one; '
      'swiping it away comes back', (tester) async {
    await openRelatedTruthOrDare(tester);
    final views = tester.widgetList<DocumentationTabView>(find.byType(DocumentationTabView)).toList();
    expect(views, hasLength(2), reason: 'Games stays under it');
    expect(views.last.module, isA<TruthOrDareDocs>());
    expect(views.last.relatedDepth, 1);
    expect(find.textContaining('Back to'), findsNothing);

    Navigator.of(tester.element(find.byWidget(views.last))).pop();
    await tester.pumpAndSettle();
    final left = tester.widgetList<DocumentationTabView>(find.byType(DocumentationTabView));
    expect(left.single.module, isA<GamesDocs>());
  });

  // Owner 2026-11-28: each tab scrolls on its own, so the sheet's own drag
  // never saw a pull at the top; a pull down past the top now closes it.
  for (final tab in ['Guide', 'FAQs']) {
    testWidgets('pulling down at the top of $tab closes the sheet', (tester) async {
      await tester.pumpWidget(buildInSheet(GamesDocs()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentationTabView), findsOneWidget);
      final body = find.byType(TabBarView);
      await tester.drag(body, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentationTabView), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
  }

  testWidgets('scrolling the guide up does not close it', (tester) async {
    await tester.pumpWidget(buildInSheet(GamesDocs()));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(TabBarView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentationTabView), findsOneWidget);
  });

  testWidgets('the new sheet opens on its Guide, even from FAQs', (tester) async {
    await openRelatedTruthOrDare(tester, fromFaqs: true);
    expect(find.text('How it works'), findsWidgets); // a real ManualSection title in TruthOrDareDocs
  });
}
