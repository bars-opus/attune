import 'dart:io';

import 'package:attune/core/contacts/contact_card.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

/// The temporary .vcf files behind "Save to my contacts" (Contacts final
/// review M-3). Each holds a third party's numbers and addresses, so none
/// outlives its share, and sign-out clears any a crash left behind.
abstract final class ContactCardFiles {
  /// Under the app's temp folder.
  static const folderName = 'contact_cards';

  /// The app's temp folder, where [folderName] lives. Tests swap it: the
  /// plugin never answers on a widget test's fake clock (the sign-out wipe).
  @visibleForTesting
  static Future<Directory> Function() tempRoot = getTemporaryDirectory;

  /// Writes [card] as a vCard into a fresh folder under [root], hands it to
  /// [share], then deletes that folder, whether the share worked or not.
  /// On iOS and Android the share sheet has copied the file by the time it
  /// returns.
  static Future<void> shareVCard(
    ContactCard card, {
    required Directory root,
    required Future<void> Function(XFile file) share,
  }) async {
    final dir = Directory(p.join(root.path, folderName, const Uuid().v4()));
    try {
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, card.vCardFileName));
      await file.writeAsString(card.toVCard());
      await share(XFile(file.path, mimeType: 'text/vcard'));
    } finally {
      try {
        if (await dir.exists()) await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Removes every [folderName] folder under [root] (the temp folder when
  /// null). Run at sign-out (lib/app/device_wipes.dart).
  static Future<void> wipe({Directory? root}) async {
    final base = root ?? await tempRoot();
    final dir = Directory(p.join(base.path, folderName));
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
