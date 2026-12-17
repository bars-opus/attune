// lib/features/quiz/domain/models/love_language_result.dart
//
// Spec 5 (R5-5, research 06 A2): "What feels loving to me right now". Five
// ways, each rated not really / a little / a lot, with optional moments it
// applies to. No primary, no type, changeable at any time. Stored with
// `instrument_version: 2`; a v1 (15-question, percentage) result is read
// through [LoveLanguageResult.fromJson] and its typology dropped.

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:equatable/equatable.dart';

enum LovingWay {
  words('words'),
  time('time'),
  help('help'),
  touch('touch'),
  gifts('gifts');

  const LovingWay(this.key);
  final String key;

  String labelFor(AppLocalizations loc) => switch (this) {
    words => loc.quiz_lovingWayWords,
    time => loc.quiz_lovingWayTime,
    help => loc.quiz_lovingWayHelp,
    touch => loc.quiz_lovingWayTouch,
    gifts => loc.quiz_lovingWayGifts,
  };

  /// The lower-case form, for use inside a list or sentence.
  String inlineLabelFor(AppLocalizations loc) => switch (this) {
    words => loc.quiz_lovingWayInlineWords,
    time => loc.quiz_lovingWayInlineTime,
    help => loc.quiz_lovingWayInlineHelp,
    touch => loc.quiz_lovingWayInlineTouch,
    gifts => loc.quiz_lovingWayInlineGifts,
  };

  /// A short example under the way in the editor, so each one means the
  /// same thing to everyone (owner 2026-12-17).
  String exampleFor(AppLocalizations loc) => switch (this) {
    words => loc.quiz_lovingWayWordsExample,
    time => loc.quiz_lovingWayTimeExample,
    help => loc.quiz_lovingWayHelpExample,
    touch => loc.quiz_lovingWayTouchExample,
    gifts => loc.quiz_lovingWayGiftsExample,
  };
}

enum LovingRating {
  notReally('not_really'),
  aLittle('a_little'),
  aLot('a_lot');

  const LovingRating(this.key);
  final String key;

  String labelFor(AppLocalizations loc) => switch (this) {
    notReally => loc.quiz_lovingRatingNotReally,
    aLittle => loc.quiz_lovingRatingALittle,
    aLot => loc.quiz_lovingRatingALot,
  };
}

enum LovingMoment {
  stressed('stressed'),
  sad('sad'),
  celebrating('celebrating'),
  everyday('everyday');

  const LovingMoment(this.key);
  final String key;

  String labelFor(AppLocalizations loc) => switch (this) {
    stressed => loc.quiz_lovingMomentStressed,
    sad => loc.quiz_lovingMomentSad,
    celebrating => loc.quiz_lovingMomentCelebrating,
    everyday => loc.quiz_lovingMomentEveryday,
  };

  /// The lower-case form, inside the "Especially ..." sentence.
  String inlineLabelFor(AppLocalizations loc) => switch (this) {
    stressed => loc.quiz_lovingMomentInlineStressed,
    sad => loc.quiz_lovingMomentInlineSad,
    celebrating => loc.quiz_lovingMomentInlineCelebrating,
    everyday => loc.quiz_lovingMomentInlineEveryday,
  };
}

/// [items] as one phrase: "a", "a and b", "a, b and c".
String lovingJoin(AppLocalizations loc, List<String> items) {
  if (items.length < 2) return items.join();
  if (items.length == 2) return loc.flow_listTwo(items[0], items[1]);
  return loc.reflectionJournal_listJoin(
    items.sublist(0, items.length - 1).join(', '),
    items.last,
  );
}

/// The chosen moments as one sentence, in the editor's order: "Especially
/// when stressed, when celebrating and every day." (owner 2026-12-17).
String lovingMomentsSentence(AppLocalizations loc, Set<LovingMoment> moments) {
  final parts = [
    for (final m in LovingMoment.values)
      if (moments.contains(m)) m.inlineLabelFor(loc),
  ];
  if (parts.isEmpty) return '';
  return loc.quiz_lovingEspeciallyList(lovingJoin(loc, parts));
}

class LoveLanguageResult extends Equatable {
  const LoveLanguageResult({
    required this.ratings,
    required this.moments,
    required this.updatedAt,
    this.fromEarlierVersion = false,
  });

  static const int instrumentVersion = 2;

  final Map<LovingWay, LovingRating> ratings;
  final Set<LovingMoment> moments;
  final DateTime updatedAt;

  /// Read from a v1 result: ratings approximated from its percentages.
  final bool fromEarlierVersion;

  factory LoveLanguageResult.fromJson(Map<String, dynamic> json) {
    if (json['instrument_version'] == instrumentVersion) {
      final raw = Map<String, dynamic>.from(json['ratings'] as Map? ?? {});
      return LoveLanguageResult(
        ratings: {
          for (final way in LovingWay.values)
            if (_rating(raw[way.key]) case final r?) way: r,
        },
        moments: {
          for (final m in (json['moments'] as List? ?? const []))
            ...LovingMoment.values.where((x) => x.key == m),
        },
        updatedAt:
            DateTime.tryParse(json['updated_at'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
    }
    // v1: five percentages summing to 100 (an even spread is 20 each).
    LovingRating fromShare(Object? v) {
      final n = (v as num?) ?? 0;
      if (n >= 25) return LovingRating.aLot;
      if (n >= 15) return LovingRating.aLittle;
      return LovingRating.notReally;
    }

    return LoveLanguageResult(
      ratings: {
        LovingWay.words: fromShare(json['words']),
        LovingWay.time: fromShare(json['quality_time']),
        LovingWay.help: fromShare(json['acts']),
        LovingWay.touch: fromShare(json['touch']),
        LovingWay.gifts: fromShare(json['gifts']),
      },
      moments: const {},
      updatedAt:
          DateTime.tryParse(json['completed_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      fromEarlierVersion: true,
    );
  }

  static LovingRating? _rating(Object? key) {
    for (final r in LovingRating.values) {
      if (r.key == key) return r;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'instrument_version': instrumentVersion,
    'ratings': {for (final e in ratings.entries) e.key.key: e.value.key},
    'moments': [
      for (final m in LovingMoment.values)
        if (moments.contains(m)) m.key,
    ],
    'updated_at': updatedAt.toIso8601String(),
  };

  /// The ways rated [rating], in a fixed order.
  List<LovingWay> rated(LovingRating rating) => [
    for (final way in LovingWay.values)
      if (ratings[way] == rating) way,
  ];

  /// One line for a list row: what helps a lot (never a type).
  String summaryFor(AppLocalizations loc) {
    final lot = rated(LovingRating.aLot);
    if (lot.isNotEmpty) {
      return loc.quiz_lovingSummaryALot(
        lot.map((w) => w.inlineLabelFor(loc)).join(', '),
      );
    }
    final little = rated(LovingRating.aLittle);
    if (little.isNotEmpty) {
      return loc.quiz_lovingSummaryALittle(
        little.map((w) => w.inlineLabelFor(loc)).join(', '),
      );
    }
    return loc.quiz_lovingSummaryNone;
  }

  @override
  List<Object?> get props => [
    ratings.entries.map((e) => '${e.key.key}=${e.value.key}').toList()..sort(),
    moments.map((m) => m.key).toList()..sort(),
    updatedAt,
    fromEarlierVersion,
  ];
}
