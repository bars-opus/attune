// lib/features/quiz/presentation/widgets/confirm_retake.dart
//
// Owner 2026-12-17: Retake asks first, so a stray tap never starts a quiz
// over. Shared by the attachment, conflict and communication results.
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// True when the person chose to retake; any other way out is a no.
Future<bool> confirmRetake(BuildContext context) {
  final loc = AppLocalizations.of(context)!;
  return ConfirmationDialog.show(
    context: context,
    type: ConfirmationType.info,
    title: loc.quiz_retakeConfirmTitle,
    message: loc.quiz_retakeConfirmBody,
    confirmText: loc.stories_retake,
    cancelText: loc.quiz_retakeConfirmKeep,
  );
}
