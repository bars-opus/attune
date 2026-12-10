import 'dart:io';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kPath = 'chat_background_photo_path';
const _kDim = 'chat_background_photo_dim';
const _kPattern = 'chat_background_photo_pattern';
const _kPatternOpacity = 'chat_background_photo_pattern_opacity';
const _kFolder = 'chat_background';

/// Your own photo behind the chat (owner 2026-12-10): a copy kept in the
/// app's own storage on this phone, never uploaded; your partner keeps
/// their own background.
class ChatBackgroundPhoto {
  const ChatBackgroundPhoto({
    required this.file,
    required this.dim,
    this.showPattern = false,
    this.patternOpacity = defaultPatternOpacity,
  });

  /// How dark the layer over the photo is, so bubbles stay readable.
  static const double defaultDim = 0.35;
  static const double maxDim = 0.7;

  /// The pattern's strength over the photo, yours to set (owner
  /// 2026-12-10).
  static const double defaultPatternOpacity = 0.15;
  static const double minPatternOpacity = 0.05;
  static const double maxPatternOpacity = 0.45;

  final File file;
  final double dim;

  /// The pattern drawn over the photo (owner 2026-12-10); off at first.
  final bool showPattern;
  final double patternOpacity;

  ChatBackgroundPhoto copyWith({
    double? dim,
    bool? showPattern,
    double? patternOpacity,
  }) => ChatBackgroundPhoto(
    file: file,
    dim: dim ?? this.dim,
    showPattern: showPattern ?? this.showPattern,
    patternOpacity: patternOpacity ?? this.patternOpacity,
  );
}

/// The folder the photo's copy lives under. Tests swap it: the plugin
/// never answers on a widget test's fake clock (the sign-out wipe).
@visibleForTesting
Future<Directory> Function() chatBackgroundPhotoRoot =
    getApplicationSupportDirectory;

Future<Directory> _supportDirectory() => chatBackgroundPhotoRoot();

/// Where the copy lives: the app's support folder, not the camera roll,
/// so it stays if the original is deleted.
Future<Directory> _folder(Future<Directory> Function() directory) async =>
    Directory('${(await directory()).path}/$_kFolder');

double _clampDim(double dim) => dim.clamp(0, ChatBackgroundPhoto.maxDim);

double _clampPattern(double opacity) => opacity.clamp(
  ChatBackgroundPhoto.minPatternOpacity,
  ChatBackgroundPhoto.maxPatternOpacity,
);

class ChatBackgroundPhotoNotifier extends StateNotifier<ChatBackgroundPhoto?> {
  ChatBackgroundPhotoNotifier(
    SharedPreferences prefs, {
    Future<Directory> Function() directory = _supportDirectory,
  }) : _prefs = prefs,
       _directory = directory,
       super(_read(prefs));

  /// In memory only: for harnesses without stored preferences.
  ChatBackgroundPhotoNotifier.inMemory()
    : _prefs = null,
      _directory = _supportDirectory,
      super(null);

  final SharedPreferences? _prefs;
  final Future<Directory> Function() _directory;

  /// The remembered photo, or none if its file has gone.
  static ChatBackgroundPhoto? _read(SharedPreferences prefs) {
    final path = prefs.getString(_kPath);
    if (path == null) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    return ChatBackgroundPhoto(
      file: file,
      dim: _clampDim(prefs.getDouble(_kDim) ?? ChatBackgroundPhoto.defaultDim),
      showPattern: prefs.getBool(_kPattern) ?? false,
      patternOpacity: _clampPattern(
        prefs.getDouble(_kPatternOpacity) ??
            ChatBackgroundPhoto.defaultPatternOpacity,
      ),
    );
  }

  /// Copies [picked] into the app and makes it the background; the old
  /// copy is deleted.
  Future<void> save(File picked, {required double dim}) async {
    final folder = await _folder(_directory);
    await folder.create(recursive: true);
    final copy = await picked.copy(
      '${folder.path}/bg_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    final old = state?.file;
    state = ChatBackgroundPhoto(
      file: copy,
      dim: _clampDim(dim),
      showPattern: state?.showPattern ?? false,
      patternOpacity:
          state?.patternOpacity ?? ChatBackgroundPhoto.defaultPatternOpacity,
    );
    await _prefs?.setString(_kPath, copy.path);
    await _prefs?.setDouble(_kDim, state!.dim);
    if (old != null && old.path != copy.path && await old.exists()) {
      await old.delete();
    }
  }

  Future<void> setDim(double dim) async {
    final current = state;
    if (current == null) return;
    state = current.copyWith(dim: _clampDim(dim));
    await _prefs?.setDouble(_kDim, state!.dim);
  }

  Future<void> setShowPattern(bool value) async {
    final current = state;
    if (current == null) return;
    state = current.copyWith(showPattern: value);
    await _prefs?.setBool(_kPattern, value);
  }

  Future<void> setPatternOpacity(double value) async {
    final current = state;
    if (current == null) return;
    state = current.copyWith(patternOpacity: _clampPattern(value));
    await _prefs?.setDouble(_kPatternOpacity, state!.patternOpacity);
  }

  /// Back to the pattern or plain background: the copy is deleted.
  Future<void> clear() async {
    final old = state?.file;
    state = null;
    await _prefs?.remove(_kPath);
    await _prefs?.remove(_kDim);
    await _prefs?.remove(_kPattern);
    await _prefs?.remove(_kPatternOpacity);
    if (old != null && await old.exists()) await old.delete();
  }
}

final chatBackgroundPhotoProvider = StateNotifierProvider<
  ChatBackgroundPhotoNotifier,
  ChatBackgroundPhoto?
>((ref) {
  // A look preference: it must never take down a screen whose test
  // didn't wire preferences (as Show pattern).
  try {
    return ChatBackgroundPhotoNotifier(ref.watch(sharedPreferencesProvider));
  } catch (_) {
    return ChatBackgroundPhotoNotifier.inMemory();
  }
});

/// The relationship ending and sign-out: the photo leaves this phone, so
/// nobody opens the chat later to a photo of an ex.
Future<void> clearChatBackgroundPhoto({
  Future<Directory> Function() directory = _supportDirectory,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kPath);
  await prefs.remove(_kDim);
  await prefs.remove(_kPattern);
  await prefs.remove(_kPatternOpacity);
  final folder = await _folder(directory);
  if (await folder.exists()) await folder.delete(recursive: true);
}
