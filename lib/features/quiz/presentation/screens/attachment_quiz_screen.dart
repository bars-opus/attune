// lib/features/quiz/presentation/screens/attachment_quiz_screen.dart

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/features/quiz/data/attachment_questions.dart';
import 'package:attune/features/quiz/data/local/quiz_progress_store.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:attune/features/quiz/domain/models/saved_quiz_progress.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_deck_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';

class AttachmentQuizScreen extends ConsumerStatefulWidget {
  final String quizType;

  const AttachmentQuizScreen({super.key, required this.quizType});

  @override
  ConsumerState<AttachmentQuizScreen> createState() =>
      _AttachmentQuizScreenState();
}

class _AttachmentQuizScreenState extends ConsumerState<AttachmentQuizScreen>
    with WidgetsBindingObserver {
  late QuizProgressStore _progressStore;
  Map<int, int?> _answers = {};

  /// The question on the card (0-based). Saved as the progress's
  /// currentScreen (owner 2026-12-16: one question per card, was 5 a page).
  int _index = 0;
  bool _isResuming = false;

  late final List<QuestionData> _questions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeProgressStore();
    _initializeQuestions();
    _checkForSavedProgress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Save progress when app goes to background
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _saveProgress();
    }
  }

  // The app's preferences, there from the start: the first frame reads
  // the store (owner 2026-12-16: fetching it here crashed Start quiz).
  void _initializeProgressStore() {
    _progressStore = QuizProgressStore(ref.read(sharedPreferencesProvider));
  }

  void _initializeQuestions() {
    _questions = AttachmentQuestions.getAllQuestions();
  }

  void _checkForSavedProgress() {
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_progressStore.hasSavedProgress(widget.quizType)) {
        _showResumeDialog();
      }
    });
  }

  void _showResumeDialog() {
    final saved = _progressStore.loadProgress(widget.quizType);
    if (saved == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.quiz_resumeTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.quiz_resumeAnswered(
                    saved.answeredCount,
                    saved.totalQuestions,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.quiz_resumeLastSaved(
                    _formatDate(saved.lastUpdated),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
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
                  _resumeQuiz(saved);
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

  void _resumeQuiz(SavedQuizProgress saved) {
    // The first question not yet answered (older saves counted pages of 5).
    final firstOpen = _questions.indexWhere(
      (q) => saved.answers[q.globalIndex] == null,
    );
    setState(() {
      _answers = Map<int, int?>.from(saved.answers);
      _index = firstOpen == -1 ? _questions.length - 1 : firstOpen;
    });
  }

  void _startFresh() {
    setState(() {
      _answers = {};
      _index = 0;
    });
    _progressStore.clearProgress(widget.quizType);
  }

  void _saveProgress() {
    if (_answers.isNotEmpty && !_isResuming) {
      _progressStore.saveProgress(
        quizType: widget.quizType,
        currentScreen: _index,
        answers: _answers,
      );
    }
  }

  void _onAnswerChanged(int globalIndex, int value) {
    setState(() {
      _answers[globalIndex] = value;
    });
    // Auto-save progress after each answer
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
    if (_questions.any((q) => _answers[q.globalIndex] == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.quiz_answerAll),
        ),
      );
      return;
    }

    if (!mounted) return;

    // Saved progress is cleared only once the result is saved: a failed
    // save keeps the answers on this device (owner 2026-12-16).
    final progressStore = _progressStore;
    context.pushNamed(
      'attachmentQuizLoading',
      extra: (
        answers: Map<int, int?>.from(_answers),
        quizType: widget.quizType,
        onComplete: (AttachmentResult result) {
          progressStore.clearProgress(widget.quizType);
          context.pushReplacementNamed(
            'attachmentQuizResult',
            queryParameters: quizRevealParams,
            extra: (result: result, quizType: widget.quizType),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final loc = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) return loc.quiz_savedDaysAgo(diff.inDays);
    if (diff.inHours > 0) return loc.quiz_savedHoursAgo(diff.inHours);
    if (diff.inMinutes > 0) return loc.quiz_savedMinutesAgo(diff.inMinutes);
    return loc.quiz_savedJustNow;
  }

  @override
  Widget build(BuildContext context) => QuizDeckBody(
    title: AppLocalizations.of(context)!.quiz_attachmentStyleTitle,
    quizType: widget.quizType,
    about: AppLocalizations.of(context)!.quiz_attachmentAbout,
    icon: Icons.all_inclusive,
    questions: _questions,
    index: _index,
    answers: _answers,
    onAnswer: _onAnswerChanged,
    onNext: _next,
    onPrevious: _previous,
    onClose: _showExitConfirmation,
    heroPrefix: 'know-attachment',
  );
}
