// lib/features/quiz/presentation/quiz_result_route.dart
//
// Owner 2026-12-17: just after a quiz, its result fades in over the
// analysing screen (same backdrop), then its card and bars play. Opened
// any other time, it's a usual page.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The page for a quiz result route; [reveal] is the `reveal=1` the quizzes
/// send ([quizRevealParams]). [name] must be the route's name: the result
/// screens' Close pops the quiz flow by route name.
Page<void> quizResultPage({
  required LocalKey key,
  required String? name,
  required bool reveal,
  required Widget child,
}) {
  if (!reveal) return MaterialPage<void>(key: key, name: name, child: child);
  return CustomTransitionPage<void>(
    key: key,
    name: name,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    child: child,
    transitionsBuilder:
        (context, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
  );
}
