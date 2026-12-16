// lib/features/conflict_translator/domain/services/translator_pattern_service.dart
//
// Spec 8 (plan review §3.5): the counted need insight is gone —
// nothing tallies how often a need came up. What is left is how a need
// reads, including the seventh (communal obligation; definition pending
// clinician sign-off).
import 'package:attune/i10n/generated/app_localizations.dart';

String translatorNeedDisplay(AppLocalizations l, String need) {
  switch (need) {
    case 'respect':
      return l.translator_need_respect;
    case 'fairness':
      return l.translator_need_fairness;
    case 'affection':
      return l.translator_need_affection;
    case 'security':
      return l.translator_need_security;
    case 'autonomy':
      return l.translator_need_autonomy;
    case 'rest':
      return l.translator_need_rest;
    case 'communal_obligation':
      return l.translator_need_communal_obligation;
    default:
      return need;
  }
}
