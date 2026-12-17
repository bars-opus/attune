import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/stories/data/story_outbox_record.dart';
import 'package:attune/features/stories/data/story_repository.dart';
import 'package:attune/features/stories/domain/captured_media.dart';

/// Why a take could not be shared (01 #20): one plain sentence per
/// preparer rejection code (chat_video_preparer.dart / capture_image_
/// preparer.dart / the pipeline), never the code itself.
String storyPrepareFailureMessage(
  AppLocalizations l,
  String code,
  CapturedMediaType type,
) {
  final kind = _kind(type);
  return switch (code) {
    'media_too_long' => l.stories_prepTooLong,
    'media_too_short' => l.stories_prepTooShort,
    'media_too_large' ||
    'media_dimensions_excessive' ||
    'media_compress_failed' => l.stories_prepCouldntPrepare(kind),
    'media_missing' || 'media_empty' => l.stories_prepNotSavedTry(kind),
    'media_decode_failed' ||
    'media_type_unsupported' => l.stories_prepCouldntRead(kind),
    'thumbnail_failed' ||
    'thumbnail_frame_failed' => l.stories_prepCouldntPrepare(kind),
    'not_saved' => l.stories_prepCouldntSave(kind),
    'place_dropped' => l.stories_placeDropped,
    'signed_out' => l.stories_signInToShare,
    _ => l.stories_couldNotPost,
  };
}

/// "photo" or "video": the word the sentences pick their wording by.
String _kind(CapturedMediaType type) =>
    type == CapturedMediaType.image ? 'photo' : 'video';

/// A transient prepare failure while the take is still on the review: the
/// take was kept, so the person can tap Share again (batch-7 review I3).
String storyPrepareRetryMessage(AppLocalizations l, CapturedMediaType type) =>
    l.stories_retryPrepare(_kind(type));

/// The rings-row line for a take whose camera had gone when it failed
/// (Task 16's notice). `place_dropped` is the one notice for a story that
/// WAS shared; an unexpected code never reaches the person as a code or a
/// vague "that could not be posted".
String storyPostNoticeMessage(
  AppLocalizations l,
  String code,
  CapturedMediaType type,
) {
  final kind = _kind(type);
  // Every notice but place_dropped is raised after the pipeline deleted the
  // take, so nothing is left to "try again" (final review #3): the reason,
  // then what the person can do now. The on-camera snackbars keep "Try
  // again", which there means retake.
  return switch (code) {
    'place_dropped' => l.stories_noticePlaceDropped,
    'media_too_long' => l.stories_noticeTooLong,
    'media_too_short' => l.stories_noticeTooShort,
    'media_too_large' ||
    'media_dimensions_excessive' ||
    'media_compress_failed' ||
    'thumbnail_failed' ||
    'thumbnail_frame_failed' => l.stories_noticePrepared(kind),
    'media_missing' || 'media_empty' => l.stories_noticeNotSaved(kind),
    'media_decode_failed' ||
    'media_type_unsupported' => l.stories_noticeUnreadable(kind),
    'not_saved' => l.stories_noticeNotSavedAfter(kind),
    _ => l.stories_noticeOther(kind),
  };
}

/// What a dead outbox record says, and whether Retry can help (01 #20).
({String message, bool canRetry}) storyOutboxFailureCopy(
  AppLocalizations l,
  String? code,
  CapturedMediaType type,
) {
  final kind = _kind(type);
  return switch (code) {
    StoryErrorCodes.mediaMissing => (
      message: l.stories_outMissing(kind),
      canRetry: false,
    ),
    StoryErrorCodes.mediaTooLarge => (
      message: l.stories_outTooLarge(kind),
      canRetry: false,
    ),
    StoryErrorCodes.mediaTypeRejected => (
      message: l.stories_outRejected(kind),
      canRetry: false,
    ),
    'FORBIDDEN' => (message: l.stories_outForbidden, canRetry: false),
    'INVALID_INPUT' => (message: l.stories_outInvalid(kind), canRetry: false),
    StoryErrorCodes.mediaLinkTooSlow => (
      message: l.stories_outSlow(kind),
      canRetry: true,
    ),
    'UNAUTHORIZED' => (message: l.stories_outSignIn, canRetry: true),
    _ => (message: l.stories_outDefault, canRetry: true),
  };
}

/// Offline-class failures a `finalizing` row may run up before the person
/// is offered Discard (final review #3d). They never strike, so without
/// this a persistent transport fault on finalize had no way out.
const int storyFinalizingExitAfterAttempts = 5;

/// A `finalizing` row whose finalize keeps failing offline: the post may
/// already exist, so it is never cancelled, but past
/// [storyFinalizingExitAfterAttempts] the person may Discard it.
bool storyFinalizingMayBeStuck(StoryOutboxRecord record) {
  final code = record.lastErrorCode;
  return record.state == StoryOutboxState.finalizing &&
      record.attempts >= storyFinalizingExitAfterAttempts &&
      code != null &&
      switch (StoryApiError.kindForCode(code)) {
        StoryFailureKind.offline || StoryFailureKind.rateLimited => true,
        _ => false,
      };
}

/// The pending line under the ring.
String storyPendingStatus(AppLocalizations l, StoryOutboxRecord record) {
  if (storyFinalizingMayBeStuck(record)) {
    return l.stories_pendingStuck;
  }
  final code = record.lastErrorCode;
  final waiting =
      code != null &&
      record.nextAttemptAt != null &&
      switch (StoryApiError.kindForCode(code)) {
        StoryFailureKind.offline || StoryFailureKind.rateLimited => true,
        _ => false,
      };
  return waiting
      ? l.stories_pendingWaiting
      : l.stories_posting;
}
