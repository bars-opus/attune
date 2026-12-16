import 'dart:io';

import 'package:attune/features/chat/domain/services/chat_file_picker.dart';
import 'package:attune/features/chat/domain/services/chat_image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late ChatFilePicker picker;
  List<String>? nextPick;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('chat_file_pick');
    nextPick = null;
    picker = ChatFilePicker(
      stager: ChatImagePicker(
        stagingDirectory: () async => tempDir,
        // Every path is known: the sweep may run.
        referencedPaths: () async => <String>{},
      ),
      pick: (_) async => nextPick,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<String> source(String name, {int bytes = 1024}) async {
    final dir = Directory(p.join(tempDir.path, 'source'));
    await dir.create(recursive: true);
    final path = p.join(dir.path, name);
    await File(path).writeAsBytes(List.filled(bytes, 1));
    return path;
  }

  test('backing out of the picker sends nothing', () async {
    expect(await picker.pick(), isNull);
  });

  test('a PDF is staged under the chat and keeps its own name', () async {
    nextPick = [await source('Lease agreement.pdf', bytes: 4096)];

    final picked = (await picker.pick())!.files.single;

    expect(picked.name, 'Lease agreement.pdf');
    expect(picked.mimeType, 'application/pdf');
    expect(picked.sizeBytes, 4096);
    expect(p.basename(p.dirname(picked.path)), ChatImagePicker.folderName);
    expect(p.extension(picked.path), '.pdf');
    expect(File(picked.path).lengthSync(), 4096);
  });

  // Owner 2026-12-12: several documents at once, as photos and videos.
  test('several documents are picked at once, in order', () async {
    nextPick = [
      await source('Lease.pdf'),
      await source('Budget.xlsx'),
    ];

    final pick = (await picker.pick())!;

    expect(pick.files.map((f) => f.name), ['Lease.pdf', 'Budget.xlsx']);
    expect(pick.failures, isEmpty);
    expect(pick.note, isNull);
  });

  test('one that cannot be sent is left out and said plainly', () async {
    nextPick = [
      await source('Lease.pdf'),
      await source('photos.zip'),
      await source('empty.txt', bytes: 0),
    ];

    final pick = (await picker.pick())!;

    expect(pick.files.map((f) => f.name), ['Lease.pdf']);
    expect(pick.failures, [
      ChatFilePickFailure.unsupported,
      ChatFilePickFailure.unreadable,
    ]);
    expect(
      pick.note,
      "2 of the documents couldn't be sent, so they were left out. You can "
      'send PDF, Word, Excel, PowerPoint, text and CSV files up to 25 MB.',
    );
  });

  test('a single document that cannot be sent says why', () async {
    nextPick = [await source('photos.zip')];
    final pick = (await picker.pick())!;
    expect(pick.files, isEmpty);
    expect(
      pick.note,
      const ChatFilePickException(ChatFilePickFailure.unsupported).message,
    );
  });

  test('an Office document gets the type the server stores it as', () async {
    final picked = await picker.check(await source('Budget.XLSX'));
    expect(
      picked.mimeType,
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  });

  for (final name in ['photos.zip', 'app.apk', 'setup.exe', 'run.sh']) {
    test('$name is refused: documents only, no archives or apps', () async {
      await expectLater(
        picker.check(await source(name)),
        throwsA(
          isA<ChatFilePickException>().having(
            (e) => e.failure,
            'failure',
            ChatFilePickFailure.unsupported,
          ),
        ),
      );
    });
  }

  test('a file over 25 MB is refused before it is copied', () async {
    final path = await source('big.pdf');
    await File(path).writeAsBytes(List.filled(ChatFilePicker.maxBytes + 1, 0));
    await expectLater(
      picker.check(path),
      throwsA(
        isA<ChatFilePickException>().having(
          (e) => e.failure,
          'failure',
          ChatFilePickFailure.tooLarge,
        ),
      ),
    );
    final staged = Directory(p.join(tempDir.path, ChatImagePicker.folderName));
    expect(staged.existsSync() ? staged.listSync() : const [], isEmpty);
  });

  test('an empty file is unreadable', () async {
    await expectLater(
      picker.check(await source('empty.txt', bytes: 0)),
      throwsA(
        isA<ChatFilePickException>().having(
          (e) => e.failure,
          'failure',
          ChatFilePickFailure.unreadable,
        ),
      ),
    );
  });

  group('displayName keeps the server shape', () {
    test('control characters and backslashes become underscores', () {
      expect(ChatFilePicker.displayName('a\\b\nc.pdf', 'pdf'), 'a_b_c.pdf');
    });

    test('a very long name is cut to 255, keeping its extension', () {
      final name = ChatFilePicker.displayName('${'x' * 300}.docx', 'docx');
      expect(name.length, 255);
      expect(name, endsWith('.docx'));
    });

    test('a name that is only the extension gets a plain one', () {
      expect(ChatFilePicker.displayName('.pdf', 'pdf'), 'File.pdf');
    });
  });

  test('sizes and details read the way phones show them', () {
    expect(chatFileSize(900), '900 B');
    expect(chatFileSize(820 * 1024), '820 KB');
    expect(chatFileSize((1.2 * 1024 * 1024).round()), '1.2 MB');
    expect(chatFileSize(24 * 1024 * 1024), '24 MB');
    expect(chatFileDetails('Lease.pdf', 1258291), 'PDF · 1.2 MB');
    expect(chatFileDetails('Lease.pdf', null), 'PDF');
  });
}
