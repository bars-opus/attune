// lib/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart
//
// "Could not save your result": the one dialog every quiz shows when its
// save fails (owner 2026-12-17: it named no reason, so it now shows the
// technical detail too, small and selectable, under the plain words).
import 'dart:io';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The technical detail of a failed save: the server's message and code, or
/// the error itself, cut to a few lines.
String quizSaveErrorDetail(AppLocalizations loc, Object error) {
  final detail = switch (error) {
    PostgrestException(:final message, :final code) =>
      code == null || code.isEmpty ? message : '$message ($code)',
    AuthException(:final message) => message,
    SocketException(:final message) => loc.quiz_saveFailedNoConnection(message),
    _ => error.toString().replaceFirst('Exception: ', ''),
  };
  return detail.length > 240 ? '${detail.substring(0, 240)}…' : detail;
}

/// Asks after a failed save. [onBack] leaves (the quiz keeps the answers on
/// the phone); [onRetry] saves again.
Future<void> showQuizSaveFailedDialog(
  BuildContext context, {
  required Object error,
  required VoidCallback onBack,
  required VoidCallback onRetry,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (dialogContext) {
    final theme = Theme.of(dialogContext);
    final loc = AppLocalizations.of(dialogContext)!;
    return AlertDialog(
      title: Text(loc.quiz_saveFailedTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loc.quiz_saveFailedBodyNow),
          const SizedBox(height: Spacing.md),
          SelectableText(
            loc.quiz_saveFailedDetails(quizSaveErrorDetail(loc, error)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            onBack();
          },
          child: Text(loc.quiz_back),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            onRetry();
          },
          child: Text(loc.quiz_tryAgain),
        ),
      ],
    );
  },
);
