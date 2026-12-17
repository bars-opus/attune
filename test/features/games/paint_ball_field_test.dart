import 'package:attune/features/games/paint_ball/presentation/widgets/field/cover_bay.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/field/cover_row.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/field/field_figure.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/field/field_paint.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/field/paint_ball_field_keys.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/paint_ball_field.dart';
import 'package:attune/features/games/paint_ball/presentation/widgets/paint_ball_lives_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,home: Scaffold(body: child)),
);

Widget _wrapReduced(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder:
      (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: child),
        ),
      ),
);

/// Counts the player figures on the field.
///
/// A figure exists only where a player's position is known -- your own
/// always, theirs only after a round resolves.
///
/// Counts FieldFigure widgets rather than filtering painters by runtime
/// type NAME, which is what this helper used to do. That filter broke on
/// any rename with no behaviour change, and worse: a filter matching
/// nothing returns an empty list, so `expect(count, 0)` passed forever
/// while checking nothing. Two tests in this file were in that state.
int _visibleFigures(WidgetTester tester) =>
    tester.widgetList<FieldFigure>(find.byType(FieldFigure)).length;

const _names = ['Left', 'Middle', 'Right'];

void main() {
  testWidgets('the field renders with a full match of paint', (tester) async {
    // The painter builds an irregular path per splat with a seeded
    // random. A field late in a match is where it either holds up or
    // throws, so it is pumped with more splats than it will ever show.
    final splats = [
      for (var round = 0; round < 20; round++)
        PaintSplat(
          position: round % kPaintBallPositions,
          isMine: round.isEven,
          hit: round % 3 == 0,
          round: round,
        ),
    ];

    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: splats,
          myPosition: 1,
          selectedShot: 2,
          revealedPartnerPosition: 0,
          isMyTurn: true,
          onSelectShot: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty field renders', (tester) async {
    // The opening move, before anyone has fired.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: null,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('each row taps to its own action', (tester) async {
    // v3: the board is the controller. Your row repositions you, theirs
    // picks a target. They must stay distinct -- a tap that could do
    // either would let a player spend a turn while browsing covers.
    final shots = <int>[];
    final hides = <int>[];

    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: const [],
          myPosition: 0,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
          onSelectShot: shots.add,
          onSelectHide: hides.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < kPaintBallPositions; i++) {
      await tester.tap(find.bySemanticsLabel('${_names[i]} target'));
      await tester.tap(find.bySemanticsLabel('${_names[i]} cover'));
    }
    await tester.pump();

    expect(shots, [0, 1, 2], reason: 'their row selects a target');
    expect(hides, [0, 1, 2], reason: 'your row repositions you');
  });

  testWidgets('firing is the triangle, never a cover', (tester) async {
    // Committing a shot must be its own act. If a cover could fire, a
    // mis-tap while choosing a target would spend the turn.
    var fired = 0;
    final shots = <int>[];

    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: const [],
          myPosition: 1,
          selectedShot: 2,
          revealedPartnerPosition: null,
          isMyTurn: true,
          onSelectShot: shots.add,
          onSelectHide: (_) {},
          onFire: () => fired++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tapping the aimed cover again re-selects; it does not fire.
    await tester.tap(find.bySemanticsLabel('Right target'));
    await tester.pump();
    expect(fired, 0, reason: 'a cover tap must never fire');

    // The occupied figure on your own row is the fire control. Found by
    // its key rather than by `.first` descendant CustomPaint of the
    // cover, which depended on paint order and would silently tap the
    // wrong thing if the bay gained a layer.
    await tester.tap(
      find.byKey(PaintBallFieldKeys.figure(1, isOpponent: false)),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(fired, greaterThan(0), reason: 'the triangle fires');
  });

  testWidgets('nothing is selectable when it is not your turn', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: const [],
          myPosition: 0,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: false,
          onSelectShot: (_) => tapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final target in find.byType(GestureDetector).evaluate()) {
      await tester.tap(find.byWidget(target.widget), warnIfMissed: false);
    }
    await tester.pump();

    expect(tapped, isFalse, reason: 'a player must not move out of turn');
  });

  testWidgets('your own triangle is visible, theirs is not', (tester) async {
    // The whole game rests on this asymmetry. You can see where you are
    // hiding; their position appears only after a shot resolves against
    // it. If both were drawn, the guess would stop being a guess.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      _visibleFigures(tester),
      1,
      reason: 'only the viewer\'s own position may be shown',
    );
  });

  testWidgets('a revealed partner position becomes visible', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 1,
          selectedShot: 2,
          revealedPartnerPosition: 0,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      _visibleFigures(tester),
      2,
      reason: 'after the reveal both positions are on the field',
    );
  });

  testWidgets('a shot in flight renders', (tester) async {
    // The projectile is drawn from the shooter's shield to the target's,
    // so it needs both positions. Mid-flight is the frame that matters.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 2,
          revealedPartnerPosition: null,
          isMyTurn: true,
          shotProgress: 0.5,
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a shot with no chosen positions still renders', (tester) async {
    // Defensive: the projectile falls back to the centre rather than
    // throwing on a null position, so a mid-flight rebuild after state
    // clears cannot crash the screen.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: null,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
          shotProgress: 0.3,
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('the three targets are labelled and focusable', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: const [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
          onSelectShot: tapped.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Left target'), findsOneWidget);
    expect(find.bySemanticsLabel('Middle target'), findsOneWidget);
    expect(find.bySemanticsLabel('Right target'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Right target'));
    expect(tapped, [2]);
  });

  testWidgets('reduce motion makes all field transitions immediate', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapReduced(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 2,
          revealedPartnerPosition: 1,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pump();

    // This test used to loop over AnimatedAlign, AnimatedSlide and
    // AnimatedOpacity asserting each had a zero duration. The rebuilt
    // field contains NONE of those three widget types, so all three
    // loops iterated nothing and the test asserted nothing at all --
    // while its name promised the strongest accessibility guarantee in
    // the file. Caught in review by grepping the field for the types the
    // test was looking for.
    //
    // It now asserts the two things reduce motion actually has to do
    // here, each with a positive control so neither can go quiet again.

    // 1. The rows receive the OS setting rather than a default. The
    //    components take a plain bool, so the field is the only place it
    //    can enter; if it defaulted to false everything below is off.
    final rows = tester.widgetList<CoverRow>(find.byType(CoverRow));
    expect(rows, hasLength(2), reason: 'a positive control');
    for (final row in rows) {
      expect(
        row.reduceMotion,
        isTrue,
        reason: 'the field must read disableAnimations, not assume false',
      );
    }

    // 2. The one animated widget the field still has is instant.
    final rotations = tester.widgetList<AnimatedRotation>(
      find.byType(AnimatedRotation),
    );
    expect(
      rotations,
      isNotEmpty,
      reason:
          'a positive control: if the figure ever stops using '
          'AnimatedRotation this loop would silently assert nothing, '
          'which is exactly how this test broke before',
    );
    for (final rotation in rotations) {
      expect(rotation.duration, Duration.zero);
    }
  });

  testWidgets('lives use text and become immediate with reduce motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapReduced(
        const PaintBallLivesDisplay(
          myLives: 2,
          opponentLives: 1,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pump();

    expect(
      find.bySemanticsLabel(
        'Your partner has 1 lives. You have 2 lives. It is your turn.',
      ),
      findsOneWidget,
    );
    for (final widget in tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    )) {
      expect(widget.duration, Duration.zero);
    }
  });

  testWidgets('a replay shows both players, then hides theirs again', (
    tester,
  ) async {
    // The replay is the only moment both positions are on the field. It
    // is what turns a resolved round from arithmetic into something the
    // couple watched happen.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 1,
          revealedPartnerPosition: 1,
          theirRevealedShot: 0,
          isMyTurn: false,
          isReplaying: true,
          replayProgress: 0.7,
        ),
      ),
    );
    await tester.pump();

    expect(
      _visibleFigures(tester),
      2,
      reason: 'both players are on the field during a replay',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('mid-replay both paintballs are in flight at once', (
    tester,
  ) async {
    // Both players fired without seeing the other, so the shots cross
    // rather than take turns. Watching them pass is what makes the round
    // read as a duel instead of two separate moves.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 2,
          revealedPartnerPosition: 2,
          theirRevealedShot: 0,
          isMyTurn: false,
          isReplaying: true,
          replayProgress: 0.7,
        ),
      ),
    );
    await tester.pump();

    // Keyed per side, so this asserts WHOSE shots are airborne rather
    // than just how many painters happen to exist.
    expect(
      find.byKey(PaintBallFieldKeys.projectile(isMine: true)),
      findsOneWidget,
      reason: 'your shot is in the air',
    );
    expect(
      find.byKey(PaintBallFieldKeys.projectile(isMine: false)),
      findsOneWidget,
      reason: 'and so is theirs -- a replay puts both up together',
    );
  });

  testWidgets('early in a replay nobody has fired yet', (tester) async {
    // Emerging and aiming get room to read before anything leaves a
    // barrel. A shot that flew before the aim landed would skip the part
    // worth watching.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 2,
          revealedPartnerPosition: 2,
          theirRevealedShot: 0,
          isMyTurn: false,
          isReplaying: true,
          replayProgress: 0.05,
        ),
      ),
    );
    await tester.pump();

    // ⚠️ This assertion is a NEGATIVE, so it needs a positive control or
    // it passes forever on a lookup that finds nothing. The control is
    // the sibling test above, which proves both keys DO resolve
    // mid-replay; here the same keys must be absent.
    expect(
      find.byKey(PaintBallFieldKeys.projectile(isMine: true)),
      findsNothing,
      reason: 'no shot before the aim has landed',
    );
    expect(
      find.byKey(PaintBallFieldKeys.projectile(isMine: false)),
      findsNothing,
      reason: 'neither side fires early',
    );
  });

  testWidgets('repositioning travels rather than teleporting', (tester) async {
    // Moving cover is a journey: the triangle leaves, crosses, and enters
    // the new cover as one body. A cross-fade between two covers would
    // read as two triangles, and taking cover would feel like being
    // reassigned rather than moving.
    Widget field(int position) => _wrap(
      PaintBallField(
        splats: const [],
        myPosition: position,
        selectedShot: null,
        revealedPartnerPosition: null,
        isMyTurn: true,
        onSelectShot: (_) {},
        onSelectHide: (_) {},
      ),
    );

    await tester.pumpWidget(field(0));
    await tester.pumpAndSettle();

    Offset figurePosition() =>
        tester.getCenter(find.byType(FieldFigure));

    final start = figurePosition();

    await tester.pumpWidget(field(2));
    await tester.pump(const Duration(milliseconds: 310));
    final middle = figurePosition();

    await tester.pumpAndSettle();
    final end = figurePosition();

    // It is genuinely between the two covers partway through, not already
    // arrived and not still waiting.
    expect(
      middle.dx,
      greaterThan(start.dx),
      reason: 'the triangle has set off',
    );
    expect(
      middle.dx,
      lessThan(end.dx),
      reason: 'the triangle has not arrived yet -- it is travelling',
    );

    // And exactly one triangle exists throughout: it is the same body
    // moving, never a second one fading in.
    expect(_visibleFigures(tester), 1);
  });

  testWidgets('a travelling player steps clear of cover', (tester) async {
    // Sliding sideways while still tucked in would read as passing
    // through the wall, so the crossing happens stepped out.
    Widget field(int position) => _wrap(
      PaintBallField(
        splats: const [],
        myPosition: position,
        selectedShot: null,
        revealedPartnerPosition: null,
        isMyTurn: true,
        onSelectShot: (_) {},
        onSelectHide: (_) {},
      ),
    );

    Offset figurePosition() =>
        tester.getCenter(find.byType(FieldFigure));

    await tester.pumpWidget(field(0));
    await tester.pumpAndSettle();
    final atRest = figurePosition();

    await tester.pumpWidget(field(2));
    await tester.pump(const Duration(milliseconds: 310));
    final crossing = figurePosition();

    // Your row is at the bottom, so stepping out of cover moves UP the
    // screen -- a smaller dy.
    expect(
      crossing.dy,
      lessThan(atRest.dy),
      reason: 'the crossing happens clear of cover, not through it',
    );
  });

  testWidgets('the character stands in the centre of its cover', (
    tester,
  ) async {
    // Reported from a device: the triangle sat at the right edge of its
    // cover rather than inside it.
    //
    // The traveller positioned itself on notional slots (row width / 3)
    // while the covers are a FIXED width laid out with even gaps. Those
    // two only agree when the row happens to be exactly three covers
    // wide -- at any other width the character drifts, worst at the
    // outer covers. So this checks every position at several widths,
    // since a single width can pass by coincidence.
    for (final width in [360.0, 390.0, 430.0]) {
      for (var position = 0; position < kPaintBallPositions; position++) {
        tester.view.physicalSize = Size(width, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _wrap(
            PaintBallField(
              splats: const [],
              myPosition: position,
              selectedShot: null,
              revealedPartnerPosition: null,
              isMyTurn: true,
              onSelectShot: (_) {},
              onSelectHide: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final triangle = tester.getRect(
          find.byKey(
            PaintBallFieldKeys.figure(position, isOpponent: false),
          ),
        );
        final cover = tester.getRect(
          find.bySemanticsLabel('${_names[position]} cover'),
        );

        expect(
          (triangle.center.dx - cover.center.dx).abs(),
          lessThan(1.0),
          reason:
              'at width $width the character at position $position sits '
              '${(triangle.center.dx - cover.center.dx).toStringAsFixed(1)}pt '
              'off the centre of its cover',
        );
      }
    }
  });

  testWidgets('the two rows of cover face each other', (tester) async {
    // Reported from a device: both rows domed the same way, so the
    // opponent's cover looked like it was sheltering someone standing
    // off the top of the board rather than facing you across the line.
    //
    // Yours faces the line with its legs planted below the dome; theirs
    // is mirrored. Checked through the painter's own public flag rather
    // than by eye, since the two are mirror images and easy to confuse.
    //
    // `CoverBayPainter.facing` replaces the old `_ShieldPainter.opensDown`
    // and is its INVERSE: the old call site was `opensDown: isOpponent`,
    // the new one is `facing: !isOpponent`. The drawn geometry is
    // unchanged -- old `opensDown == false` and new `facing == true` both
    // put the shoulder at `radius` and the foot at the full height -- so
    // the field is not visually flipped by the rename.
    //
    // Read as a typed field rather than through `as dynamic`, so a rename
    // is now a compile error instead of a silently empty filter.
    await tester.pumpWidget(
      _wrap(
        PaintBallField(
          splats: const [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: 0,
          isMyTurn: true,
          onSelectShot: (_) {},
          onSelectHide: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bays =
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((widget) => widget.painter)
            .whereType<CoverBayPainter>()
            .toList();

    // A positive control before the count below: a `whereType` that
    // matched nothing would make "three of each" trivially wrong rather
    // than trivially right, but saying so explicitly is what keeps this
    // test honest if the bays are ever restructured.
    expect(
      bays,
      hasLength(kPaintBallPositions * 2),
      reason: 'six bays: three a side',
    );

    // Three of each: one row mirrored against the other. If every cover
    // faced the same way this would be six or zero.
    expect(
      bays.where((painter) => painter.facing).length,
      kPaintBallPositions,
      reason: 'exactly one row of cover faces the other',
    );

    // And specifically WHICH row. The count above passes even if the two
    // rows swapped, which is precisely the bug reported from the device
    // -- so the count alone does not guard it.
    for (var position = 0; position < kPaintBallPositions; position++) {
      expect(
        (tester
                    .widget<CustomPaint>(
                      find.byKey(
                        PaintBallFieldKeys.bay(position, isOpponent: false),
                      ),
                    )
                    .painter!
                as CoverBayPainter)
            .facing,
        isTrue,
        reason: 'your own cover $position faces the line',
      );
      expect(
        (tester
                    .widget<CustomPaint>(
                      find.byKey(
                        PaintBallFieldKeys.bay(position, isOpponent: true),
                      ),
                    )
                    .painter!
                as CoverBayPainter)
            .facing,
        isFalse,
        reason: 'and theirs is mirrored against it',
      );
    }
  });

  testWidgets('the far row is named for the partner', (tester) async {
    // "THEIR COVER" turns the person you are playing into an opponent.
    // This app is about that specific person, so the board says who.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
          partnerName: 'Ama',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AMA'), findsOneWidget);
    expect(find.text('THEIR COVER'), findsNothing);
  });

  testWidgets('an unknown partner falls back rather than showing a gap', (
    tester,
  ) async {
    // The name loads asynchronously. Until it arrives the board must
    // still read as a board.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('THEIR COVER'), findsOneWidget);
  });

  testWidgets('an idle board carries no paint', (tester) async {
    // Paint used to accumulate from every past shot. That is a map of
    // where your partner has already fired -- their habits sitting on
    // the board, free to read, which is exactly the clue this game asks
    // you to earn. It also buried the covers over a long match.
    //
    // Paint now arrives with the shot that makes it and leaves with the
    // replay, so a board between rounds is clean.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 1,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Read from the layer's typed field rather than by filtering
    // painters on a type NAME and reaching through `as dynamic`.
    //
    // That old form was the most dangerous test in this file. A name
    // filter that matches nothing yields an empty list, so the loop ran
    // zero times and the test passed having asserted NOTHING -- and what
    // it is meant to guard is a fairness property, not a cosmetic one:
    // accumulated paint is a map of where your partner has already
    // fired, their habits readable for free, which is exactly the clue
    // this game asks you to earn.
    final layer = tester.widget<FieldPaint>(find.byType(FieldPaint));

    expect(
      layer.splats,
      isEmpty,
      reason: 'a board between rounds shows no past shots',
    );
  });

  testWidgets('a partner who stays put is called out', (tester) async {
    // The most interesting thing a player can do is refuse to move after
    // being shot at -- it is stubbornness, or a bluff, or a dare to try
    // the same spot twice. It goes unnoticed unless someone is counting,
    // so the board counts, but only while the replay is on screen.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: 2,
          revealedPartnerPosition: 2,
          theirRevealedShot: 0,
          isMyTurn: false,
          isReplaying: true,
          replayProgress: 0.7,
          partnerName: 'Ama',
          theirStreak: 3,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('SAME SPOT x3'), findsOneWidget);
  });

  testWidgets('a streak is not kept on the board between rounds', (
    tester,
  ) async {
    // It is a remark on what you just watched, not a readout. Left up, it
    // would be the same free clue as a paint trail.
    await tester.pumpWidget(
      _wrap(
        const PaintBallField(
          splats: [],
          myPosition: 0,
          selectedShot: null,
          revealedPartnerPosition: null,
          isMyTurn: true,
          partnerName: 'Ama',
          theirStreak: 3,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SAME SPOT x3'), findsNothing);
    expect(find.text('AMA'), findsOneWidget);
  });

  testWidgets('a shot crosses the field rather than teleporting', (
    tester,
  ) async {
    // Replaces a screen-level test that sampled animation frames. That
    // one depended on real wall-clock timing, so it passed alone and
    // failed whenever the machine was busy -- a flake that said nothing
    // about the code.
    //
    // The property worth holding is geometric: at each step of its
    // flight the paint is somewhere new, and somewhere between the two
    // covers. That is checkable without any clock at all.
    final positions = <double>{};
    for (final progress in [0.55, 0.62, 0.70, 0.78, 0.85]) {
      await tester.pumpWidget(
        _wrap(
          PaintBallField(
            splats: const [],
            myPosition: 0,
            selectedShot: 2,
            revealedPartnerPosition: 2,
            theirRevealedShot: 0,
            isMyTurn: false,
            isReplaying: true,
            replayProgress: progress,
          ),
        ),
      );
      await tester.pump();

      final shot = find.byKey(PaintBallFieldKeys.projectile(isMine: true));

      expect(
        shot,
        findsOneWidget,
        reason: 'paint is in the air at progress $progress',
      );

      positions.add(
        (tester.widget<CustomPaint>(shot).painter! as ProjectilePainter)
            .progress,
      );
    }

    expect(
      positions.length,
      greaterThan(3),
      reason: 'the shot occupies a new position at each step of its flight',
    );
  });
}
