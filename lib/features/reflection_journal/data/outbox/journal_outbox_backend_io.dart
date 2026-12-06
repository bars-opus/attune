import 'dart:async';
import 'dart:io';

import 'package:attune/core/services/storage/backup_exclusion.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'journal_outbox_backend.dart';

/// One file per account under the app's private support directory, written
/// to a temporary file and renamed over the old one (a crash mid-write never
/// leaves half an envelope), kept out of device and iCloud backups.
class _FileJournalOutboxBackend implements JournalOutboxBackend {
  Directory? _dir;

  Future<Directory> _folder() async {
    final dir =
        _dir ??= Directory(
          p.join(
            (await getApplicationSupportDirectory()).path,
            'attune_journal_outbox',
          ),
        );
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
      unawaited(BackupExclusion.exclude(dir.path));
    }
    return dir;
  }

  Future<File> _file(String userId) async {
    // Account ids are uuids; anything else is refused rather than used as a path.
    if (!RegExp(r'^[A-Za-z0-9-]{1,64}$').hasMatch(userId))
      throw ArgumentError('bad account id');
    return File(p.join((await _folder()).path, '$userId.bin'));
  }

  @override
  Future<String?> read(String userId) async {
    final f = await _file(userId);
    return f.existsSync() ? f.readAsString() : null;
  }

  @override
  Future<void> write(String userId, String envelope) async {
    final f = await _file(userId);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(envelope, flush: true);
    await tmp.rename(f.path);
  }

  @override
  Future<void> clearAll() async {
    final dir = await _folder();
    for (final f in dir.listSync()) {
      try {
        await f.delete(recursive: true);
      } catch (_) {}
    }
  }
}

JournalOutboxBackend createJournalOutboxBackend() =>
    _FileJournalOutboxBackend();
