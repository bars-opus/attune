// lib/features/quiz/presentation/screens/quiz_loading_screen.dart

import 'package:attune/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import 'dart:async';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class QuizLoadingScreen extends ConsumerStatefulWidget {
  final Map<int, int?> answers;
  final String quizType;
  final Function(AttachmentResult) onComplete;

  const QuizLoadingScreen({
    super.key,
    required this.answers,
    required this.quizType,
    required this.onComplete,
  });

  @override
  ConsumerState<QuizLoadingScreen> createState() => _QuizLoadingScreenState();
}

class _QuizLoadingScreenState extends ConsumerState<QuizLoadingScreen> {
  bool _isComplete = false;
  AttachmentResult? _result;

  @override
  void initState() {
    super.initState();
    _processQuiz();
  }

  Future<void> _processQuiz() async {
    // Start timing
    final startTime = DateTime.now();

    // Step 1: Calculate score (client-side)
    final result = AttachmentScoringService.calculateScore(widget.answers);
    _result = result;

    // Step 2: Save to database. A failure asks, as the conflict quiz does
    // (owner 2026-12-16: a failed save used to leave this screen up forever).
    final params = (
      quizType: widget.quizType,
      answers: widget.answers,
      result: result,
    );
    try {
      await ref.read(saveQuizResultProvider(params).future);
    } catch (e) {
      // A failed family entry stays failed; read it fresh on Try again.
      ref.invalidate(saveQuizResultProvider(params));
      if (mounted) {
        await showQuizSaveFailedDialog(
          context,
          error: e,
          onBack: () => Navigator.pop(context),
          onRetry: _processQuiz,
        );
      }
      return;
    }

    // Step 3: Ensure minimum 2.5 second loading time (gift sequence anticipation)
    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    final remaining = 2500 - elapsed;
    
    if (remaining > 0) {
      await Future.delayed(Duration(milliseconds: remaining));
    }

    if (mounted) {
      setState(() {
        _isComplete = true;
      });
      
      // Small delay for fade out/in transition
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (mounted) {
        widget.onComplete(_result!);
      }
    }
  }

  @override
  Widget build(BuildContext context) => QuizProcessingView(
    caption: AppLocalizations.of(context)!.quiz_loadingAttachment,
    semanticsLabel: AppLocalizations.of(context)!.quiz_loadingAttachmentSemantics,
  );
}
