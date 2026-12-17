// lib/features/games/this_or_that/data/models/game_round.dart

import 'dart:convert';

import 'package:attune/i10n/generated/app_localizations.dart';

class GameRound {
  final String id;
  final String sessionId;
  final int roundNumber;
  final String? questionId;
  final String? answerA;
  final String? answerB;
  final bool? hasAnswerA;
  final bool? hasAnswerB;
  final DateTime? answerASubmittedAt;
  final DateTime? answerBSubmittedAt;
  final bool bothAnswered;
  final DateTime? revealTriggeredAt;
  final bool isCustom;
  final Map<String, dynamic>? customQuestionData;
  final String? questionText;
  final String? optionA;
  final String? optionB;
  final String? emojiA;
  final String? emojiB;
  final bool isInteresting;

  GameRound({
    required this.id,
    required this.sessionId,
    required this.roundNumber,
    this.questionId,
    this.answerA,
    this.answerB,
    this.hasAnswerA,
    this.hasAnswerB,
    this.answerASubmittedAt,
    this.answerBSubmittedAt,
    required this.bothAnswered,
    this.revealTriggeredAt,
    this.isCustom = false,
    this.customQuestionData,
    this.questionText,
    this.optionA,
    this.optionB,
    this.emojiA,
    this.emojiB,
    this.isInteresting = false,
  });

  factory GameRound.fromJson(Map<String, dynamic> json) {
    final customQuestionData = _parseCustomQuestionData(
      json['custom_question_data'],
    );
    final questionData = _parseQuestionData(json['game_questions']);

    return GameRound(
      id: json['id'],
      sessionId: json['session_id'],
      roundNumber: json['round_number'],
      questionId: json['question_id'],
      answerA: json['answer_a'],
      answerB: json['answer_b'],
      hasAnswerA: json['has_answer_a'] as bool?,
      hasAnswerB: json['has_answer_b'] as bool?,
      answerASubmittedAt:
          json['answer_a_submitted_at'] != null
              ? DateTime.parse(json['answer_a_submitted_at'])
              : null,
      answerBSubmittedAt:
          json['answer_b_submitted_at'] != null
              ? DateTime.parse(json['answer_b_submitted_at'])
              : null,
      bothAnswered: json['both_answered'] ?? false,
      revealTriggeredAt:
          json['reveal_triggered_at'] != null
              ? DateTime.parse(json['reveal_triggered_at'])
              : null,
      isCustom: json['is_custom'] ?? false,
      customQuestionData: customQuestionData,
      questionText:
          customQuestionData?['question_text'] as String? ??
          questionData?['question_text'] as String?,
      optionA:
          customQuestionData?['option_a'] as String? ??
          questionData?['option_a'] as String?,
      optionB:
          customQuestionData?['option_b'] as String? ??
          questionData?['option_b'] as String?,
      emojiA: _emojiOrNull(
        customQuestionData?['emoji_a'] as String? ??
            questionData?['emoji_a'] as String?,
      ),
      emojiB: _emojiOrNull(
        customQuestionData?['emoji_b'] as String? ??
            questionData?['emoji_b'] as String?,
      ),
      isInteresting:
          customQuestionData?['is_interesting'] as bool? ??
          questionData?['is_interesting'] as bool? ??
          false,
    );
  }

  /// [value] when it is an emoji. Some seeded questions carry an icon's
  /// name ('golf', 'game') where the emoji goes; drawn, it read "golf Mini
  /// golf" (owner 2026-12-13). Plain letters and digits are no emoji.
  static String? _emojiOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (RegExp(r'^[\x00-\x7F]+$').hasMatch(trimmed)) return null;
    return trimmed;
  }

  bool get hasUserAAnswered =>
      hasAnswerA ?? (answerA != null && answerA!.isNotEmpty);
  bool get hasUserBAnswered =>
      hasAnswerB ?? (answerB != null && answerB!.isNotEmpty);
  /// The question, or the words for a round that has none.
  String displayQuestionTextIn(AppLocalizations l) =>
      questionText ?? l.games_thisOrThat_questionUnavailable;
  String? get answerAText => _choiceToText(answerA);
  String? get answerBText => _choiceToText(answerB);

  String? _choiceToText(String? answer) {
    switch (answer) {
      case 'a':
        return optionA;
      case 'b':
        return optionB;
      default:
        return answer;
    }
  }

  static Map<String, dynamic>? _parseCustomQuestionData(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return null;
  }

  static Map<String, dynamic>? _parseQuestionData(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is List && raw.isNotEmpty) {
      final first = raw.first;
      if (first is Map<String, dynamic>) return first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return null;
  }
}
