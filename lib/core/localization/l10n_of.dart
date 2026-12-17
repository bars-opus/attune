import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// The app's words for [context]. A shared widget built outside the app's
/// localisation setup (a bare widget test, a preview) gets the English from
/// the same language file, never a missing-value crash.
AppLocalizations l10nOf(BuildContext context) =>
    AppLocalizations.of(context) ?? lookupAppLocalizations(const Locale('en'));
