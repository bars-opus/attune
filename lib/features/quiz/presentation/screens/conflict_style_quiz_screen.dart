// lib/features/quiz/presentation/screens/conflict_style_quiz_screen.dart

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'dart:convert';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import '../widgets/quiz_deck_body.dart';
import '../../data/conflict_style_questions.dart';
import '../../domain/services/conflict_style_scoring_service.dart';

class ConflictStyleQuizScreen extends ConsumerStatefulWidget {
  const ConflictStyleQuizScreen({super.key});

  @override
  ConsumerState<ConflictStyleQuizScreen> createState() =>
      _ConflictStyleQuizScreenState();
}

class _ConflictStyleQuizScreenState
    extends ConsumerState<ConflictStyleQuizScreen> {
  Map<int, int?> _answers = {};

  /// The question on the card (0-based); saved as currentScreen (owner
  /// 2026-12-16: one question per card, was 5 a page).
  int _index = 0;
  late final List<QuestionData> _questions = ConflictStyleQuestions.getAllQuestions();

  String get _progressKey {
    final userId = ref.read(currentUserIdProvider) ?? 'anonymous';
    return 'conflict_style_quiz_progress_${ConflictStyleQuestions.instrumentVersion}_$userId';
  }

  @override
  void initState() {
    super.initState();
    // After the first frame: the resume question is a dialog.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkForSavedProgress();
    });
  }

  Future<void> _checkForSavedProgress() async {
    final saved = ref.read(sharedPreferencesProvider).getString(_progressKey);
    if (saved != null) {
      try {
        final data = jsonDecode(saved) as Map<String, dynamic>;
        final savedAnswers = data['answers'] as Map<String, dynamic>;
        final savedScreen = (data['currentScreen'] as num).toInt();

        final restoredAnswers = <int, int?>{};
        for (final entry in savedAnswers.entries) {
          restoredAnswers[int.parse(entry.key)] =
              (entry.value as num?)?.toInt();
        }

        if (restoredAnswers.values.any((v) => v != null)) {
          if (!mounted) return;
          _showResumeDialog(
            restoredAnswers,
            savedScreen,
          );
        }
      } catch (_) {
        // Invalid saved data, ignore
      }
    }
  }

  void _showResumeDialog(Map<int, int?> savedAnswers, int savedScreen) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.quiz_resumeTitle),
            content: Text(AppLocalizations.of(context)!.quiz_resumeConflict),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _startFresh();
                },
                child: Text(AppLocalizations.of(context)!.quiz_startOver),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _resumeQuiz(savedAnswers, savedScreen);
                },
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: Text(AppLocalizations.of(context)!.commonContinue),
              ),
            ],
          ),
    );
  }

  void _resumeQuiz(Map<int, int?> savedAnswers, int savedScreen) {
    // The first question not yet answered (older saves counted pages of 5).
    final firstOpen = _questions.indexWhere(
      (q) => savedAnswers[q.globalIndex] == null,
    );
    setState(() {
      _answers = Map<int, int?>.from(savedAnswers);
      _index = firstOpen == -1 ? _questions.length - 1 : firstOpen;
    });
  }

  Future<void> _startFresh() async {
    await ref.read(sharedPreferencesProvider).remove(_progressKey);
    if (!mounted) return;
    setState(() {
      _answers = {};
      _index = 0;
    });
  }

  Future<void> _saveProgress() async {
    if (_answers.isEmpty) return;
    final data = {
      'answers': _answers.map((k, v) => MapEntry(k.toString(), v)),
      'currentScreen': _index,
    };
    await ref
        .read(sharedPreferencesProvider)
        .setString(_progressKey, jsonEncode(data));
  }

  void _onAnswerChanged(int globalIndex, int value) {
    setState(() {
      _answers[globalIndex] = value;
    });
    _saveProgress();
  }

  void _next() {
    if (_index < _questions.length - 1) {
      setState(() => _index++);
      _saveProgress();
    } else {
      _submitQuiz();
    }
  }

  void _previous() {
    if (_index == 0) return;
    setState(() => _index--);
    _saveProgress();
  }

  Future<void> _showExitConfirmation() async {
    if (_answers.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final loc = AppLocalizations.of(context)!;
    final exit = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: loc.quiz_exitTitle,
      message: loc.quiz_exitBody,
      confirmText: loc.quiz_exitConfirm,
    );
    if (!exit || !mounted) return;
    _saveProgress();
    Navigator.pop(context);
  }

  Future<void> _submitQuiz() async {
    final totalQuestions = _questions.length;
    if (_answers.length != totalQuestions) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.quiz_answerAll),
        ),
      );
      return;
    }

    // Validate all answers
    for (int i = 0; i < totalQuestions; i++) {
      final value = _answers[i];
      if (value == null || value < 1 || value > 7) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.quiz_invalidAnswer),
          ),
        );
        return;
      }
    }

    if (!mounted) return;

    // Calculate result (pure function)
    final result = ConflictStyleScoringService.calculateScore(_answers);

    // Navigate to loading screen
    context.pushNamed(
      'conflictStyleLoading',
      extra: (
        result: result,
        answers: Map<int, int?>.from(_answers),
        onComplete: (ConflictStyleResult savedResult) {
          context.pushReplacementNamed(
            'conflictStyleResult',
            queryParameters: quizRevealParams,
            extra: savedResult,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => QuizDeckBody(
    title: AppLocalizations.of(context)!.quiz_conflictStyleTitle,
    quizType: 'conflict',
    about: AppLocalizations.of(context)!.quiz_conflictAbout,
    icon: Icons.handshake_outlined,
    questions: _questions,
    index: _index,
    answers: _answers,
    onAnswer: _onAnswerChanged,
    onNext: _next,
    onPrevious: _previous,
    onClose: _showExitConfirmation,
    heroPrefix: 'know-conflict',
  );
}
