import 'dart:io';

import 'package:attune/features/chat/domain/chat_pattern.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// The day patterns (seasonal chat patterns, owner 2026-12-09): each tile
/// has the standard tile's size and about its density, so messages read the
/// same on every one.
void main() {
  for (final key in [
    'anniversary',
    'milestone',
    'new_year',
    'valentines',
    'christmas',
    'easter',
    'ramadan',
    'eid',
  ]) {
    test('$key tile: a dense transparent portrait like the standard one', () {
      final file = File('assets/images/chat_patterns/$key.png');
      expect(file.existsSync(), isTrue);
      final tile = img.decodePng(file.readAsBytesSync());
      expect(tile, isNotNull);
      expect(tile!.width, 1024);
      expect(tile.height, 1536);
      expect(tile.numChannels, 4);
      var ink = 0;
      for (final pixel in tile) {
        if (pixel.a > 8) ink++;
      }
      expect(ink / (tile.width * tile.height), inInclusiveRange(0.03, 0.35));
    });
  }

  // The second version (owner 2026-12-10): the standard v2 tile's size.
  for (final key in ['christmas', 'easter', 'new_year', 'ramadan', 'valentines']) {
    test('$key v2 tile: a dense transparent portrait like the standard v2', () {
      final file = File('assets/images/chat_patterns/${key}_v2.png');
      expect(file.existsSync(), isTrue);
      final tile = img.decodePng(file.readAsBytesSync());
      expect(tile, isNotNull);
      expect(tile!.width, 1536);
      expect(tile.height, 2304);
      expect(tile.numChannels, 4);
      var ink = 0;
      for (final pixel in tile) {
        if (pixel.a > 8) ink++;
      }
      expect(ink / (tile.width * tile.height), inInclusiveRange(0.03, 0.35));
    });
  }

  // Listed in pubspec.yaml (asset folders are shallow): every pattern loads
  // from the app bundle, not just from disk.
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final key in ChatPatternKey.values) {
    test('${key.name} is in the app bundle', () async {
      final data = await rootBundle.load(key.asset);
      expect(data.lengthInBytes, greaterThan(0));
    });
  }
}
