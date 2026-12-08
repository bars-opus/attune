import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Storage and edge-function calls Planning makes besides its RPCs, behind
/// one seam so tests fake them.
abstract class PlanningMediaGateway {
  /// Uploads a prepared JPEG to the private planning-media bucket. Storage
  /// policies admit only the couple's own `{relationship}/{entry}/` folder.
  Future<void> uploadJpeg(String path, Uint8List bytes);

  /// Uploads a compressed MP4 (Memories videos, 102700) to the same folder.
  Future<void> uploadVideo(String path, File file);

  /// A short-lived URL for showing a stored photo.
  Future<String> signedUrl(String path);

  /// Asks the server to fetch a Link block's preview. Best effort: the
  /// block is already saved and shows a plain card until a preview lands.
  Future<void> requestLinkPreview(String blockId);

  /// The same for a wish with a web address (Round 2).
  Future<void> requestWishPreview(String itemId);

  /// A photo from a link (owner 2026-12-07): the server fetches the picture
  /// at [url] (the image, or the page's preview image), stores a copy and
  /// adds it to the photo block. Returns the saved block's JSON; throws
  /// [PlanningPhotoLinkFailed] when no picture could be added.
  Future<Map<String, dynamic>> addPhotoFromLink(String blockId, String url);
}

/// A video ready to add (Memories videos, 102700): compressed MP4 on the
/// phone, its poster already a JPEG (EXIF stripped), and its details.
class PlanningPreparedVideo {
  const PlanningPreparedVideo({
    required this.file,
    required this.poster,
    required this.durationMs,
    required this.width,
    required this.height,
  });
  final File file;
  final Uint8List poster;
  final int durationMs;
  final int width;
  final int height;
}

/// Why a photo from a link wasn't added: `limit_reached` (10 already),
/// `rate_limited`, `not_found` (the block is gone), `inactive` (the couple
/// is paused or ended), `still_working` (no answer in time; it may still
/// land), or why the link gave no usable picture (`no_image`, `too_large`,
/// `image_too_big`).
class PlanningPhotoLinkFailed implements Exception {
  const PlanningPhotoLinkFailed(this.code);
  final String code;

  @override
  String toString() => 'PlanningPhotoLinkFailed($code)';
}

class SupabasePlanningMediaGateway implements PlanningMediaGateway {
  const SupabasePlanningMediaGateway(this._supabase);

  final SupabaseClient _supabase;
  static const bucket = 'planning-media';
  /// Spec §3.9: photo links expire after 10 minutes.
  static const signedUrlTtl = Duration(minutes: 10);

  @override
  Future<void> uploadJpeg(String path, Uint8List bytes) => _supabase.storage
      .from(bucket)
      .uploadBinary(path, bytes, fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false))
      .timeout(const Duration(seconds: 60));

  @override
  Future<void> uploadVideo(String path, File file) => _supabase.storage
      .from(bucket)
      .upload(path, file, fileOptions: const FileOptions(contentType: 'video/mp4', upsert: false))
      // Up to 25 MB on a phone connection.
      .timeout(const Duration(minutes: 5));

  @override
  Future<String> signedUrl(String path) => _supabase.storage
      .from(bucket)
      .createSignedUrl(path, signedUrlTtl.inSeconds)
      .timeout(const Duration(seconds: 10));

  @override
  Future<void> requestLinkPreview(String blockId) => _supabase.functions
      .invoke('planning-link-preview', body: {'block_id': blockId})
      .timeout(const Duration(seconds: 10));

  @override
  Future<void> requestWishPreview(String itemId) => _supabase.functions
      .invoke('planning-link-preview', body: {'item_id': itemId})
      .timeout(const Duration(seconds: 10));

  @override
  Future<Map<String, dynamic>> addPhotoFromLink(String blockId, String url) async {
    final FunctionResponse res;
    try {
      res = await _supabase.functions
          .invoke('planning-link-preview', body: {'photo_block_id': blockId, 'url': url})
          // A page, then its image, then the store: longer than a preview.
          .timeout(const Duration(seconds: 30));
    } on FunctionException catch (e) {
      throw PlanningPhotoLinkFailed(switch (e.status) {
        429 => 'rate_limited',
        404 => 'not_found', // the block was deleted
        _ => 'failed',
      });
    } on TimeoutException {
      // The server may still finish and add it: say so, rather than invite
      // a retry that would add it twice.
      throw const PlanningPhotoLinkFailed('still_working');
    }
    final data = res.data;
    if (data is Map && data['ok'] == true && data['block'] is Map) {
      return Map<String, dynamic>.from(data['block'] as Map);
    }
    throw PlanningPhotoLinkFailed(data is Map && data['code'] is String ? data['code'] as String : 'failed');
  }
}
