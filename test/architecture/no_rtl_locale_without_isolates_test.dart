// Spec 1 W10b (§2.3), batch 7 review M-1: a tripwire. Today every language
// the app ships reads left to right, so a phone number inside a sentence
// ("Call 0800 000 000") follows a left-to-right word and shows in order.
// In a right-to-left translation its digit groups would show reversed
// ("000 000 0800", "(233+)"). Adding such a language must come with
// left-to-right isolates (U+2066 ... U+2069) around each number below.
import 'dart:convert';
import 'dart:io';

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Right-to-left languages (ISO 639-1, plus 'iw' for older Hebrew codes).
const _rightToLeft = {
  'ar',
  'he',
  'iw',
  'fa',
  'ur',
  'ps',
  'sd',
  'yi',
  'dv',
  'ug',
  'ckb',
  'ku',
};

const _numbersInSentences = '''
Wrap the number in a left-to-right isolate first (owner item, W10b):
  lib/i10n/app_en.arb flow_codeSubtitle, flow_whatsAppTitle, flow_codeCalling,
  flow_freshStartBody, support_call, support_text, support_callConfirmTitle,
  support_textConfirmTitle; and the country button's "(+233)" in
  lib/features/auth/sign_up/presentation/steps/phone_step.dart.''';

/// The strings with a phone number inside a sentence.
const _numberKeys = {
  'flow_codeSubtitle': 'number',
  'flow_whatsAppTitle': 'number',
  'flow_codeCalling': 'number',
  'flow_freshStartBody': 'phone',
  'support_call': 'number',
  'support_text': 'number',
  'support_callConfirmTitle': 'number',
  'support_textConfirmTitle': 'number',
};

void main() {
  // 2026-12-17: Arabic ships, so every right-to-left language must wrap
  // each number in a left-to-right isolate (U+2066 … U+2069).
  test('no right-to-left language ships before its numbers are isolated', () {
    final rtl = AppLocalizations.supportedLocales
        .where((l) => _rightToLeft.contains(l.languageCode))
        .map((l) => l.languageCode);
    for (final code in rtl) {
      final arb =
          jsonDecode(File('lib/i10n/app_$code.arb').readAsStringSync())
              as Map<String, dynamic>;
      _numberKeys.forEach((key, name) {
        expect(
          arb[key] as String,
          contains('\u2066{$name}\u2069'),
          reason: '$code $key\n$_numbersInSentences',
        );
      });
    }
    // The country button's "+233" is isolated in a right-to-left layout.
    expect(
      File(
        'lib/features/auth/sign_up/presentation/steps/phone_step.dart',
      ).readAsStringSync(),
      contains(r'\u2066${country.dialCode}\u2069'),
    );
  });
}
