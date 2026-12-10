import 'package:attune/core/widgets/focused_action_menu.dart';
import 'package:attune/core/ui/glass/liquid_grow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dismissing the menu does not restore composer focus', (
    tester,
  ) async {
    final composerFocus = FocusNode();
    bool? focusedImmediatelyAfterOpening;
    addTearDown(composerFocus.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TextField(focusNode: composerFocus),
              Builder(
                builder:
                    (context) => GestureDetector(
                      onLongPress: () {
                        showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        );
                        focusedImmediatelyAfterOpening = composerFocus.hasFocus;
                      },
                      child: const SizedBox(
                        width: 200,
                        height: 60,
                        child: Text('message bubble'),
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(composerFocus.hasFocus, isTrue);

    await tester.longPress(find.text('message bubble'));
    await tester.pumpAndSettle();
    expect(focusedImmediatelyAfterOpening, isFalse);
    await tester.tapAt(const Offset(390, 700));
    await tester.pumpAndSettle();

    expect(composerFocus.hasFocus, isFalse);
  });

  testWidgets(
    'opens the overlay showing the anchor snapshot and the given actions',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      expect(find.text('bubble snapshot'), findsOneWidget);
      expect(find.text('Action A'), findsOneWidget);
    },
  );

  testWidgets('tapping the scrim dismisses without firing any action', (
    tester,
  ) async {
    var fired = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: [
                          ListTile(
                            title: const Text('Action A'),
                            onTap: () => fired = true,
                          ),
                        ],
                        quickReactions: const [],
                        onReact: (_) {},
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    // Tap far outside both the snapshot and the action list — a corner of
    // the screen the scrim covers but the anchored content does not.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(fired, isFalse);
    expect(find.text('Action A'), findsNothing);
  });

  testWidgets(
    'tapping an action that pops its own route fires onTap and closes the overlay',
    (tester) async {
      // Contract: each action item is responsible for popping its own route
      // on tap, same as message_actions_sheet.dart's real ListTiles already
      // do — the menu wrapper deliberately swallows taps that land on it
      // (see _FocusedActionMenuOverlay's menu-level GestureDetector) so an
      // action's own tap never falls through to the scrim's dismiss handler
      // and double-fires. An action that does NOT pop itself is expected to
      // leave the overlay open — that's this test's contrast case, not a bug
      // in the overlay.
      var fired = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            Builder(
                              builder:
                                  (actionContext) => ListTile(
                                    title: const Text('Action A'),
                                    onTap: () {
                                      Navigator.of(actionContext).pop();
                                      fired = true;
                                    },
                                  ),
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Action A'));
      await tester.pumpAndSettle();

      expect(fired, isTrue);
      expect(find.text('Action A'), findsNothing);
    },
  );

  testWidgets('menu flips above the bubble when there is no room below', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        // Anchored near the very bottom of an 800-tall viewport —
                        // no room below for a multi-item action list.
                        anchorRect: const Rect.fromLTWH(20, 760, 200, 30),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: [
                          ListTile(title: const Text('Action A'), onTap: () {}),
                          ListTile(title: const Text('Action B'), onTap: () {}),
                          ListTile(title: const Text('Action C'), onTap: () {}),
                        ],
                        quickReactions: const [],
                        onReact: (_) {},
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    final actionATop = tester.getTopLeft(find.text('Action A')).dy;
    final anchorTop = 760.0;
    // Flipped-above means the action list's top sits above the anchor's
    // own top, not below its bottom.
    expect(actionATop, lessThan(anchorTop));
  });

  testWidgets(
    'bubble, reaction row, and actions keep the same gap above and below',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<List<Rect>> openAt(double anchorTop) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => ElevatedButton(
                      onPressed:
                          () => showFocusedActionMenu(
                            context: context,
                            anchorRect: Rect.fromLTWH(20, anchorTop, 200, 60),
                            anchorSnapshot: const ColoredBox(
                              key: ValueKey('focused-anchor'),
                              color: Colors.blue,
                            ),
                            actions: [
                              ListTile(
                                title: const Text('Action A'),
                                onTap: () {},
                              ),
                            ],
                            quickReactions: const [
                              ReactionQuickOption(emoji: '❤️'),
                            ],
                            onReact: (_) {},
                            onOpenFullPicker: () {},
                          ),
                      child: const Text('trigger'),
                    ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('trigger'));
        await tester.pumpAndSettle();
        return [
          tester.getRect(find.byKey(const ValueKey('focused-anchor'))),
          tester.getRect(find.byKey(const ValueKey('focused-reaction-row'))),
          tester.getRect(find.byKey(const ValueKey('focused-action-menu'))),
        ];
      }

      final below = await openAt(100);
      expect(below[1].top - below[0].bottom, closeTo(8, 0.01));
      expect(below[2].top - below[1].bottom, closeTo(8, 0.01));

      await tester.tapAt(const Offset(390, 10));
      await tester.pumpAndSettle();

      final above = await openAt(650);
      expect(above[2].top - above[1].bottom, closeTo(8, 0.01));
      expect(above[0].top - above[2].bottom, closeTo(8, 0.01));
    },
  );

  testWidgets(
    'right alignment pins differently sized surfaces to the anchor trailing edge',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const anchorRect = Rect.fromLTWH(150, 100, 200, 60);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: anchorRect,
                          anchorSnapshot: const ColoredBox(color: Colors.blue),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                          ],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                          horizontalAlignment:
                              FocusedActionMenuHorizontalAlignment.right,
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      final reactionRect = tester.getRect(
        find.byKey(const ValueKey('focused-reaction-row')),
      );
      final actionsRect = tester.getRect(
        find.byKey(const ValueKey('focused-action-menu')),
      );
      expect(reactionRect.width, isNot(actionsRect.width));
      expect(reactionRect.right, closeTo(anchorRect.right, 0.01));
      expect(actionsRect.right, closeTo(anchorRect.right, 0.01));
    },
  );

  testWidgets(
    'the bubble scale animates mid-transition, not just at rest and settled',
    (tester) async {
      // Regression guard: showGeneralDialog's pageBuilder runs once per
      // route, not once per animation frame — a widget that reads
      // animation.value directly in a plain build() method (rather than
      // inside an AnimatedBuilder or similar) would silently freeze at
      // whatever value animation.value happened to be on that single
      // build, with every other test in this file (which all use
      // pumpAndSettle and only assert the FINAL state) unable to tell the
      // difference. Pumping a partial frame is the only way to prove the
      // animated properties actually move during the transition, not just
      // that they land on the right value once it's over.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      // First pump starts the route transition; a second pump partway
      // through the 220ms duration samples an in-flight frame.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));

      final transform = tester.widget<Transform>(
        find
            .ancestor(
              of: find.text('bubble snapshot'),
              matching: find.byType(Transform),
            )
            .first,
      );
      // storage[0] is the X-scale component of the transform matrix — 1.0
      // at rest, moving toward 1.05 as the transition progresses. Anything
      // greater than 1.0 here proves the animation is genuinely ticking,
      // not frozen at its initial (pre-animation) value.
      expect(transform.transform.storage[0], greaterThan(1.0));

      // Let the transition finish so the test doesn't leave a pending
      // timer/animation behind.
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'the action rows move into place as they appear, not just fade',
    (tester) async {
      // Regression guard: a plain FadeTransition with no accompanying scale
      // reads as flat/barely-there on a real device, especially next to the
      // more prominent blur+bubble-scale happening at the same time. This
      // asserts the menu's own AnimatedScaleFade genuinely animates its
      // scale mid-transition (same "not just at rest and settled" discipline
      // as the bubble-scale test above) — a value that never changes would
      // stay frozen at its rest scale the whole time.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pump();
      // Sample early in the tighter 360ms spring before it settles.
      await tester.pump(const Duration(milliseconds: 40));

      final menuTransform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byKey(const ValueKey('focused-action-menu')),
              matching: find.byType(Transform),
            )
            .first,
      );
      // Each pill travels a little into place (owner 2026-12-10, as the
      // attach menu's rows): off its rest position mid-flight.
      expect(menuTransform.transform.storage[13], isNot(0.0));

      await tester.pumpAndSettle();

      final settledTransform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byKey(const ValueKey('focused-action-menu')),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(settledTransform.transform.storage[13], closeTo(0.0, 0.001));
    },
  );

  testWidgets(
    'the anchor snapshot inherits normal text styling, not the no-Material debug fallback',
    (tester) async {
      // Regression guard: a Text with no Material ancestor falls back to
      // Flutter's debug-only style (fontFamily: 'monospace', fontSize: 48)
      // — tall enough to overflow a realistically-sized bubble rect. This
      // bug shipped undetected in this file's other four tests because none
      // of them asserted on the snapshot's rendered style, only its
      // presence (findsOneWidget) — and the hardcoded 60px-tall anchorRect
      // used elsewhere in this file happened to be generous enough to hide
      // the overflow. This test uses a REALISTIC bubble height (20px, a
      // single line of normal body text) specifically so the debug
      // fallback's 48px would overflow it if the Material wrapper regressed.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 20),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      // No overflow exception — the debug fallback's 48px text would
      // overflow this 20px-tall rect and throw during layout.
      expect(tester.takeException(), isNull);

      final textWidget = tester.widget<Text>(find.text('bubble snapshot'));
      final resolvedStyle = DefaultTextStyle.of(
        tester.element(find.text('bubble snapshot')),
      ).style.merge(textWidget.style);

      // The debug fallback is specifically 48.0/monospace — anything
      // meaningfully smaller and non-monospace proves real DefaultTextStyle
      // inheritance is active, not the no-Material fallback.
      expect(resolvedStyle.fontFamily, isNot('monospace'));
      expect(resolvedStyle.fontSize ?? 14, lessThan(30));
    },
  );

  testWidgets(
    'the menu stays within the screen width when the bubble sits near the right edge',
    (tester) async {
      // Regression guard: Positioned(left: anchorRect.left, ...) with no
      // clamping, combined with the menu's fixed 184px width, rendered up to
      // 38px off the right edge of a realistic 390-wide phone for a
      // short own-message bubble — the single most common message shape.
      // This anchorRect approximates that case: a short bubble's rect sitting
      // near the right edge of a 390-wide screen.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(244, 372, 100, 40),
                          anchorSnapshot: const Text('ok'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      final menuRenderBox = tester.renderObject<RenderBox>(
        find.byWidgetPredicate((w) => w is SizedBox && w.width == 184),
      );
      final menuRect =
          menuRenderBox.localToGlobal(Offset.zero) & menuRenderBox.size;

      expect(menuRect.left, greaterThanOrEqualTo(0));
      expect(menuRect.right, lessThanOrEqualTo(390));
      // Sanity: prove the fixture actually reproduces the pre-fix overflow
      // shape (anchorRect.left + 184 > 390) rather than accidentally fitting
      // on its own — if this fails, the fixture no longer exercises the bug.
      expect(244.0 + 184.0, greaterThan(390.0));
    },
  );

  testWidgets(
    'tapping a quick reaction calls onReact with that emoji and dismisses',
    (tester) async {
      String? reacted;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                            ReactionQuickOption(emoji: '👍'),
                          ],
                          onReact: (emoji) => reacted = emoji,
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('❤️'));
      await tester.pumpAndSettle();

      expect(reacted, '❤️');
      // Dismissed: the action list from this call is no longer in the tree.
      expect(find.text('Action A'), findsNothing);
    },
  );

  testWidgets('quick reaction exposes its measured launch rectangle', (
    tester,
  ) async {
    Rect? launchRect;
    final events = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: [
                          ListTile(title: const Text('Action A'), onTap: () {}),
                        ],
                        quickReactions: const [
                          ReactionQuickOption(emoji: '❤️'),
                        ],
                        onReactionFlight: (emoji, rect) {
                          events.add('flight:$emoji');
                          launchRect = rect;
                        },
                        onReact: (emoji) => events.add('react:$emoji'),
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('❤️'));
    await tester.pump();

    expect(events.first, 'flight:❤️');
    expect(launchRect, isNotNull);
    expect(launchRect!.size, const Size(44, 44));

    await tester.pumpAndSettle();
    expect(events, <String>['flight:❤️', 'react:❤️']);
  });

  testWidgets(
    'each quick-reaction tap target meets the 44x44 accessibility minimum',
    (tester) async {
      // Algorithm Quality Review Checklist 5.6 (accessibility): a touch
      // target smaller than 44x44 logical pixels fails the minimum
      // tap-target size guideline. Found during Task 8's checklist
      // verification — the original 22px glyph + 6px padding sizing
      // measured ~34px, below the minimum.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                            ReactionQuickOption(emoji: '👍'),
                          ],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      for (final target in [
        find.text('❤️'),
        find.text('👍'),
        find.byIcon(Icons.add),
      ]) {
        final size = tester.getSize(
          find.ancestor(of: target, matching: find.byType(InkWell)),
        );
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
    },
  );

  testWidgets('emoji and action rows compress while held and spring back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: [
                          ListTile(title: const Text('Action A'), onTap: () {}),
                        ],
                        quickReactions: const [
                          ReactionQuickOption(emoji: '❤️'),
                        ],
                        onReact: (_) {},
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    final emojiGesture = await tester.startGesture(
      tester.getCenter(find.text('❤️')),
    );
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find
                .ancestor(
                  of: find.text('❤️'),
                  matching: find.byType(AnimatedScale),
                )
                .first,
          )
          .scale,
      0.84,
    );
    await emojiGesture.cancel();
    await tester.pump();

    final actionGesture = await tester.startGesture(
      tester.getCenter(find.text('Action A')),
    );
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find
                .ancestor(
                  of: find.text('Action A'),
                  matching: find.byType(AnimatedScale),
                )
                .first,
          )
          .scale,
      0.975,
    );
    await actionGesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('tapping the "+" calls onOpenFullPicker and dismisses', (
    tester,
  ) async {
    var openedPicker = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: [
                          ListTile(title: const Text('Action A'), onTap: () {}),
                        ],
                        quickReactions: const [
                          ReactionQuickOption(emoji: '❤️'),
                        ],
                        onReact: (_) {},
                        onOpenFullPicker: () => openedPicker = true,
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(openedPicker, isTrue);
  });

  testWidgets(
    'a full tapback row stays within the screen width near the right edge',
    (tester) async {
      // Regression guard: the reaction row is a SEPARATE card from the 208px
      // action list and is sized by its own content, so a realistic six-emoji
      // tapback set measures ~257px — wider than menuWidth. Clamping the
      // menu's left edge against menuWidth alone let the wider row hang ~8px
      // off the right edge of a 390-wide phone. The pre-existing right-edge
      // test above cannot catch this: it asserts on the 208px SizedBox (the
      // action list), not on the reaction row.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(244, 372, 100, 40),
                          anchorSnapshot: const Text('ok'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                            ReactionQuickOption(emoji: '👍'),
                            ReactionQuickOption(emoji: '😂'),
                            ReactionQuickOption(emoji: '😮'),
                            ReactionQuickOption(emoji: '😢'),
                            ReactionQuickOption(emoji: '🙏'),
                          ],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final rowBox = tester.renderObject<RenderBox>(
        find
            .ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(Material),
            )
            .first,
      );
      final rowRect = rowBox.localToGlobal(Offset.zero) & rowBox.size;

      expect(rowRect.left, greaterThanOrEqualTo(0));
      expect(rowRect.right, lessThanOrEqualTo(390));
      // Sanity: prove the fixture reproduces the overflow shape — the row is
      // genuinely wider than the 208px action list it is clamped alongside.
      expect(rowRect.width, greaterThan(208));
    },
  );

  testWidgets('an over-long reaction row scrolls instead of overflowing', (
    tester,
  ) async {
    // The row's width is unbounded in its own right, so a caller passing an
    // unusually long emoji list must not paint off-screen or throw a layout
    // overflow — it is capped to the usable width and scrolls horizontally.
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(200, 300, 100, 40),
                        anchorSnapshot: const Text('ok'),
                        actions: [
                          ListTile(title: const Text('Action A'), onTap: () {}),
                        ],
                        quickReactions: List.generate(
                          20,
                          (_) => const ReactionQuickOption(emoji: '❤️'),
                        ),
                        onReact: (_) {},
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final rowBox = tester.renderObject<RenderBox>(
      find
          .ancestor(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Material),
          )
          .first,
    );
    final rowRect = rowBox.localToGlobal(Offset.zero) & rowBox.size;

    expect(rowRect.left, greaterThanOrEqualTo(0));
    expect(rowRect.right, lessThanOrEqualTo(320));
  });

  testWidgets(
    'the menu unfolds in one overlapping reaction and action cascade',
    (tester) async {
      // The attach-style motion keeps ordering but deliberately overlaps
      // stages: the action surface starts first, then the reaction row and
      // emoji ripple join with a slower, more visible stagger.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                            ReactionQuickOption(emoji: '👍'),
                            ReactionQuickOption(emoji: '👎'),
                          ],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pump();

      double keyedOpacity(String key) =>
          tester
              .widget<Opacity>(
                find
                    .descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity;

      // The cards pour out of the bubble (owner 2026-12-10) rather than
      // fade: read how far each has poured.
      double poured(String key) =>
          tester
              .widget<LiquidGrow>(
                find
                    .descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(LiquidGrow),
                    )
                    .first,
              )
              .value;
      double menuOpacity() => poured('focused-action-menu');
      double rowOpacity() => poured('focused-reaction-row');
      double firstEmojiOpacity() => keyedOpacity('focused-reaction-0');
      double lastEmojiOpacity() => keyedOpacity('focused-reaction-2');
      double keyedScale(String key) =>
          tester
              .widget<Transform>(
                find
                    .descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(Transform),
                    )
                    .first,
              )
              .transform
              .storage[0];

      // The emoji bar comes first, then the action pills (owner
      // 2026-12-10). At 20ms only the emoji bar has started; at 30ms it
      // is well ahead of the first pill.
      await tester.pump(const Duration(milliseconds: 20));
      expect(rowOpacity(), greaterThan(0.0));
      expect(menuOpacity(), 0.0);
      expect(firstEmojiOpacity(), 0.0);
      await tester.pump(const Duration(milliseconds: 10));
      expect(rowOpacity(), greaterThan(menuOpacity()));

      // At 70ms the first action pill has joined behind the bar, and the
      // first emoji is beginning to follow it.
      await tester.pump(const Duration(milliseconds: 40));
      expect(menuOpacity(), greaterThan(0.0));
      expect(rowOpacity(), greaterThan(menuOpacity()));
      expect(firstEmojiOpacity(), greaterThan(0.0));

      // At 120ms the ripple is still ordered left-to-right: the first emoji is
      // further along than the final item.
      await tester.pump(const Duration(milliseconds: 50));
      expect(firstEmojiOpacity(), greaterThan(0.0));
      expect(firstEmojiOpacity(), greaterThan(lastEmojiOpacity()));

      // The enlargement moves left-to-right: earlier emoji are visibly
      // further along while later emoji retain progressively longer timing.
      await tester.pump(const Duration(milliseconds: 55));
      expect(
        keyedScale('focused-reaction-0'),
        greaterThan(keyedScale('focused-reaction-1')),
      );
      expect(
        keyedScale('focused-reaction-1'),
        greaterThan(keyedScale('focused-reaction-2')),
      );

      await tester.pumpAndSettle();
      expect(menuOpacity(), 1.0);
      expect(rowOpacity(), 1.0);
      expect(firstEmojiOpacity(), 1.0);
      expect(lastEmojiOpacity(), 1.0);
    },
  );

  testWidgets(
    'dismissing plays the same stagger in reverse — the actions hide before the emoji bar',
    (tester) async {
      // The entrance in reverse: whatever came in LAST (the action pills)
      // hides first, and what came in FIRST (the emoji bar, owner
      // 2026-12-10) hides last. Each item reuses its entrance stagger
      // under reverse:true, so the largest delay reaches 0 soonest.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => ElevatedButton(
                    onPressed:
                        () => showFocusedActionMenu(
                          context: context,
                          anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                          anchorSnapshot: const Text('bubble snapshot'),
                          actions: [
                            ListTile(
                              title: const Text('Action A'),
                              onTap: () {},
                            ),
                          ],
                          quickReactions: const [
                            ReactionQuickOption(emoji: '❤️'),
                            ReactionQuickOption(emoji: '👍'),
                          ],
                          onReact: (_) {},
                          onOpenFullPicker: () {},
                        ),
                    child: const Text('trigger'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();

      double keyedOpacity(String key) =>
          tester
              .widget<Opacity>(
                find
                    .descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity;

      // The cards pour out of the bubble (owner 2026-12-10) rather than
      // fade: read how far each has poured.
      double poured(String key) =>
          tester
              .widget<LiquidGrow>(
                find
                    .descendant(
                      of: find.byKey(ValueKey(key)),
                      matching: find.byType(LiquidGrow),
                    )
                    .first,
              )
              .value;
      // Hiding is a plain fade: read each card's fade while closing.
      double faded(String key) {
        final grow = find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(LiquidGrow),
        );
        final fade = find.ancestor(of: grow, matching: find.byType(Opacity));
        return fade.evaluate().isEmpty
            ? poured(key)
            : tester.widget<Opacity>(fade.first).opacity;
      }

      double menuOpacity() => faded('focused-action-menu');
      double rowOpacity() => faded('focused-reaction-row');
      double emojiOpacity() => keyedOpacity('focused-reaction-0');

      // Fully settled in before dismissing.
      expect(menuOpacity(), 1.0);
      expect(rowOpacity(), 1.0);
      expect(emojiOpacity(), 1.0);

      // Tap the scrim to dismiss — this now goes through PopScope's
      // onPopInvokedWithResult rather than popping immediately.
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();

      // With the attach-style stagger, the emoji and row unwind before the
      // delayed route removal completes.
      await tester.pump(const Duration(milliseconds: 260));
      expect(emojiOpacity(), lessThan(1.0));
      expect(rowOpacity(), lessThan(1.0));
      expect(rowOpacity(), greaterThanOrEqualTo(menuOpacity()));

      // Let the reverse stagger and the delayed pop finish.
      await tester.pumpAndSettle();
      expect(find.text('Action A'), findsNothing);
      expect(find.text('bubble snapshot'), findsNothing);
    },
  );

  testWidgets('the emoji bar grows first, then the actions card with its rows in turn; the bubble only focuses', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (context) => ElevatedButton(
                  onPressed:
                      () => showFocusedActionMenu(
                        context: context,
                        anchorRect: const Rect.fromLTWH(20, 100, 200, 60),
                        anchorSnapshot: const Text('bubble snapshot'),
                        actions: const [
                          ListTile(title: Text('Action A')),
                          ListTile(title: Text('Action B')),
                          ListTile(title: Text('Action C')),
                          ListTile(title: Text('Action D')),
                        ],
                        quickReactions: const [ReactionQuickOption(emoji: '👍')],
                        onReact: (_) {},
                        onOpenFullPicker: () {},
                      ),
                  child: const Text('trigger'),
                ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('trigger'));
    await tester.pump();

    final grows = find.byType(LiquidGrow);
    // The emoji bar and the one actions card.
    expect(grows, findsNWidgets(2));
    final boxes = tester.renderObjectList<RenderBox>(grows).toList();
    bool drawsGlass(RenderBox box) {
      final Matcher glass =
          (paints..something((method, _) => method == #drawRRect)) as Matcher;
      return glass.matches(box, <dynamic, dynamic>{});
    }

    // Early: the emoji bar is already pouring, the card not yet.
    await tester.pump(const Duration(milliseconds: 40));
    double fadeOf(int i) => tester
        .widget<Opacity>(
          find.ancestor(of: grows.at(i), matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(fadeOf(0), greaterThan(0));
    expect(fadeOf(1), 0);
    expect(drawsGlass(boxes[0]), isTrue);

    // Mid-way: the card is growing and its rows follow one after another.
    await tester.pump(const Duration(milliseconds: 120));
    expect(fadeOf(1), greaterThan(0));
    double rowFade(int i) => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byKey(ValueKey('focused-action-$i')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    for (var i = 0; i < 3; i++) {
      expect(rowFade(i), greaterThanOrEqualTo(rowFade(i + 1)));
    }
    expect(rowFade(0), greaterThan(rowFade(3)));

    await tester.pumpAndSettle();
    for (final box in tester.renderObjectList<RenderBox>(grows)) {
      expect(drawsGlass(box), isFalse);
    }
    expect(find.text('Action A'), findsOneWidget);
    // The held bubble stays as it is: never wrapped in the liquid.
    expect(
      find.ancestor(
        of: find.text('bubble snapshot'),
        matching: find.byType(LiquidGrow),
      ),
      findsNothing,
    );

    // Dismissing: a plain quick fade with a slight shrink, no glass
    // flowing back (owner 2026-12-10).
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final closing = find.byType(LiquidGrow);
    for (final box in tester.renderObjectList<RenderBox>(closing)) {
      expect(drawsGlass(box), isFalse);
    }
    final fade = tester.widget<Opacity>(
      find.ancestor(of: closing.last, matching: find.byType(Opacity)).first,
    );
    expect(fade.opacity, lessThan(1));
    await tester.pumpAndSettle();
  });
}
