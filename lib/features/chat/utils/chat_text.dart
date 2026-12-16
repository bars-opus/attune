import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The English words, for code that has neither a BuildContext nor a Ref
/// (and for tests that read the plain English).
AppLocalizations chatEnglish() => lookupAppLocalizations(const Locale('en'));

/// The words in the language the person chose, for chat code that runs
/// outside a widget. English when the app's locale can't be read.
AppLocalizations chatTextFor(Ref ref) {
  try {
    return lookupAppLocalizations(ref.read(currentLocaleProvider));
  } catch (_) {
    return chatEnglish();
  }
}
