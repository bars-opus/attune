import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The point and note behind one place message (its place_updates row).
@immutable
class PlaceUpdateDetails {
  const PlaceUpdateDetails({
    required this.label,
    this.note,
    this.latitude,
    this.longitude,
  });

  final String label;
  final String? note;
  final double? latitude;
  final double? longitude;

  bool get hasPoint => latitude != null && longitude != null;

  factory PlaceUpdateDetails.fromRow(Map<String, dynamic> row) =>
      PlaceUpdateDetails(
        label: (row['label'] as String?) ?? '',
        note:
            (row['note'] as String?)?.trim().isEmpty ?? true
                ? null
                : (row['note'] as String).trim(),
        latitude: (row['latitude'] as num?)?.toDouble(),
        longitude: (row['longitude'] as num?)?.toDouble(),
      );

  @override
  String toString() => 'PlaceUpdateDetails(<redacted>)';
}

/// Reads a place message's details. A seam for tests.
abstract class PlaceUpdateReader {
  /// The row for [messageId], or null when there is none (deleted, or the
  /// chat is closed to reads). Never throws.
  Future<PlaceUpdateDetails?> forMessage(String messageId);
}

class SupabasePlaceUpdateReader implements PlaceUpdateReader {
  SupabasePlaceUpdateReader(this._client);
  final SupabaseClient _client;

  @override
  Future<PlaceUpdateDetails?> forMessage(String messageId) async {
    try {
      // RLS (place_updates_members_read): the couple only, while the chat
      // is open.
      final row =
          await _client
              .from('place_updates')
              .select('label, note, latitude, longitude')
              .eq('message_id', messageId)
              .maybeSingle();
      return row == null ? null : PlaceUpdateDetails.fromRow(row);
    } catch (e) {
      // Never the coordinates or the label (checklist 4.4).
      debugPrint('place details: read failed (${e.runtimeType})');
      return null;
    }
  }
}
