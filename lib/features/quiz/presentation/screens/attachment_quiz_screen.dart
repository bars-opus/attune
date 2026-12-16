// lib/features/quiz/presentation/screens/attachment_quiz_screen.dart

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/features/quiz/data/attachment_questions.dart';
import 'package:attune/features/quiz/data/local/quiz_progress_store.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:attune/features/quiz/domain/models/saved_quiz_progress.dart';
import 'package:attune/features/quiz/presentation/widgets/question_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttachmentQuizScreen extends ConsumerStatefulWidget {
  final String quizType;

  const AttachmentQuizScreen({super.key, required this.quizType});

  @override
  ConsumerState<AttachmentQuizScreen> createState() =>
      _AttachmentQuizScreenState();
}

class _AttachmentQuizScreenState extends ConsumerState<AttachmentQuizScreen>
    with WidgetsBindingObserver {
  late PageController _pageController;
  late QuizProgressStore _progressStore;
  Map<int, int?> _answers = {};
  int _currentScreen = 0;
  bool _isResuming = false;
  bool _isFirstFrame = true;

  final int _questionsPerScreen = 5;
  late List<List<QuestionData>> _screens;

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
    _pageController.dispose();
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

  Future<void> _initializeProgressStore() async {
    final prefs = await SharedPreferences.getInstance();
    _progressStore = QuizProgressStore(prefs);
  }

  void _initializeQuestions() {
    final allQuestions = AttachmentQuestions.getAllQuestions();
    _screens = [];
    for (var i = 0; i < allQuestions.length; i += _questionsPerScreen) {
      _screens.add(
        allQuestions.sublist(
          i,
          i + _questionsPerScreen > allQuestions.length
              ? allQuestions.length
              : i + _questionsPerScreen,
        ),
      );
    }
    _pageController = PageController();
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
                    _formatDate(AppLocalizations.of(context)!, saved.lastUpdated),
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
    setState(() {
      _answers = saved.answers;
      _currentScreen = saved.currentScreen;
      _isResuming = true;
    });

    // Jump to the saved screen after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentScreen);
      }
      setState(() {
        _isResuming = false;
      });
    });
  }

  void _startFresh() {
    setState(() {
      _answers = {};
      _currentScreen = 0;
    });
    _progressStore.clearProgress(widget.quizType);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  void _saveProgress() {
    if (_answers.isNotEmpty && !_isResuming) {
      _progressStore.saveProgress(
        quizType: widget.quizType,
        currentScreen: _currentScreen,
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

  void _nextScreen() {
    if (_currentScreen < _screens.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentScreen++;
      });
      _saveProgress();
    } else if (_currentScreen == _screens.length - 1) {
      _submitQuiz();
    }
  }

  void _previousScreen() {
    if (_currentScreen > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentScreen--;
      });
      _saveProgress();
    } else {
      // On first screen, confirm exit
      _showExitConfirmation();
    }
  }

  Future<void> _showExitConfirmation() async {
    final exit = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: AppLocalizations.of(context)!.quiz_exitTitle,
      message: AppLocalizations.of(context)!.quiz_exitBody,
      confirmText: AppLocalizations.of(context)!.quiz_exitConfirm,
    );
    if (!exit || !mounted) return;
    _saveProgress();
    Navigator.pop(context);
  }

  Future<void> _submitQuiz() async {
    final totalQuestions = _screens.length * _questionsPerScreen;
    if (_answers.length != totalQuestions) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.quiz_answerAll),
        ),
      );
      return;
    }

    // Clear saved progress on successful submission
    await _progressStore.clearProgress(widget.quizType);

    if (!mounted) return;

    context.pushNamed(
      'attachmentQuizLoading',
      extra: (
        answers: Map<int, int?>.from(_answers),
        quizType: widget.quizType,
        onComplete: (AttachmentResult result) {
          context.pushReplacementNamed(
            'attachmentQuizResult',
            extra: (result: result, quizType: widget.quizType),
          );
        },
      ),
    );
  }

  String _formatDate(AppLocalizations loc, DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) return loc.quiz_savedDaysAgo(diff.inDays);
    if (diff.inHours > 0) return loc.quiz_savedHoursAgo(diff.inHours);
    if (diff.inMinutes > 0) return loc.quiz_savedMinutesAgo(diff.inMinutes);
    return loc.quiz_savedJustNow;
  }

  @override
  Widget build(BuildContext context) {
    if (_screens.isEmpty || _pageController == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_isResuming) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _screens.length,
      onPageChanged: (index) {
        setState(() {
          _currentScreen = index;
        });
      },
      itemBuilder: (context, index) {
        final questions = _screens[index];
        return QuestionScreen(
          title: AppLocalizations.of(context)!.quiz_attachmentStyleTitle,
          screenIndex: index,
          totalScreens: _screens.length,
          questions: questions,
          answers: _answers,
          onAnswerChanged: _onAnswerChanged,
          onNext: _nextScreen,
          onPrevious: _previousScreen,
          isFirstScreen: index == 0,
          isLastScreen: index == _screens.length - 1,
        );
      },
    );
  }
}
