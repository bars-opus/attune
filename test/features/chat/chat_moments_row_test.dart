import 'package:attune/features/chat/presentation/widgets/chat_moments_row.dart';
import 'package:attune/features/chat/presentation/widgets/chat_quick_actions_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Future<void> _pump(
  WidgetTester t,
  List<ChatMoment> moments, {
  bool closing = false,
  VoidCallback? onDismiss,
  ThemeData? theme,
}) async {
  await t.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme,
      home: Scaffold(
        body: ChatQuickActionsOverlay(
          moments: moments,
          closing: closing,
          onDismiss: onDismiss ?? () {},
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

ChatMoment _moment(String id, String title, {VoidCallback? onTap}) =>
    ChatMoment(
      id: id,
      title: title,
      subtitle: 'A line about $title',
      icon: Icons.favorite,
      onTap: onTap ?? () {},
    );

void main() {
  testWidgets('each moment is a pill that runs its action', (t) async {
    final taps = <String>[];
    await _pump(t, [
      _moment('win', 'Share a win', onTap: () => taps.add('win')),
      _moment('hard_moment', 'In a hard moment', onTap: () => taps.add('hard')),
    ]);
    expect(find.text('Share a win'), findsOneWidget);
    expect(find.text('A line about Share a win'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('chat-moment-hard_moment')));
    expect(taps, ['hard']);
  });

  testWidgets('pills are stadium shaped, at least 74 tall', (t) async {
    await _pump(t, [_moment('win', 'Share a win')]);
    final pill = find.byType(ChatMomentPill);
    expect(t.getSize(pill).height, greaterThanOrEqualTo(74));
    final material = t.widget<Material>(
      find.descendant(of: pill, matching: find.byType(Material)).first,
    );
    expect(material.shape, isA<StadiumBorder>());
  });

  testWidgets('light pills in light mode, dark glass in dark mode', (t) async {
    Color fill() =>
        t
            .widget<Material>(
              find
                  .descendant(
                    of: find.byType(ChatMomentPill),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .color!;
    await _pump(t, [_moment('win', 'Share a win')]);
    expect(fill().computeLuminance(), greaterThan(0.5));
    await _pump(t, [
      _moment('win', 'Share a win'),
    ], theme: ThemeData(brightness: Brightness.dark));
    expect(fill().computeLuminance(), lessThan(0.1));
  });

  testWidgets('the backdrop and the close circle both dismiss', (t) async {
    var dismissed = 0;
    await _pump(t, [
      _moment('win', 'Share a win'),
    ], onDismiss: () => dismissed++);
    await t.tap(find.byTooltip('Close quick actions'));
    await t.tapAt(const Offset(10, 10));
    expect(dismissed, 2);
  });

  testWidgets('a screen reader hears each one as a button', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, [_moment('noticed', 'I noticed…')]);
    expect(
      t.getSemantics(find.byKey(const ValueKey('chat-moment-noticed'))),
      matchesSemantics(
        label: 'I noticed…',
        hint: 'A line about I noticed…',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('large text on a small phone: scrolls, never overflows', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatQuickActionsOverlay(
              moments: [
                for (final id in ['a', 'b', 'c', 'd', 'e'])
                  _moment(id, 'Ask for support'),
              ],
              closing: false,
              onDismiss: () {},
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'the first pill grows out of the heart, the rest grow as they cascade',
    (t) async {
      final heart = GlobalKey();
      Widget app({required bool closing}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                top: 40,
                right: 16,
                child: SizedBox(key: heart, width: 44, height: 44),
              ),
              Positioned.fill(
                child: ChatQuickActionsOverlay(
                  moments: [
                    _moment('win', 'Share a win'),
                    _moment('support', 'Ask for support'),
                  ],
                  closing: closing,
                  onDismiss: () {},
                  originKey: heart,
                ),
              ),
            ],
          ),
        ),
      );
      const heartRect = Rect.fromLTWH(800 - 16 - 44, 40, 44, 44);
      final first = find.byType(ChatMomentPill).first;
      final second = find.byType(ChatMomentPill).last;
      // The glass drawn for the first pill: its rounded shape, in global
      // coordinates.
      Rect? glass() {
        Rect? found;
        final box = t.renderObject<RenderBox>(first).parent! as RenderBox;
        final origin = box.localToGlobal(Offset.zero);
        expect(
          box,
          paints..something((method, args) {
            if (method != #drawRRect) return false;
            found = (args[0] as RRect).outerRect;
            return true;
          }),
        );
        // Painted at the box's paint offset; the box sits at its origin.
        return found?.shift(origin - box.localToGlobal(Offset.zero));
      }

      await t.pumpWidget(app(closing: false));
      // First frame: the shape is the heart, words not yet there.
      final start = glass()!;
      expect(start.size, heartRect.size);
      // The second pill is already in its own place, as before.
      expect(
        (t.getCenter(second) - heartRect.center).distance,
        greaterThan(150),
      );

      // A beat later the second pill is growing too, from a glass circle in
      // its own place: its shape is the pill's height but still narrow.
      await t.pump(const Duration(milliseconds: 60));
      RRect? secondGlass;
      expect(
        t.renderObject<RenderBox>(second).parent,
        paints..something((method, args) {
          if (method != #drawRRect) return false;
          secondGlass = args[0] as RRect;
          return true;
        }),
      );
      final pillSize = t.getSize(second);
      expect(secondGlass!.height, closeTo(pillSize.height, 1));
      expect(secondGlass!.width, lessThan(pillSize.width * 0.6));

      await t.pumpAndSettle();
      expect(
        t.renderObject<RenderBox>(second).parent,
        isNot(paints..something((method, _) => method == #drawRRect)),
      );
      // Arrived: no extra glass, just the pill itself.
      final box = t.renderObject<RenderBox>(first).parent! as RenderBox;
      expect(
        box,
        isNot(
          paints..rrect(
            rrect: RRect.fromRectAndRadius(
              Offset.zero & const Size(44, 44),
              const Radius.circular(22),
            ),
          ),
        ),
      );
      expect(t.getSize(first).height, greaterThanOrEqualTo(74));

      await t.pumpWidget(app(closing: true));
      await t.pump(
        ChatQuickActionsOverlay.closeDuration - const Duration(milliseconds: 5),
      );
      // Nearly closed: shrunk back to about the heart.
      expect(glass()!.width, lessThan(80));
      await t.pumpAndSettle();
    },
  );
}
