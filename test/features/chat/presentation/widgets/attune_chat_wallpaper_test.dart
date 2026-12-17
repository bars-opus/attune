import 'dart:io';
import 'dart:typed_data';

import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:attune/features/chat/presentation/widgets/attune_chat_wallpaper.dart';
import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  test('wallpaper artwork is a dense transparent portrait asset', () {
    final bytes =
        File('assets/images/attune_chat_pattern_v2.png').readAsBytesSync();
    final tile = img.decodePng(bytes);

    expect(tile, isNotNull);
    expect(tile!.width, 1536);
    expect(tile.height, 2304);
    expect(tile.numChannels, 4);

    var visiblePixels = 0;
    for (final pixel in tile) {
      if (pixel.a > 8) visiblePixels++;
    }
    final inkDensity = visiblePixels / (tile.width * tile.height);
    expect(inkDensity, inInclusiveRange(0.03, 0.35));
  });

  testWidgets('light mode renders flat portrait artwork without an accent', (
    tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttuneChatWallpaper(
            scrollController: scrollController,
            child: const Text('Conversation content'),
          ),
        ),
      ),
    );

    expect(find.text('Conversation content'), findsOneWidget);
    final wallpaperWidget = find.byType(AttuneChatWallpaper);
    expect(
      find.descendant(
        of: wallpaperWidget,
        matching: find.byType(AnimatedBuilder),
      ),
      findsNothing,
    );
    // Light mode has only a flat background and the portrait pattern. Both are
    // decorative and the pattern cannot intercept conversation gestures.
    expect(
      find.descendant(
        of: wallpaperWidget,
        matching: find.byType(ExcludeSemantics),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: wallpaperWidget,
        matching: find.byType(IgnorePointer),
      ),
      findsOneWidget,
    );

    // Every wallpaper layer must use the same width-fitted composition. If a
    // dark-mode glow layer drifts from these settings it will visibly
    // misregister against the base pattern.
    final wallpapers =
        tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.image)
            .whereType<DecorationImage>()
            .where(
              (image) =>
                  image.image ==
                  const AssetImage('assets/images/attune_chat_pattern_v2.png'),
            )
            .toList();

    expect(
      wallpapers,
      hasLength(1),
      reason: 'the portrait artwork must be painted once',
    );
    for (final wallpaper in wallpapers) {
      expect(wallpaper.repeat, ImageRepeat.repeat);
      expect(wallpaper.alignment, Alignment.topCenter);
      expect(wallpaper.fit, BoxFit.none);
      expect(wallpaper.filterQuality, FilterQuality.high);
    }

    final canvas =
        tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: wallpaperWidget,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.gradient)
            .whereType<LinearGradient>()
            .toList();

    expect(canvas, isEmpty, reason: 'light mode must not paint a gradient');
    final background = find.descendant(
      of: wallpaperWidget,
      matching: find.byType(ColoredBox),
    );
    expect(background, findsOneWidget);
    expect(
      tester.widget<ColoredBox>(background).color,
      ChatColorScheme.light.background,
    );
  });

  // Dark mode's background is one plain colour (owner 2026-12-11): the
  // gradient is off; the pattern and no Opacity stay.
  testWidgets('dark mode: one plain background, the pattern, no glow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: const [ChatColorScheme.dark],
        ),
        home: const Scaffold(
          body: AttuneChatWallpaper(child: Text('Conversation content')),
        ),
      ),
    );

    final wallpaperWidget = find.byType(AttuneChatWallpaper);
    final wallpapers =
        tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: wallpaperWidget,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.image)
            .whereType<DecorationImage>()
            .where(
              (image) =>
                  image.image ==
                  const AssetImage('assets/images/attune_chat_pattern_v2.png'),
            )
            .toList();

    expect(wallpapers, hasLength(1));
    for (final wallpaper in wallpapers) {
      expect(wallpaper.repeat, ImageRepeat.repeat);
      expect(wallpaper.alignment, Alignment.topCenter);
      expect(wallpaper.fit, BoxFit.none);
      expect(wallpaper.filterQuality, FilterQuality.high);
    }

    final canvas =
        tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: wallpaperWidget,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.gradient)
            .whereType<LinearGradient>()
            .toList();

    expect(canvas, isEmpty, reason: 'dark mode paints no gradient');
    final background = find.descendant(
      of: wallpaperWidget,
      matching: find.byType(ColoredBox),
    );
    expect(background, findsOneWidget);
    expect(
      tester.widget<ColoredBox>(background).color,
      ChatColorScheme.dark.background,
    );
    expect(
      find.descendant(of: wallpaperWidget, matching: find.byType(Opacity)),
      findsNothing,
      reason: 'a full-screen Opacity forces a saveLayer every frame',
    );
  });

  // Owner 2026-12-11: no dark gradient, so nothing follows the scroll.
  testWidgets('dark: scrolling never rebuilds the plain wallpaper', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          brightness: Brightness.dark,
          extensions: const [ChatColorScheme.dark],
        ),
        home: Scaffold(
          body: AttuneChatWallpaper(
            scrollController: controller,
            child: ListView(
              controller: controller,
              children: const [SizedBox(height: 20000)],
            ),
          ),
        ),
      ),
    );
    final rebuilt = <Widget>[];
    debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element.widget);
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    for (final offset in [620.0, 5000.0, 6000.0]) {
      controller.jumpTo(offset);
      await tester.pump();
    }
    expect(rebuilt.whereType<AttuneChatWallpaper>(), isEmpty);
    expect(
      tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(AttuneChatWallpaper),
          matching: find.byType(ColoredBox),
        ),
      ).color,
      ChatColorScheme.dark.background,
    );
  });

  // The "Show pattern" setting off (owner 2026-12-09): the same background,
  // no drawings, in light and in dark.
  for (final brightness in Brightness.values) {
    testWidgets('pattern off: plain background, no artwork ($brightness)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(
            body: AttuneChatWallpaper(
              showPattern: false,
              child: Text('Conversation content'),
            ),
          ),
        ),
      );
      expect(find.text('Conversation content'), findsOneWidget);
      final artwork = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((widget) => widget.decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.image != null);
      expect(artwork, isEmpty);
    });
  }

  // Seasonal chat patterns (owner 2026-12-09): a day pattern replaces the
  // standard tile; it never draws both.
  testWidgets('a day pattern paints its own tile, not the standard one', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttuneChatWallpaper(
            patternAsset: ChatPatternKey.anniversary.asset,
            child: const Text('Conversation content'),
          ),
        ),
      ),
    );
    final images =
        tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.image?.image)
            .whereType<AssetImage>()
            .map((image) => image.assetName)
            .toList();
    expect(images, [ChatPatternKey.anniversary.asset]);
  });

  // A day pattern arriving while the chat is open: the old tile stays until
  // the new one is ready, so the background never goes blank between them.
  testWidgets('a new pattern swaps in only once it has loaded', (tester) async {
    List<String> painted() =>
        tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((widget) => widget.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.image?.image)
            .whereType<AssetImage>()
            .map((image) => image.assetName)
            .toList();
    Widget app(String asset) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AttuneChatWallpaper(
          patternAsset: asset,
          child: const Text('Conversation content'),
        ),
      ),
    );
    await tester.pumpWidget(app(ChatPatternKey.standard.asset));
    await tester.pumpWidget(app(ChatPatternKey.anniversary.asset));
    expect(painted(), [ChatPatternKey.standard.asset]);
    // The decode is real work: wait for it (up to 3 s on a busy machine).
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (painted().first != ChatPatternKey.standard.asset) break;
    }
    expect(painted(), [ChatPatternKey.anniversary.asset]);
  });

  // Your own photo (owner 2026-12-10): the photo, a dim layer over it, no
  // pattern; darker in dark mode so bubbles stay readable.
  final pixel = MemoryImage(
    Uint8List.fromList(img.encodePng(img.Image(width: 1, height: 1))),
  );
  double dimOf(WidgetTester tester) =>
      tester
          .widget<ColoredBox>(find.byKey(const ValueKey('chat-background-dim')))
          .color
          .a;

  testWidgets('a photo replaces the pattern, under a dim layer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttuneChatWallpaper(
            photo: pixel,
            photoDim: 0.4,
            child: const Text('Conversation content'),
          ),
        ),
      ),
    );
    expect(find.text('Conversation content'), findsOneWidget);
    final photo = tester.widget<Image>(
      find.byKey(const ValueKey('chat-background-photo')),
    );
    expect(photo.image, pixel);
    expect(photo.fit, BoxFit.cover);
    expect(dimOf(tester), closeTo(0.4, 0.01));
    final tiles = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((widget) => widget.decoration)
        .whereType<BoxDecoration>()
        .where((decoration) => decoration.image != null);
    expect(tiles, isEmpty);
  });

  testWidgets('dark mode dims the photo more', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: Brightness.dark),
        home: Scaffold(
          body: AttuneChatWallpaper(
            photo: pixel,
            photoDim: 0.4,
            child: const SizedBox(),
          ),
        ),
      ),
    );
    expect(dimOf(tester), greaterThan(0.4));
  });

  testWidgets('a photo that fails to load leaves the plain background', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttuneChatWallpaper(
            photo: FileImage(File('/nowhere/gone.jpg')),
            child: const Text('Conversation content'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Conversation content'), findsOneWidget);
  });

  // The pattern over your photo (owner 2026-12-10): above the dim layer, a
  // soft white whose strength follows the dim.
  ColorFilter photoPatternFilter(WidgetTester tester) =>
      tester
          .widget<ColorFiltered>(
            find.byKey(const ValueKey('chat-background-pattern')),
          )
          .colorFilter;

  Future<void> pumpPhoto(
    WidgetTester tester, {
    required double dim,
    bool pattern = true,
    double opacity = 0.2,
    String? asset,
  }) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AttuneChatWallpaper(
          photo: pixel,
          photoDim: dim,
          photoPattern: pattern,
          photoPatternOpacity: opacity,
          patternAsset: asset ?? AttuneChatWallpaper.standardPatternAsset,
          child: const SizedBox(),
        ),
      ),
    ),
  );

  testWidgets('no pattern over the photo unless turned on', (tester) async {
    await pumpPhoto(tester, dim: 0.4, pattern: false);
    expect(find.byKey(const ValueKey('chat-background-pattern')), findsNothing);
  });

  testWidgets('the pattern sits above the dim, white once dimmed', (
    tester,
  ) async {
    await pumpPhoto(tester, dim: 0.4, opacity: 0.2);
    final pattern = find.byKey(const ValueKey('chat-background-pattern'));
    expect(pattern, findsOneWidget);
    // Painted in tree order: the dim layer first, the pattern over it.
    final order = find.byWidgetPredicate((_) => true).evaluate().toList();
    final dim = find.byKey(const ValueKey('chat-background-dim')).evaluate();
    expect(
      order.indexOf(dim.single),
      lessThan(order.indexOf(pattern.evaluate().single)),
    );
    expect(
      photoPatternFilter(tester),
      ColorFilter.mode(
        Colors.white.withValues(alpha: 0.2),
        BlendMode.srcIn,
      ),
    );
  });

  // Owner 2026-12-10: over a bright (barely dimmed) photo a white pattern
  // disappears, so it turns dark.
  testWidgets('low dim: the pattern turns dark so it shows', (tester) async {
    await pumpPhoto(tester, dim: 0.1, opacity: 0.2);
    expect(
      photoPatternFilter(tester),
      ColorFilter.mode(
        Colors.black.withValues(alpha: 0.2),
        BlendMode.srcIn,
      ),
    );
  });

  testWidgets('the pattern strength is yours', (tester) async {
    await pumpPhoto(tester, dim: 0.5, opacity: 0.4);
    expect(
      photoPatternFilter(tester),
      ColorFilter.mode(
        Colors.white.withValues(alpha: 0.4),
        BlendMode.srcIn,
      ),
    );
  });

  testWidgets('a day pattern shows over the photo too', (tester) async {
    await pumpPhoto(tester, dim: 0.4, asset: ChatPatternKey.anniversary.asset);
    await tester.pumpAndSettle();
    final images = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((widget) => widget.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.image?.image)
        .whereType<AssetImage>()
        .map((image) => image.assetName);
    expect(images, contains(ChatPatternKey.anniversary.asset));
  });
}
