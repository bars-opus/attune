import 'dart:io';

import 'package:attune/features/chat/domain/services/chat_image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// Why a picked file can't be sent.
enum ChatFilePickFailure { unsupported, tooLarge, unreadable }

class ChatFilePickException implements Exception {
  const ChatFilePickException(this.failure);
  final ChatFilePickFailure failure;

  /// What the chat tells the person, in a full sentence.
  String get message => switch (failure) {
    ChatFilePickFailure.unsupported =>
      'That kind of file can\'t be sent here. You can send PDF, Word, Excel, '
          'PowerPoint, text and CSV files.',
    ChatFilePickFailure.tooLarge =>
      'That file is larger than 25 MB, so it can\'t be sent here.',
    ChatFilePickFailure.unreadable =>
      'That file could not be opened. Try a different one.',
  };
}

/// One document ready to send: the staged copy, the name it was picked
/// with, its type and size.
@immutable
class ChatPickedFile {
  const ChatPickedFile({
    required this.path,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final String mimeType;
  final int sizeBytes;
}

/// What a pick gave: the documents ready to send, in the order picked, and
/// why any were left out.
@immutable
class ChatFilePick {
  const ChatFilePick(this.files, this.failures);

  final List<ChatPickedFile> files;
  final List<ChatFilePickFailure> failures;

  /// What the chat tells the person about the ones left out, in a full
  /// sentence; null when none were.
  String? get note {
    if (failures.isEmpty) return null;
    if (failures.length == 1 && files.isEmpty) {
      return ChatFilePickException(failures.single).message;
    }
    final lead =
        failures.length == 1
            ? "One of the documents couldn't be sent, so it was left out."
            : "${failures.length} of the documents couldn't be sent, so they "
                'were left out.';
    return '$lead You can send PDF, Word, Excel, PowerPoint, text and CSV '
        'files up to 25 MB.';
  }
}

/// The attach menu's Documents entry (owner 2026-12-11; several at once
/// and renamed from Files 2026-12-12): documents from the phone's files,
/// each checked against what the server takes
/// (public.chat_file_extension, 20270110100600) and staged beside the
/// chat's photos so a send queued offline survives a restart.
class ChatFilePicker {
  ChatFilePicker({
    required ChatImagePicker stager,
    @visibleForTesting
    Future<List<String>?> Function(List<String> extensions)? pick,
  }) : _stager = stager,
       _pick = pick ?? _pickWithPlugin;

  final ChatImagePicker _stager;
  final Future<List<String>?> Function(List<String> extensions) _pick;

  /// 25 MB, the server's ceiling for a file.
  static const int maxBytes = 25 * 1024 * 1024;

  /// Documents only, each with the type the server stores it as. No
  /// archives (a photo inside a ZIP is never scanned) and no apps.
  static const Map<String, String> mimeTypes = {
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx':
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'rtf': 'application/rtf',
    'txt': 'text/plain',
    'csv': 'text/csv',
  };

  static Future<List<String>?> _pickWithPlugin(
    List<String> extensions,
  ) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      allowMultiple: true,
    );
    if (result == null) return null;
    return [
      for (final file in result.files)
        if (file.path != null) file.path!,
    ];
  }

  /// Null when the person backed out. Each document is checked and staged
  /// on its own: one that can't be sent is left out and named in
  /// [ChatFilePick.note]. Throws [ChatFilePickException] only when the
  /// picker itself fails.
  Future<ChatFilePick?> pick() async {
    final List<String>? sources;
    try {
      sources = await _pick(mimeTypes.keys.toList());
    } catch (_) {
      throw const ChatFilePickException(ChatFilePickFailure.unreadable);
    }
    if (sources == null || sources.isEmpty) return null;
    final files = <ChatPickedFile>[];
    final failures = <ChatFilePickFailure>[];
    for (final source in sources) {
      try {
        files.add(await check(source));
      } on ChatFilePickException catch (e) {
        failures.add(e.failure);
      }
    }
    return ChatFilePick(files, failures);
  }

  /// Checks and stages [source]. Public for tests and for a file shared in
  /// from another app.
  Future<ChatPickedFile> check(String source) async {
    final extension = p.extension(source).replaceFirst('.', '').toLowerCase();
    final mimeType = mimeTypes[extension];
    if (mimeType == null) {
      throw const ChatFilePickException(ChatFilePickFailure.unsupported);
    }
    final int size;
    try {
      size = await File(source).length();
    } catch (_) {
      throw const ChatFilePickException(ChatFilePickFailure.unreadable);
    }
    if (size <= 0) {
      throw const ChatFilePickException(ChatFilePickFailure.unreadable);
    }
    if (size > maxBytes) {
      throw const ChatFilePickException(ChatFilePickFailure.tooLarge);
    }
    final String staged;
    try {
      staged = await _stager.stageDocument(source, extension);
    } on ChatImagePickException {
      throw const ChatFilePickException(ChatFilePickFailure.unreadable);
    }
    return ChatPickedFile(
      path: staged,
      name: displayName(p.basename(source), extension),
      mimeType: mimeType,
      sizeBytes: size,
    );
  }

  /// The name the server keeps (messages_file_name_shape): no path
  /// separators or control characters, at most 255 characters, the
  /// extension kept when it has to be shortened.
  static String displayName(String raw, String extension) {
    var name = raw.replaceAll(RegExp(r'[/\\\x00-\x1f\x7f]'), '_').trim();
    if (name.isEmpty || name == '.$extension') name = 'File.$extension';
    if (name.length > 255) {
      final suffix = '.$extension';
      name = '${name.substring(0, 255 - suffix.length)}$suffix';
    }
    return name;
  }
}

/// "PDF · 1.2 MB": the bubble's second line.
String chatFileDetails(String? fileName, int? sizeBytes) {
  final extension =
      fileName == null
          ? ''
          : p.extension(fileName).replaceFirst('.', '').toUpperCase();
  final size = sizeBytes == null ? null : chatFileSize(sizeBytes);
  return [
    if (extension.isNotEmpty) extension,
    if (size != null) size,
  ].join(' · ');
}

/// A size the way phones show it: 820 KB, 1.2 MB.
String chatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb < 10 ? mb.toStringAsFixed(1) : mb.round()} MB';
}

final chatFilePickerProvider = Provider<ChatFilePicker>(
  (ref) => ChatFilePicker(stager: ref.watch(chatImagePickerProvider)),
);
