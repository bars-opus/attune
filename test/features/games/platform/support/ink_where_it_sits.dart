import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_support.dart';

/// The backdrop's colour at [y] on a screen [height] tall: [theme]'s colour
/// at the top, fading to the ground a little past halfway.
Color gameBackdropAt(GameTheme theme, double y, double height) {
  final gradient = theme.backdrop;
  final t = (y / height).clamp(0.0, 1.0);
  final stops = gradient.stops!;
  for (var i = 1; i < stops.length; i++) {
    if (t <= stops[i]) {
      final local = (t - stops[i - 1]) / (stops[i] - stops[i - 1]);
      return Color.lerp(gradient.colors[i - 1], gradient.colors[i], local)!;
    }
  }
  return gradient.colors.last;
}

/// Every word in a screen's body, and how well each can be read on what
/// it is drawn on, for a game in [theme].
///
/// A game's lists and forms put most of their words on dark panels, chips
/// and fields, where a widget that forgot the game is dark would draw the
/// app's dark ink: so each word here is judged against the surface under
/// it -- its nearest filled box or Material, laid over whatever is under
/// that, down to the backdrop at the top of its line. A white button or
/// tile face is a surface like any other.
///
/// [needed] is the WCAG bar for the text's size. Straight on the backdrop
/// it is lowered to what white reaches at that spot: just under the header
/// the game's colour can be light enough that nothing reaches 4.5:1, and
/// there white, the most readable ink, is what a screen can do.
List<({String text, double contrast, double needed})> inkWhereItSits(
  WidgetTester tester, {
  required GameTheme theme,
}) {
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final found = <({String text, double contrast, double needed})>[];
  final body = find.byType(GameContentWidth);
  final texts = find.descendant(of: body, matching: find.byType(RichText));
  for (final element in texts.evaluate()) {
    // The fills under the text, nearest first, down to the first opaque one.
    final fills = <Color>[];
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is GameContentWidth) return false;
      Color? fill;
      if (widget is DecoratedBox) {
        final decoration = widget.decoration;
        if (decoration is BoxDecoration) fill = decoration.color;
        if (decoration is ShapeDecoration) fill = decoration.color;
      } else if (widget is Material &&
          widget.type != MaterialType.transparency) {
        fill = widget.color;
      }
      if (fill != null && fill.a > 0) {
        fills.add(fill);
        if (fill.a >= 1) return false;
      }
      return true;
    });

    final rich = element.widget as RichText;
    final text = rich.text.toPlainText();
    if (text.trim().isEmpty) continue;
    final isIcon = text.runes.every(
      (rune) => (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
    );
    if (isIcon) continue;

    final rect = tester.getRect(find.byElementPredicate((e) => e == element));
    // The lighter end of the line's height is the harder one to read on.
    final backdrop = gameBackdropAt(theme, rect.top, height);
    var surface = backdrop;
    for (final fill in fills.reversed) {
      surface = Color.alphaBlend(fill, surface);
    }

    final style = rich.text.style;
    final ink = style?.color ?? const Color(0xFF000000);
    final seen = contrast(Color.alphaBlend(ink, surface), surface);
    final size = style?.fontSize ?? 14;
    final bold = (style?.fontWeight?.value ?? 400) >= 700;
    final large = size >= 24 || (size >= 18.66 && bold);
    final bar = large ? 3.0 : 4.5;
    final best = contrast(GameTheme.onGround, backdrop);
    found.add((
      text: text,
      contrast: seen,
      needed: fills.isEmpty && best < bar ? best : bar,
    ));
  }
  return found;
}

/// The open dialog is in the game's dark theme, and its [texts] can be
/// read on it: the surface is dark (a dialog that forgot the game, in a
/// light app, is light and readable in its own way), and each text is in
/// the dialog and reaches 4.5:1 on it.
void expectDialogReadable(WidgetTester tester, List<String> texts) {
  final dialog = find.byType(Dialog);
  expect(dialog, findsOneWidget);
  final surface =
      tester
          .widgetList<Material>(
            find.descendant(of: dialog, matching: find.byType(Material)),
          )
          .firstWhere(
            (material) =>
                material.type != MaterialType.transparency &&
                material.color != null &&
                material.color!.a > 0,
          )
          .color!;
  expect(
    surface.computeLuminance(),
    lessThan(0.05),
    reason: 'the dialog is drawn in the game\'s dark theme',
  );
  expect(texts, isNotEmpty);
  for (final text in texts) {
    final words = find.descendant(
      of: find.descendant(of: dialog, matching: find.text(text)),
      matching: find.byType(RichText),
    );
    expect(words, findsOneWidget, reason: text);
    final ink =
        tester.widget<RichText>(words).text.style?.color ??
        const Color(0xFF000000);
    expect(
      contrast(Color.alphaBlend(ink, surface), surface),
      greaterThanOrEqualTo(4.5),
      reason: '"$text" on the dialog',
    );
  }
}
