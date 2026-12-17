import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/presentation/widgets/spectrum_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the bar fills to its share as the animation runs', (t) async {
    final c = AnimationController(vsync: const TestVSync());
    addTearDown(c.dispose);
    await t.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
        home: Scaffold(
          body: SpectrumBar(
            label: 'Secure',
            percentage: 60,
            color: Colors.green,
            animation: c,
          ),
        ),
      ),
    ));
    double value() =>
        t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
            .value!;
    expect(value(), 0);
    c.value = 1;
    await t.pump();
    expect(value(), closeTo(0.6, 0.001));
  });
}
