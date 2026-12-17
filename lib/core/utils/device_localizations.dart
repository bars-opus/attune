import 'dart:ui';

import 'package:attune/i10n/generated/app_localizations.dart';

/// The app's words in the phone's language, for text with no BuildContext
/// (a foreground-service notification, a home-screen widget). English when
/// the phone's language isn't one the app has.
AppLocalizations deviceLocalizations() {
  final language = PlatformDispatcher.instance.locale.languageCode;
  final known = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == language,
  );
  return lookupAppLocalizations(Locale(known ? language : 'en'));
}
