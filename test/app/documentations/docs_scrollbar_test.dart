// Owner 2026-12-17: the guides are long; every reading list shows the
// platform's scrollbar while it scrolls.
import 'package:attune/app/documentations/user_manual/data/games_docs.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/widgets/all_manual_widget.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/documentations/user_manual/widgets/faq_widget.dart';
import 'package:attune/app/documentations/user_manual/widgets/manual_widget.dart';
import 'package:attune/core/utils/exports/export_screens.dart'
    show BottomSheetUtils;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => ProviderScope(
  child: ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  ),
);

Finder _barOver(Type t) =>
    find.ancestor(of: find.byType(t), matching: find.byType(Scrollbar));

void main() {
  setUp(DocumentationRegistry.initialize);

  testWidgets('Guide and FAQs scroll with a scrollbar, in a sheet too', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        Scaffold(
          body: Builder(
            builder:
                (context) => TextButton(
                  onPressed:
                      () => BottomSheetUtils.showDocumentationBottomSheet<void>(
                        context: context,
                        showButtons: false,
                        widget: DocumentationTabView(module: GamesDocs()),
                      ),
                  child: const Text('Open'),
                ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(_barOver(ManualWidget), findsOneWidget);
    // Scrolling shows it, and nothing complains about its controller.
    await t.drag(find.byType(ManualWidget), const Offset(0, -300));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();

    await t.tap(find.text('FAQs'));
    await t.pumpAndSettle();
    expect(_barOver(FAQWidget), findsOneWidget);
    await t.drag(find.byType(FAQWidget), const Offset(0, -200));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
  });

  testWidgets('the list of all guides has one too', (t) async {
    await t.pumpWidget(_app(const Scaffold(body: DocumentationList())));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(DocumentationList),
        matching: find.byType(Scrollbar),
      ),
      findsOneWidget,
    );
  });
}
