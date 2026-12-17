// lib/features/quiz/presentation/widgets/confirm_retake.dart
//
// Owner 2026-12-17: Retake asks first, so a stray tap never starts a quiz
// over. Shared by the attachment, conflict and communication results.
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:flutter/widgets.dart';

/// True when the person chose to retake; any other way out is a no.
Future<bool> confirmRetake(BuildContext context) => ConfirmationDialog.show(
  context: context,
  type: ConfirmationType.info,
  title: 'Retake the quiz?',
  message:
      'Your new answers will replace this result. Until you finish, '
      'this result stays as it is.',
  confirmText: 'Retake',
  cancelText: 'Keep this result',
);
