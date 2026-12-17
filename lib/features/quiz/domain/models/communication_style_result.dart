// lib/features/quiz/domain/models/communication_style_result.dart

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:equatable/equatable.dart';

class CommunicationStyleResult extends Equatable {
  static const Map<String, int> _canonicalOrder = {
    'assertive': 0,
    'passive': 1,
    'aggressive': 2,
    'passive_aggressive': 3,
  };

  final int assertive;
  final int passive;
  final int aggressive;
  final int passiveAggressive;
  final String primary;
  final String secondary;
  final int separation;
  final int instrumentVersion;
  final int resultVersion;
  final DateTime? completedAt;

  const CommunicationStyleResult({
    required this.assertive,
    required this.passive,
    required this.aggressive,
    required this.passiveAggressive,
    required this.primary,
    required this.secondary,
    required this.separation,
    this.instrumentVersion = 1,
    this.resultVersion = 1,
    this.completedAt,
  });

  factory CommunicationStyleResult.fromJson(Map<String, dynamic> json) {
    return CommunicationStyleResult(
      assertive: json['assertive'] ?? 0,
      passive: json['passive'] ?? 0,
      aggressive: json['aggressive'] ?? 0,
      passiveAggressive: json['passive_aggressive'] ?? 0,
      primary: json['primary'] ?? 'assertive',
      secondary: json['secondary'] ?? 'passive',
      separation: json['separation'] ?? 0,
      instrumentVersion: json['instrument_version'] ?? 1,
      resultVersion: json['result_version'] ?? 1,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'assertive': assertive,
      'passive': passive,
      'aggressive': aggressive,
      'passive_aggressive': passiveAggressive,
      'primary': primary,
      'secondary': secondary,
      'separation': separation,
      'instrument_version': instrumentVersion,
      'result_version': resultVersion,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  CommunicationStyleResult copyWith({
    int? assertive,
    int? passive,
    int? aggressive,
    int? passiveAggressive,
    String? primary,
    String? secondary,
    int? separation,
    int? instrumentVersion,
    int? resultVersion,
    DateTime? completedAt,
  }) {
    return CommunicationStyleResult(
      assertive: assertive ?? this.assertive,
      passive: passive ?? this.passive,
      aggressive: aggressive ?? this.aggressive,
      passiveAggressive: passiveAggressive ?? this.passiveAggressive,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      separation: separation ?? this.separation,
      instrumentVersion: instrumentVersion ?? this.instrumentVersion,
      resultVersion: resultVersion ?? this.resultVersion,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  List<Map<String, dynamic>> get spectrumData {
    return [
      {'value': assertive, 'key': 'assertive'},
      {'value': passive, 'key': 'passive'},
      {'value': aggressive, 'key': 'aggressive'},
      {'value': passiveAggressive, 'key': 'passive_aggressive'},
    ]..sort((a, b) {
      final valueCompare = (b['value'] as int).compareTo(a['value'] as int);
      if (valueCompare != 0) {
        return valueCompare;
      }

      return _canonicalOrder[a['key']]!.compareTo(_canonicalOrder[b['key']]!);
    });
  }

  bool get isMixed => separation < 10;
  bool get isTie => separation == 0;

  String getPrimaryDisplay(AppLocalizations loc) {
    return displayNameOf(loc, primary);
  }

  String getSecondaryDisplay(AppLocalizations loc) {
    return displayNameOf(loc, secondary);
  }

  String getMixedDisplay(AppLocalizations loc) {
    return loc.quiz_commMixed(getPrimaryDisplay(loc), getSecondaryDisplay(loc));
  }

  /// The style's name in the person's language, by its key.
  static String displayNameOf(AppLocalizations loc, String key) {
    switch (key) {
      case 'assertive': return loc.quiz_commNameAssertive;
      case 'passive': return loc.quiz_commNamePassive;
      case 'aggressive': return loc.quiz_commNameAggressive;
      case 'passive_aggressive': return loc.quiz_commNamePassiveAggressive;
      default: return key;
    }
  }

  String getSummary(AppLocalizations loc) {
    final p = getPrimaryDisplay(loc);
    final s = getSecondaryDisplay(loc);
    if (isTie) return loc.quiz_commSummaryTie(p, s);
    if (isMixed) return loc.quiz_commSummaryMixed(p, s);
    return loc.quiz_commSummaryLean(p, s);
  }

  String getDescription(AppLocalizations loc) {
    switch (primary) {
      case 'assertive':
        return loc.quiz_commDescAssertive;
      case 'passive':
        return loc.quiz_commDescPassive;
      case 'aggressive':
        return loc.quiz_commDescAggressive;
      case 'passive_aggressive':
        return loc.quiz_commDescPassiveAggressive;
      default:
        return '';
    }
  }

  @override
  List<Object?> get props => [
    assertive,
    passive,
    aggressive,
    passiveAggressive,
    primary,
    secondary,
    separation,
    instrumentVersion,
    resultVersion,
    completedAt,
  ];
}
