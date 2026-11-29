// Review 2026-11-28: sign-up and Welcome replace each other (`go`), so
// nothing lies under a page as it hands over. Its words step aside, but
// its background must stay, or the screen goes black between the two.
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Transition =
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget);

void main() {
  for (final (name, transition) in <(String, _Transition)>[
    ('sign-up', SignUpFlow.transition),
    ('Welcome', WelcomeScreen.transition),
  ]) {
    testWidgets('$name covered: its words go, its background stays', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder:
                (context) => transition(
                  context,
                  const AlwaysStoppedAnimation(1),
                  const AlwaysStoppedAnimation(0.5),
                  const SizedBox(key: Key('page')),
                ),
          ),
        ),
      );
      final background =
          Theme.of(
            tester.element(find.byKey(const Key('page'))),
          ).scaffoldBackgroundColor;
      // The words have gone by now...
      final fades = tester.widgetList<FadeTransition>(
        find.ancestor(
          of: find.byKey(const Key('page')),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fades.map((f) => f.opacity.value), contains(0));
      // ...over a background that is still fully there.
      final base = find.ancestor(
        of: find.byKey(const Key('page')),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == background,
        ),
      );
      expect(base, findsOneWidget);
      expect(
        find.descendant(
          of: base,
          matching: find.byWidgetPredicate(
            (w) => w is FadeTransition && w.opacity.value == 0,
          ),
        ),
        findsOneWidget,
      );
    });
  }
}
