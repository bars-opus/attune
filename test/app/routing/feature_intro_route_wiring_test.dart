import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/app/documentations/user_manual/data/healing_docs.dart';
import 'package:attune/core/intro/presentation/widgets/feature_intro_flow_gate.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Healing Mode intro gate shows HealingDocs content on first entry', (tester) async {
    await tester.pumpWidget(
      MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
        home: ScreenUtilInit(
          designSize: const Size(800, 600),
          builder: (_, __) => FeatureIntroFlowGate(
            module: HealingDocs(),
            briefParagraph: 'Test paragraph.',
            launchLabel: 'Enter Healing Mode',
            buildFeature: () => const Scaffold(body: Text('Healing Journey Stub')),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.textContaining('Healing Mode'), findsWidgets);
    expect(find.text('Healing Journey Stub'), findsNothing);
  });
}
