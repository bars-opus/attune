// Owner 2026-12-12: a soft, blurred colour preview of a photo, sent with the
// message, shown while the real photo loads (BlurHash).
import 'dart:io';
import 'dart:typed_data';

import 'package:attune/features/chat/domain/services/chat_blurhash.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List _png({int width = 400, int height = 300}) {
  final image = img.Image(width: width, height: height);
  for (final pixel in image) {
    pixel
      ..r = pixel.x * 255 ~/ width
      ..g = 120
      ..b = pixel.y * 255 ~/ height;
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  test('a picture becomes a short, valid preview code', () {
    final hash = ChatBlurhash.encodeBytes(_png());

    expect(hash, isNotNull);
    expect(ChatBlurhash.isValid(hash!), isTrue);
    expect(hash.length, lessThanOrEqualTo(ChatBlurhash.maxLength));
  });

  test('bytes that are not a picture give no code', () {
    expect(ChatBlurhash.encodeBytes(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('from a file on this phone, never throwing', () async {
    final dir = Directory.systemTemp.createTempSync('blurhash');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/p.png')..writeAsBytesSync(_png());

    expect(
      ChatBlurhash.isValid((await ChatBlurhash.fromFile(file.path))!),
      isTrue,
    );
    expect(await ChatBlurhash.fromFile('${dir.path}/missing.jpg'), isNull);
  });

  test('only well-formed codes are accepted', () {
    expect(ChatBlurhash.isValid('LEHV6nWB2yk8pyo0adR*.7kCMdnj'), isTrue);
    expect(ChatBlurhash.isValid(''), isFalse);
    expect(ChatBlurhash.isValid('abc'), isFalse, reason: 'too short');
    expect(ChatBlurhash.isValid('L' * 65), isFalse, reason: 'too long');
    expect(ChatBlurhash.isValid('LEHV6nWB2yk8pyo0adR*.7kC<script>'), isFalse);
    // Its length must match the size it declares.
    expect(ChatBlurhash.isValid('LEHV6nWB2yk8pyo0adR*.7kCMdn'), isFalse);
  });

  test('a code draws as a small picture, the same one each time', () {
    final first = ChatBlurhash.preview('LEHV6nWB2yk8pyo0adR*.7kCMdnj');
    expect(first, isA<MemoryImage>());
    expect(
      identical(first, ChatBlurhash.preview('LEHV6nWB2yk8pyo0adR*.7kCMdnj')),
      isTrue,
      reason: 'cached, so a rebuild hits the image cache at once',
    );
    expect(ChatBlurhash.preview('nonsense!'), isNull);
  });
}
