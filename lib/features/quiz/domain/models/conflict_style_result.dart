// lib/features/quiz/domain/models/conflict_style_result.dart

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:equatable/equatable.dart';

class ConflictStyleResult extends Equatable {
  static const _canonicalOrder = <String, int>{
    'collaborating': 0,
    'competing': 1,
    'avoiding': 2,
    'accommodating': 3,
    'compromising': 4,
  };

  final int collaborating;
  final int competing;
  final int avoiding;
  final int accommodating;
  final int compromising;
  final String primary;
  final String secondary;
  final int separation;
  final int instrumentVersion;
  final int resultVersion;
  final DateTime? completedAt;

  const ConflictStyleResult({
    required this.collaborating,
    required this.competing,
    required this.avoiding,
    required this.accommodating,
    required this.compromising,
    required this.primary,
    required this.secondary,
    required this.separation,
    this.instrumentVersion = 1,
    this.resultVersion = 1,
    this.completedAt,
  });

  factory ConflictStyleResult.fromJson(Map<String, dynamic> json) {
    int readScore(String key) => (json[key] as num?)?.round() ?? 0;

    return ConflictStyleResult(
      collaborating: readScore('collaborating'),
      competing: readScore('competing'),
      avoiding: readScore('avoiding'),
      accommodating: readScore('accommodating'),
      compromising: readScore('compromising'),
      primary: json['primary'] ?? 'collaborating',
      secondary: json['secondary'] ?? 'compromising',
      separation: json['separation'] ?? 0,
      instrumentVersion: json['instrument_version'] ?? 1,
      resultVersion: json['result_version'] ?? 1,
      completedAt: DateTime.tryParse(json['completed_at'] as String? ?? ''),
    );
  }

  ConflictStyleResult copyWith({int? resultVersion, DateTime? completedAt}) {
    return ConflictStyleResult(
      collaborating: collaborating,
      competing: competing,
      avoiding: avoiding,
      accommodating: accommodating,
      compromising: compromising,
      primary: primary,
      secondary: secondary,
      separation: separation,
      instrumentVersion: instrumentVersion,
      resultVersion: resultVersion ?? this.resultVersion,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'collaborating': collaborating,
      'competing': competing,
      'avoiding': avoiding,
      'accommodating': accommodating,
      'compromising': compromising,
      'primary': primary,
      'secondary': secondary,
      'separation': separation,
      'instrument_version': instrumentVersion,
      'result_version': resultVersion,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  List<Map<String, dynamic>> get spectrumData {
    return [
      {'value': collaborating, 'key': 'collaborating'},
      {'value': competing, 'key': 'competing'},
      {'value': avoiding, 'key': 'avoiding'},
      {'value': accommodating, 'key': 'accommodating'},
      {'value': compromising, 'key': 'compromising'},
    ]..sort((a, b) {
      final scoreOrder = (b['value'] as int).compareTo(a['value'] as int);
      if (scoreOrder != 0) return scoreOrder;
      return _canonicalOrder[a['key']]!.compareTo(_canonicalOrder[b['key']]!);
    });
  }

  bool get isMixed => separation > 0 && separation < 10;
  bool get isTied => separation == 0;

  String getPrimaryDisplay(AppLocalizations loc) {
    return displayNameOf(loc, primary);
  }

  String getSecondaryDisplay(AppLocalizations loc) {
    return displayNameOf(loc, secondary);
  }

  String getMixedDisplay(AppLocalizations loc) {
    final p = getPrimaryDisplay(loc);
    final s = getSecondaryDisplay(loc);
    return isTied ? loc.quiz_conflictTied(p, s) : loc.quiz_conflictMixed(p, s);
  }

  /// The style's name in the person's language, by its key.
  static String displayNameOf(AppLocalizations loc, String key) {
    switch (key) {
      case 'collaborating':
        return loc.quiz_conflictNameCollaborating;
      case 'competing':
        return loc.quiz_conflictNameCompeting;
      case 'avoiding':
        return loc.quiz_conflictNameAvoiding;
      case 'accommodating':
        return loc.quiz_conflictNameAccommodating;
      case 'compromising':
        return loc.quiz_conflictNameCompromising;
      default:
        return key;
    }
  }

  String getSummary(AppLocalizations loc) {
    final p = getPrimaryDisplay(loc);
    final s = getSecondaryDisplay(loc);
    if (isTied) return loc.quiz_conflictSummaryTie(p, s);
    if (isMixed) return loc.quiz_conflictSummaryMixed(p, s);
    return loc.quiz_conflictSummaryLean(p, s);
  }

  String getDescription(AppLocalizations loc) {
    switch (primary) {
      case 'collaborating':
        return loc.quiz_conflictDescCollaborating;
      case 'competing':
        return loc.quiz_conflictDescCompeting;
      case 'avoiding':
        return loc.quiz_conflictDescAvoiding;
      case 'accommodating':
        return loc.quiz_conflictDescAccommodating;
      case 'compromising':
        return loc.quiz_conflictDescCompromising;
      default:
        return '';
    }
  }

  @override
  List<Object?> get props => [
    collaborating,
    competing,
    avoiding,
    accommodating,
    compromising,
    primary,
    secondary,
    separation,
    instrumentVersion,
    resultVersion,
    completedAt,
  ];
}
