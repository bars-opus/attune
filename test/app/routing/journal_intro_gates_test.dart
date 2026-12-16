import 'package:attune/i10n/generated/app_localizations.dart';
// Owner 2026-12-16: the personal (Reflection) journal and the couples
// journal each open on their own intro first, as Healing does: what the
// journal is, then its guide and its FAQs, then the journal (and its own
// first questions). Once seen on this phone, straight to the journal.
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/app/routing/journal_intro_gates.dart';
import 'package:attune/core/intro/data/seen_feature_intro_store.dart';
import 'package:attune/core/intro/presentation/screens/feature_intro_flow_screen.dart';
import 'package:attune/core/intro/presentation/widgets/feature_intro_flow_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget child) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
  home: ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => child,
  ),
);

Widget _stub() => const Scaffold(body: Text('The journal'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (name, build, docs, brief) in [
    (
      'personal',
      ({SeenFeatureIntroStore? store}) =>
          personalJournalIntroGate(buildFeature: _stub, storeOverride: store),
      ReflectionJournalDocs(),
      'never sees',
    ),
    (
      'couples',
      ({SeenFeatureIntroStore? store}) =>
          couplesJournalIntroGate(buildFeature: _stub, storeOverride: store),
      CouplesJournalDocs(),
      'both see',
    ),
  ]) {
    testWidgets('$name journal: its intro first, not the journal', (
      tester,
    ) async {
      await tester.pumpWidget(_app(build()));
      await tester.pump(const Duration(milliseconds: 600));
      final gate = tester.widget<FeatureIntroFlowGate>(
        find.byType(FeatureIntroFlowGate),
      );
      expect(gate.module.id, docs.id);
      expect(gate.briefParagraph, contains(brief));
      expect(find.byType(FeatureIntroFlowScreen), findsOneWidget);
      expect(find.text('The journal'), findsNothing);
      // The words under "Welcome To …", centred (owner 2026-12-16).
      expect(
        tester.widget<Text>(find.textContaining(brief)).textAlign,
        TextAlign.center,
      );
    });

    testWidgets('$name journal: once seen, the journal itself', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final store = SeenFeatureIntroStore(prefs);
      await store.markIntroSeen(docs.id);
      await tester.pumpWidget(_app(build(store: store)));
      await tester.pump();
      expect(find.text('The journal'), findsOneWidget);
    });
  }

  testWidgets('the couples journal has its important FAQs', (tester) async {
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
    final questions =
        CouplesJournalDocs()
            .getFAQs(context)
            .map((f) => f.question)
            .toList();
    expect(questions, contains('Can either of us change or delete things?'));
    expect(
      questions,
      contains('A plan has become a sore point. Can we set it aside?'),
    );
  });
}

class _FakeContext extends Fake implements BuildContext {}
