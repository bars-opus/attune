import 'dart:async';

import 'package:attune/core/utils/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// What a person writes to us about, as app_feedback stores it.
enum FeedbackKind {
  suggestion,
  problem;

  String get wire => name;
}

enum FeedbackOutcome {
  sent,

  /// `feedback:limit`: ten today already.
  limit,

  /// `feedback:invalid`: trying again can't help.
  invalid,

  /// Offline, a timeout or anything else: the words stay to send again.
  failed,
}

typedef FeedbackRpc =
    Future<Object?> Function(String fn, Map<String, dynamic> params);

/// Puts [bytes] (a JPEG) at [path] in the private feedback-screenshots
/// bucket.
typedef ScreenshotUpload = Future<void> Function(String path, Uint8List bytes);

/// Settings -> Send feedback: one call, nothing kept on the phone. Nothing
/// is logged.
class FeedbackService {
  FeedbackService(
    this._rpc, {
    ScreenshotUpload? upload,
    String? Function()? userId,
  }) : _upload = upload,
       _userId = userId;

  final FeedbackRpc _rpc;
  final ScreenshotUpload? _upload;
  final String? Function()? _userId;

  /// The last screenshot put in the bucket, so a send that failed after it
  /// went up sends the same one again, not a second copy.
  (Uint8List, String)? _uploaded;

  static const timeout = Duration(seconds: 20);

  /// The bucket's own limit (5 MB).
  static const maxScreenshotBytes = 5 * 1024 * 1024;

  /// [screenshot]: a JPEG, on a problem only (owner 2026-12-02). It goes up
  /// first, into the person's own folder, then the words name it.
  Future<FeedbackOutcome> write(
    FeedbackKind kind,
    String details, {
    Uint8List? screenshot,
  }) async {
    String? path;
    if (screenshot != null && kind == FeedbackKind.problem) {
      final uploaded = _uploaded;
      if (uploaded != null && identical(uploaded.$1, screenshot)) {
        path = uploaded.$2;
      } else {
        final user = _userId?.call();
        final upload = _upload;
        if (user == null || upload == null) return FeedbackOutcome.failed;
        if (screenshot.length > maxScreenshotBytes) {
          return FeedbackOutcome.invalid;
        }
        path = '$user/${const Uuid().v4()}.jpg';
        try {
          await upload(path, screenshot).timeout(timeout);
        } on StorageException catch (error) {
          // The policy's 10 a day.
          return error.statusCode == '403'
              ? FeedbackOutcome.limit
              : FeedbackOutcome.failed;
        } catch (_) {
          return FeedbackOutcome.failed;
        }
        _uploaded = (screenshot, path);
      }
    }
    final outcome = await _send(
      kind.wire,
      details: details,
      screenshotPath: path,
    );
    if (outcome == FeedbackOutcome.sent) _uploaded = null;
    return outcome;
  }

  /// [answers]: SurveyAnswers.toJson, never empty.
  Future<FeedbackOutcome> survey(Map<String, Object> answers) =>
      _send('survey', details: '', answers: answers);

  Future<FeedbackOutcome> _send(
    String kind, {
    required String details,
    Map<String, Object>? answers,
    String? screenshotPath,
  }) async {
    final words = details.trim();
    try {
      await _rpc('send_app_feedback', {
        'p_kind': kind,
        'p_details': words.isEmpty ? null : words,
        'p_answers': answers,
        if (screenshotPath != null) 'p_screenshot_path': screenshotPath,
        'p_app_version': AppConstants.appVersion,
        'p_platform': switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'ios',
          TargetPlatform.android => 'android',
          _ => 'other',
        },
      }).timeout(timeout);
      return FeedbackOutcome.sent;
    } on PostgrestException catch (error) {
      if (error.message.startsWith('feedback:limit')) {
        return FeedbackOutcome.limit;
      }
      if (error.message.startsWith('feedback:invalid')) {
        return FeedbackOutcome.invalid;
      }
      return FeedbackOutcome.failed;
    } catch (_) {
      return FeedbackOutcome.failed;
    }
  }
}

final feedbackServiceProvider = Provider<FeedbackService>(
  (ref) => FeedbackService(
    (fn, params) => Supabase.instance.client.rpc(fn, params: params),
    upload:
        (path, bytes) => Supabase.instance.client.storage
            .from('feedback-screenshots')
            .uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            ),
    userId: () => Supabase.instance.client.auth.currentUser?.id,
  ),
);
