// lib/features/quiz/presentation/screens/conflict_style_loading_screen.dart

import 'package:attune/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import '../../../../core/utils/exports/export_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/conflict_style_questions.dart';
import '../../domain/models/conflict_style_result.dart';
import '../providers/quiz_providers.dart';

class ConflictStyleLoadingScreen extends ConsumerStatefulWidget {
  final ConflictStyleResult result;
  final Map<int, int?> answers;
  final Function(ConflictStyleResult) onComplete;

  const ConflictStyleLoadingScreen({
    super.key,
    required this.result,
    required this.answers,
    required this.onComplete,
  });

  @override
  ConsumerState<ConflictStyleLoadingScreen> createState() =>
      _ConflictStyleLoadingScreenState();
}

class _ConflictStyleLoadingScreenState
    extends ConsumerState<ConflictStyleLoadingScreen> {
  late final String _idempotencyKey;
  bool _isSaving = false;

  String get _progressKey {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? 'anonymous';
    return 'conflict_style_quiz_progress_${ConflictStyleQuestions.instrumentVersion}_$userId';
  }

  @override
  void initState() {
    super.initState();
    final userId = Supabase.instance.client.auth.currentUser?.id ?? 'anonymous';
    _idempotencyKey =
        'conflict_${DateTime.now().microsecondsSinceEpoch}_$userId';

    _saveResult();
  }

  Future<void> _saveResult() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final savedResult = await ref.read(
        saveConflictQuizResultProvider((
          quizType: 'conflict',
          answers: widget.answers,
          result: widget.result,
          idempotencyKey: _idempotencyKey,
        )).future,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_progressKey);

      if (mounted) {
        widget.onComplete(savedResult);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        await showQuizSaveFailedDialog(
          context,
          error: e,
          onBack: () => Navigator.pop(context),
          onRetry: _saveResult,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => QuizProcessingView(
    caption: AppLocalizations.of(context)!.quiz_loadingConflict,
    semanticsLabel: AppLocalizations.of(context)!.quiz_loadingConflictSemantics,
  );
}
