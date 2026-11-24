import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// No overflow; each of [pinned] whole on screen, in order, its words inside it;
/// [lead] on screen with at least 24 px of it above the first pinned control.
///
/// Run after the screen is pumped and settled on [surface]. A scroll view
/// hides vertical overflow from takeException, so the rects are asserted.
///
/// [pinned] may be empty: a screen with nothing pinned under it (a card to
/// tap, a partner's turn to watch) still has to show its [lead], which is
/// then held 24 px above the bottom of the screen.
void expectFits(
  WidgetTester tester, {
  required Size surface,
  required List<Finder> pinned,
  required Finder lead,
}) {
  expect(tester.takeException(), isNull);
  final screen = Offset.zero & surface;

  // The pinned controls: each whole on screen, its words inside it, in
  // order from top to bottom.
  var pinnedTop = surface.height;
  double? above;
  for (final finder in pinned) {
    expect(finder, findsOneWidget);
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(screen.left));
    expect(rect.top, greaterThanOrEqualTo(screen.top));
    expect(rect.right, lessThanOrEqualTo(screen.right));
    expect(rect.bottom, lessThanOrEqualTo(screen.bottom));
    if (above != null) {
      expect(rect.top, greaterThanOrEqualTo(above));
    }
    above = rect.bottom;
    if (rect.top < pinnedTop) pinnedTop = rect.top;
    final words = find.descendant(of: finder, matching: find.byType(RichText));
    for (final element in words.evaluate()) {
      final word = tester.getRect(find.byElementPredicate((e) => e == element));
      expect(
        rect.inflate(0.5).contains(word.topLeft) &&
            rect.inflate(0.5).contains(word.bottomRight),
        isTrue,
        reason: 'a label is cut off',
      );
    }
  }

  // The screen's own content shows above them: the first thing of its own
  // starts on screen and some of it is in view before the pinned controls
  // begin.
  expect(lead, findsWidgets);
  final leadRect = tester.getRect(lead.first);
  expect(leadRect.bottom, greaterThan(0));
  expect(leadRect.top, lessThan(pinnedTop - 24));
  expect(leadRect.left, greaterThanOrEqualTo(0));
  expect(leadRect.right, lessThanOrEqualTo(surface.width));
}
