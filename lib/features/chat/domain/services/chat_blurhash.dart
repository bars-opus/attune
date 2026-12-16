import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';

import 'package:attune/features/chat/utils/chat_log.dart';
import 'package:blurhash_dart/blurhash_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

/// A photo's (or a video poster's) BlurHash: a ~28-character code of its
/// colours, sent with the message and drawn as a soft blurred picture while
/// the real one loads (owner 2026-12-12).
///
/// Never throws and never blocks a send for long: a picture without a code
/// simply waits on the plain fill.
abstract final class ChatBlurhash {
  /// The server accepts at most this many characters
  /// (messages_media_blurhash_ok, 20270110101700). Ours are 4x3: 28.
  static const int maxLength = 64;

  static const int _componentsX = 4;
  static const int _componentsY = 3;

  /// The longest side the colours are read from: a blur needs no more.
  static const int _sampleSide = 32;

  static const Duration _bound = Duration(seconds: 3);

  static const String _alphabet =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
      r'#$%*+,-.:;=?@[]^_{|}~';

  /// Whether [hash] is a well-formed code: our alphabet, a sane length, and
  /// the length its first character declares.
  static bool isValid(String hash) {
    if (hash.length < 6 || hash.length > maxLength) return false;
    for (final unit in hash.split('')) {
      if (!_alphabet.contains(unit)) return false;
    }
    final flag = _alphabet.indexOf(hash[0]);
    final x = flag % 9 + 1;
    final y = flag ~/ 9 + 1;
    return hash.length == 4 + 2 * x * y;
  }

  /// The code for the picture at [path], or null. A small copy is made
  /// natively first (fast); without the plugin (tests) the file is read
  /// as it is. The colour reading runs off the UI isolate.
  static Future<String?> fromFile(String path) async {
    try {
      // The whole of it is bounded: the native copy and the file read too.
      return await _fromFile(path).timeout(_bound);
    } catch (error) {
      ChatLog.diagnostic('blurhash skipped (non-fatal)', error);
      return null;
    }
  }

  static Future<String?> _fromFile(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    Uint8List? bytes;
    try {
      bytes = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: 64,
        minHeight: 64,
        quality: 70,
      );
    } catch (_) {
      bytes = null; // No plugin here: read the file itself below.
    }
    final source = bytes ?? await file.readAsBytes();
    return Isolate.run(() => encodeBytes(source));
  }

  /// The code for encoded picture [bytes] (JPEG, PNG, WebP), or null.
  @visibleForTesting
  static String? encodeBytes(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;
      final longest =
          decoded.width > decoded.height ? decoded.width : decoded.height;
      final small =
          longest <= _sampleSide
              ? decoded
              : img.copyResize(
                decoded,
                width: decoded.width >= decoded.height ? _sampleSide : null,
                height: decoded.height > decoded.width ? _sampleSide : null,
              );
      final hash =
          BlurHash.encode(
            small,
            numCompX: _componentsX,
            numCompY: _componentsY,
          ).hash;
      return isValid(hash) ? hash : null;
    } catch (_) {
      return null;
    }
  }

  static final LinkedHashMap<String, MemoryImage> _previews =
      LinkedHashMap<String, MemoryImage>();
  static const int _previewLimit = 64;

  /// The code drawn as a small picture, to be stretched over a tile (the
  /// scaling itself smooths it). The same provider each time for a code,
  /// so a rebuild finds it already decoded. Null for a malformed code.
  static MemoryImage? preview(String hash) {
    final cached = _previews.remove(hash);
    if (cached != null) return _previews[hash] = cached;
    if (!isValid(hash)) return null;
    try {
      final image = BlurHash.decode(hash).toImage(_sampleSide, _sampleSide);
      final provider = MemoryImage(Uint8List.fromList(img.encodePng(image)));
      if (_previews.length >= _previewLimit) {
        _previews.remove(_previews.keys.first);
      }
      return _previews[hash] = provider;
    } catch (_) {
      return null;
    }
  }
}
