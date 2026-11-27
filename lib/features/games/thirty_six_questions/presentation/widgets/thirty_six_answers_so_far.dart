import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// See answers so far: opens [chapter]'s answers in [sessionId] -- the
/// rounds already answered by each -- over the game.
///
/// The question uses it. The wait still has its own copy of the same push
/// (a private method of the waiting screen); it should move onto this.
void openThirtySixAnswersSoFar(
  BuildContext context, {
  required String sessionId,
  required int chapter,
}) {
  unawaited(
    context.pushNamed(
      'thirtySixChapterHistory',
      extra: (sessionId: sessionId, chapter: chapter),
    ),
  );
}
