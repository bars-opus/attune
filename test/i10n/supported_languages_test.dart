// Every language the picker offers has its strings and a dictation region;
// Hindi and Arabic are in, and Arabic lays out right to left (2026-12-17).
import 'package:attune/core/dictation/dictation_locale.dart';
import 'package:attune/core/localization/app_language.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the picker offers the 8 languages, Hindi and Arabic included', () {
    expect(supportedLanguages.map((l) => l.code), [
      'en',
      'es',
      'fr',
      'de',
      'it',
      'pt',
      'hi',
      'ar',
    ]);
  });

  test('each has generated strings and a dictation region', () {
    final generated =
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
    for (final l in supportedLanguages) {
      expect(generated, contains(l.code), reason: l.code);
      expect(kDictationDefaultRegion[l.code], isNotNull, reason: l.code);
      expect(lookupAppLocalizations(Locale(l.code)).commonSave, isNotEmpty);
    }
  });

  test('the anniversary uses the number, not the English ordinal', () {
    final hi = lookupAppLocalizations(const Locale('hi'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(hi.coupleProfile_stripAnniversary('5th', 5), 'आपके साथ के 5 साल');
    expect(hi.coupleProfile_stripAnniversary('1st', 1), 'आपकी पहली सालगिरह');
    expect(ar.coupleProfile_stripAnniversary('5th', 5), isNot(contains('5th')));
  });

  testWidgets('Arabic lays out right to left', (t) async {
    late TextDirection dir;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            dir = Directionality.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(dir, TextDirection.rtl);
  });
}
