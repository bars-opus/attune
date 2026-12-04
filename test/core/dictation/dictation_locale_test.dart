// Dictation (plan 2026-12-03, Task 4): the recogniser locale for the app's
// language, falling back to the device's.
import 'dart:ui';

import 'package:attune/core/dictation/dictation_locale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? resolve(
    String app,
    Locale device,
    List<String> available, {
    String? system,
  }) => resolveDictationLocale(
    appLanguage: app,
    deviceLocale: device,
    available: available,
    systemLocaleId: system,
  );

  test('same language and the device region', () {
    expect(
      resolve('pt', const Locale('pt', 'BR'), ['pt-PT', 'pt-BR', 'en-US']),
      'pt-BR',
    );
    expect(
      resolve('de', const Locale('de', 'AT'), ['de-DE', 'de-AT']),
      'de-AT',
    );
  });

  test('same language and its default region', () {
    expect(
      resolve('pt', const Locale('en', 'GB'), ['pt-PT', 'pt-BR']),
      'pt-BR',
    );
    expect(
      resolve('es', const Locale('en', 'US'), ['es-MX', 'es-ES']),
      'es-ES',
    );
    // Ruling (Task 4): both cases above also come first by id, so they
    // can't tell step 2 from step 3. Here the default region sorts last.
    expect(
      resolve('en', const Locale('fr', 'FR'), ['en-AU', 'en-US']),
      'en-US',
    );
    expect(
      resolve('fr', const Locale('en', 'US'), ['fr-CA', 'fr-FR']),
      'fr-FR',
    );
  });

  test('same language, first by sorted id', () {
    expect(
      resolve('fr', const Locale('en', 'US'), ['fr-CH', 'fr-CA']),
      'fr-CA',
    );
  });

  test("the recogniser's system locale when the language isn't there", () {
    expect(
      resolve('it', const Locale('en', 'US'), ['en-US'], system: 'en-US'),
      'en-US',
    );
    expect(
      resolve('it', const Locale('en', 'US'), ['en-US'], system: 'ja-JP'),
      isNull,
    );
  });

  test('nothing available: the platform default', () {
    expect(resolve('fr', const Locale('fr', 'FR'), []), isNull);
  });

  test("Android ids ('fr_FR') work the same and come back as given", () {
    expect(
      resolve('fr', const Locale('fr', 'FR'), ['fr_CA', 'fr_FR']),
      'fr_FR',
    );
    expect(resolve('pt', const Locale('en'), ['pt_PT', 'pt_BR']), 'pt_BR');
    expect(
      resolve('it', const Locale('en'), ['en_US'], system: 'en-US'),
      'en_US',
    );
  });

  test('case is ignored in the comparison', () {
    expect(
      resolve('EN', const Locale('en', 'gb'), ['EN-gb', 'en-US']),
      'EN-gb',
    );
  });

  test('excluded ids are never picked (review I3: a locale found to have '
      'no recogniser)', () {
    // iOS lists the preferred language first even when unsupported.
    expect(
      resolveDictationLocale(
        appLanguage: 'en',
        deviceLocale: const Locale('en', 'NG'),
        available: ['en-NG', 'en-GB', 'en-US'],
        exclude: {'en-NG'},
      ),
      'en-US',
    );
    expect(
      resolveDictationLocale(
        appLanguage: 'it',
        deviceLocale: const Locale('it', 'IT'),
        available: ['it-IT'],
        systemLocaleId: 'it-IT',
        exclude: {'it-IT'},
      ),
      isNull,
    );
  });
}
