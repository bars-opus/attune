import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The routes See answers so far is open over, until it is closed: a second
/// tap from the same screen while it is up pushes nothing.
final Expando<bool> _openOver = Expando('36 Questions answers so far open');

/// See answers so far: opens [chapter]'s answers in [sessionId] -- the
/// rounds already answered by each -- over the game.
///
/// The question and the wait both open it through this. A second tap while
/// the answers are still up (two quick taps) pushes nothing; once they are
/// closed, it opens them again.
void openThirtySixAnswersSoFar(
  BuildContext context, {
  required String sessionId,
  required int chapter,
}) {
  final route = ModalRoute.of(context);
  if (route != null) {
    if (_openOver[route] == true) return;
    _openOver[route] = true;
  }
  final pushed = context.pushNamed(
    'thirtySixChapterHistory',
    extra: (sessionId: sessionId, chapter: chapter),
  );
  unawaited(
    pushed.whenComplete(() {
      if (route != null) _openOver[route] = null;
    }),
  );
}
