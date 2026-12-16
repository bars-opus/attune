import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

Widget _frame(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    backgroundColor: const Color(0xFF14161C),
    body: Center(
      child: RepaintBoundary(
        child: ColoredBox(
          color: const Color(0xFF14161C),
          child: Padding(
            padding: const EdgeInsets.all(70),
            child: SizedBox(width: 280, child: child),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadGameTestFonts);

  final comparedHere = Platform.isMacOS;

  testWidgets('paints a truth envelope sealed T', (tester) async {
    await tester.pumpWidget(
      _frame(const TruthOrDareEnvelope(kind: TruthOrDareKind.truth)),
    );
    await expectLater(
      find.byType(RepaintBoundary).last,
      matchesGoldenFile('goldens/truth_or_dare_envelope_truth.png'),
    );
  }, skip: !comparedHere);

  testWidgets('dare envelope with flap half open', (tester) async {
    await tester.pumpWidget(
      _frame(
        const TruthOrDareEnvelope(kind: TruthOrDareKind.dare, flapOpen: 0.5),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).last,
      matchesGoldenFile('goldens/truth_or_dare_envelope_dare_open.png'),
    );
  }, skip: !comparedHere);

  testWidgets('truth envelope with the seal cracked', (tester) async {
    await tester.pumpWidget(
      _frame(
        const TruthOrDareEnvelope(kind: TruthOrDareKind.truth, sealCrack: 1),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).last,
      matchesGoldenFile('goldens/truth_or_dare_envelope_truth_cracked.png'),
    );
  }, skip: !comparedHere);

  // Owner 2026-12-13: the paper comes out of the envelope. An opening
  // envelope is painted in two layers, its paper between them.
  group('an opening envelope, in two layers', () {
    const box = Rect.fromLTWH(50, 110, 200, 132);

    /// Paints [parts] one over the other and reads the pixels back.
    Future<Uint8List> painted(
      WidgetTester tester,
      List<TruthOrDareEnvelopePart> parts, {
      double flapOpen = 0,
      double sealCrack = 0,
    }) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (final part in parts) {
        paintTruthOrDareEnvelope(
          canvas,
          box,
          kind: TruthOrDareKind.truth,
          flapOpen: flapOpen,
          sealCrack: sealCrack,
          part: part,
        );
      }
      final picture = recorder.endRecording();
      final data = await tester.runAsync(() async {
        final image = await picture.toImage(300, 300);
        return image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
      });
      return data!.buffer.asUint8List();
    }

    /// Red, green, blue and alpha at [x], [y].
    List<int> at(Uint8List pixels, double x, double y) {
      final i = (y.round() * 300 + x.round()) * 4;
      return pixels.sublist(i, i + 4);
    }

    testWidgets('shut, its back and front together are the whole envelope', (
      tester,
    ) async {
      final whole = await painted(tester, [TruthOrDareEnvelopePart.whole]);
      final layered = await painted(tester, [
        TruthOrDareEnvelopePart.back,
        TruthOrDareEnvelopePart.front,
      ]);
      expect(layered, whole);
    });

    testWidgets('open, the front leaves the pocket clear for the paper', (
      tester,
    ) async {
      final front = await painted(tester, [
        TruthOrDareEnvelopePart.front,
      ], flapOpen: 1);
      // In the mouth of the pocket, under where the flap lay: nothing.
      expect(at(front, box.center.dx, box.top + box.height * 0.25)[3], 0);
      // The lower flaps are all there.
      expect(at(front, box.center.dx, box.top + box.height * 0.9)[3], 255);
      // The flap is over on its back: not in front of the paper.
      expect(at(front, box.center.dx, box.top - box.height * 0.3)[3], 0);
    });

    testWidgets('open, the back is the pocket and the flap behind the paper', (
      tester,
    ) async {
      final back = await painted(tester, [
        TruthOrDareEnvelopePart.back,
      ], flapOpen: 1);
      expect(at(back, box.center.dx, box.top + box.height * 0.25)[3], 255);
      expect(at(back, box.center.dx, box.top - box.height * 0.3)[3], 255);
    });

    testWidgets('a flap still on its way up is in front', (tester) async {
      final front = await painted(tester, [
        TruthOrDareEnvelopePart.front,
      ], flapOpen: 0.15);
      expect(at(front, box.center.dx, box.top + box.height * 0.1)[3], 255);
    });

    testWidgets('the flap shows its inside from the moment it is past the top '
        'edge', (tester) async {
      // Turned 76 degrees: its point is a little over the top edge.
      final pixels = await painted(tester, [
        TruthOrDareEnvelopePart.whole,
      ], flapOpen: 0.42);
      final flap = at(pixels, box.center.dx, box.top - 6);
      expect(flap[3], 255);
      // The inside is the darker navy; the outside is 110 blue or more.
      expect(flap[2], lessThan(106));
    });

    testWidgets('the seal has turned flat by the time the flap is edge on', (
      tester,
    ) async {
      // Turned 68 degrees, just past edge on: no seal left standing over it.
      final pixels = await painted(
        tester,
        [TruthOrDareEnvelopePart.whole],
        flapOpen: 0.38,
        sealCrack: 1,
      );
      final over = at(pixels, box.center.dx - 14, box.top - box.height * 0.056);
      expect(over[0], lessThan(120));
    });
  });

  test('fromWire round-trips', () {
    for (final k in TruthOrDareKind.values) {
      expect(TruthOrDareKind.fromWire(k.wire), k);
    }
    expect(TruthOrDareKind.truth.wire, 'truth');
    expect(TruthOrDareKind.dare.wire, 'dare');
  });
}
