import 'dart:io';

import 'package:attune/features/settings/data/chat_background_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory root;
  late File picked;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('chat_bg_test');
    picked = File('${root.path}/picked.jpg')..writeAsBytesSync([1, 2, 3]);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => root.delete(recursive: true));

  Future<ChatBackgroundPhotoNotifier> notifier() async =>
      ChatBackgroundPhotoNotifier(
        await SharedPreferences.getInstance(),
        directory: () async => Directory('${root.path}/support'),
      );

  test('no photo until one is chosen', () async {
    expect((await notifier()).state, isNull);
  });

  test('save copies the photo into the app and remembers it', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.4);
    final photo = n.state!;
    expect(photo.dim, 0.4);
    expect(photo.file.path, startsWith('${root.path}/support/'));
    expect(photo.file.readAsBytesSync(), [1, 2, 3]);
    // Deleting the original (camera roll) keeps the chat's copy.
    picked.deleteSync();
    final again = await notifier();
    expect(again.state!.file.path, photo.file.path);
    expect(again.state!.dim, 0.4);
  });

  test('a new photo replaces the old file', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    final first = n.state!.file;
    await n.save(picked, dim: 0.5);
    expect(first.existsSync(), isFalse);
    expect(n.state!.file.existsSync(), isTrue);
  });

  test('setDim keeps the photo and changes only the dim', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    final file = n.state!.file.path;
    await n.setDim(0.6);
    expect(n.state!.file.path, file);
    expect((await notifier()).state!.dim, 0.6);
  });

  test('clear deletes the copy and forgets it', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    final file = n.state!.file;
    await n.clear();
    expect(n.state, isNull);
    expect(file.existsSync(), isFalse);
    expect((await notifier()).state, isNull);
  });

  test('a remembered file that has gone reads as no photo', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    n.state!.file.deleteSync();
    expect((await notifier()).state, isNull);
  });

  test(
    'clearChatBackgroundPhoto (relationship end, sign-out) wipes it',
    () async {
      final n = await notifier();
      await n.save(picked, dim: 0.3);
      final file = n.state!.file;
      await clearChatBackgroundPhoto(
        directory: () async => Directory('${root.path}/support'),
      );
      expect(file.existsSync(), isFalse);
      expect((await notifier()).state, isNull);
    },
  );

  test('dim is kept within its range', () async {
    final n = await notifier();
    await n.save(picked, dim: 2);
    expect(n.state!.dim, ChatBackgroundPhoto.maxDim);
    await n.setDim(-1);
    expect(n.state!.dim, 0);
  });

  // The pattern over your photo (owner 2026-12-10): off until turned on,
  // kept across a new photo, gone with the photo.
  test('the pattern over the photo starts off and is remembered', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    expect(n.state!.showPattern, isFalse);
    await n.setShowPattern(true);
    expect(n.state!.showPattern, isTrue);
    expect((await notifier()).state!.showPattern, isTrue);
  });

  test('a new photo keeps the pattern choice; clearing forgets it', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    await n.setShowPattern(true);
    await n.save(picked, dim: 0.3);
    expect(n.state!.showPattern, isTrue);
    await n.clear();
    await n.save(picked, dim: 0.3);
    expect(n.state!.showPattern, isFalse);
  });

  test('pattern strength: a default, yours once set, kept in range', () async {
    final n = await notifier();
    await n.save(picked, dim: 0.3);
    expect(n.state!.patternOpacity, ChatBackgroundPhoto.defaultPatternOpacity);
    await n.setPatternOpacity(0.3);
    expect((await notifier()).state!.patternOpacity, 0.3);
    await n.setPatternOpacity(5);
    expect(n.state!.patternOpacity, ChatBackgroundPhoto.maxPatternOpacity);
    await n.setPatternOpacity(0);
    expect(n.state!.patternOpacity, ChatBackgroundPhoto.minPatternOpacity);
    await n.save(picked, dim: 0.3);
    expect(n.state!.patternOpacity, ChatBackgroundPhoto.minPatternOpacity);
  });
}
