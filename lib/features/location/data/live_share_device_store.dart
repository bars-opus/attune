import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The live share this phone started: so a share still running after the
/// app was closed resumes here at app start (never on another phone of the
/// same person), and so a stop that could not reach the server can be
/// retried with its stop token.
@immutable
class LiveShareDeviceRecord {
  const LiveShareDeviceRecord({
    required this.shareId,
    required this.relationshipId,
    this.chatName,
    this.stopToken,
  });

  final String shareId;
  final String relationshipId;

  /// Who sees it, for Android's notification when it resumes.
  final String? chatName;

  /// The one-time token start_live_location handed this phone; it ends this
  /// one share through stop_live_location_with_token, signed out too.
  final String? stopToken;

  Map<String, dynamic> toJson() => {
    'share_id': shareId,
    'relationship_id': relationshipId,
    if (chatName != null) 'chat_name': chatName,
    if (stopToken != null) 'stop_token': stopToken,
  };

  static LiveShareDeviceRecord? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final shareId = json['share_id'];
      final relationshipId = json['relationship_id'];
      if (shareId is! String || relationshipId is! String) return null;
      return LiveShareDeviceRecord(
        shareId: shareId,
        relationshipId: relationshipId,
        chatName: json['chat_name'] as String?,
        stopToken: json['stop_token'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  /// Redacted: the token never reaches a log.
  @override
  String toString() => 'LiveShareDeviceRecord($shareId)';
}

/// This phone's note of the live share it started. Removed when the share
/// ends, at sign-out and on quick exit.
abstract class LiveShareDeviceStore {
  Future<LiveShareDeviceRecord?> read();
  Future<void> write(LiveShareDeviceRecord record);
  Future<void> clear();
}

class PrefsLiveShareDeviceStore implements LiveShareDeviceStore {
  const PrefsLiveShareDeviceStore();

  static const key = 'attune.location.live_share_id';

  @override
  Future<LiveShareDeviceRecord?> read() async => LiveShareDeviceRecord.tryParse(
    (await SharedPreferences.getInstance()).getString(key),
  );

  @override
  Future<void> write(LiveShareDeviceRecord record) async =>
      (await SharedPreferences.getInstance()).setString(
        key,
        jsonEncode(record.toJson()),
      );

  @override
  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(key);
}
