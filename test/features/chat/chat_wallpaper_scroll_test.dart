import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Final wave M-8: the wallpaper follows the list's scroll only where it
/// paints a gradient. Since owner 2026-12-11 neither light nor dark does.
void main() {
  Widget app(
    Brightness brightness,
    ScrollController controller, {
    required bool attached,
  }) {
    final base =
        brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: base.copyWith(
        extensions: [
          // The two-colour start palette: the neutral dark in use is flat
          // (accent = background), so its gradient could not show a move.
          brightness == Brightness.dark
              ? ChatColorScheme.startDark
              : ChatColorScheme.light,
        ],
      ),
      home: AttuneChatWallpaper(
        scrollController: attached ? controller : null,
        child: ListView(
          controller: controller,
          children: const [SizedBox(height: 5000)],
        ),
      ),
    );
  }

  testWidgets('light: scrolling never rebuilds the wallpaper', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(Brightness.light, controller, attached: true));
    final stack = tester.widget<Stack>(
      find
          .descendant(
            of: find.byType(AttuneChatWallpaper),
            matching: find.byType(Stack),
          )
          .first,
    );
    for (var offset = 0.0; offset <= 620; offset += 31) {
      controller.jumpTo(offset);
      await tester.pump();
    }
    expect(
      identical(
        tester.widget<Stack>(
          find
              .descendant(
                of: find.byType(AttuneChatWallpaper),
                matching: find.byType(Stack),
              )
              .first,
        ),
        stack,
      ),
      isTrue,
    );
  });

  // Owner 2026-12-11: dark mode's background is one plain colour, so it
  // follows no scroll either, attached or not.
  testWidgets('dark: a plain background; scrolling never rebuilds it', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(Brightness.dark, controller, attached: false));
    controller.jumpTo(620);
    await tester.pump();
    await tester.pumpWidget(app(Brightness.dark, controller, attached: true));
    Finder gradients() => find.descendant(
      of: find.byType(AttuneChatWallpaper),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient != null,
      ),
    );
    expect(gradients(), findsNothing);
    final rebuilt = <Widget>[];
    debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element.widget);
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    for (var offset = 0.0; offset <= 620; offset += 31) {
      controller.jumpTo(offset);
      await tester.pump();
    }
    expect(rebuilt.whereType<AttuneChatWallpaper>(), isEmpty);
    expect(gradients(), findsNothing);
  });
}
