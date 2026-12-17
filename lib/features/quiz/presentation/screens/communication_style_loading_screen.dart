// lib/features/quiz/presentation/screens/communication_style_loading_screen.dart

import 'package:attune/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/utils/exports/export_screens.dart';
import '../../data/communication_style_questions.dart';
import '../../domain/models/communication_style_result.dart';
import '../providers/quiz_providers.dart';

class CommunicationStyleLoadingScreen extends ConsumerStatefulWidget {
  final CommunicationStyleResult result;
  final Map<int, int?> answers;
  final Function(CommunicationStyleResult) onComplete;

  const CommunicationStyleLoadingScreen({
    super.key,
    required this.result,
    required this.answers,
    required this.onComplete,
  });

  @override
  ConsumerState<CommunicationStyleLoadingScreen> createState() =>
      _CommunicationStyleLoadingScreenState();
}

class _CommunicationStyleLoadingScreenState
    extends ConsumerState<CommunicationStyleLoadingScreen> {

  String get _progressKey {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? 'anonymous';
    return 'communication_style_quiz_progress_${CommunicationStyleQuestions.instrumentVersion}_$userId';
  }

  @override
  void initState() {
    super.initState();
    _saveResult();
  }

  Future<void> _saveResult() async {
    try {
      final savedResult = await ref.read(saveCommunicationQuizResultProvider((
        quizType: 'communication',
        answers: widget.answers,
        result: widget.result,
      )).future);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_progressKey);

      if (mounted) {
        widget.onComplete(savedResult);
      }
    } catch (e) {
      if (mounted) {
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
    caption: AppLocalizations.of(context)!.quiz_loadingCommunication,
    semanticsLabel:
        AppLocalizations.of(context)!.quiz_loadingCommunicationSemantics,
  );
}
