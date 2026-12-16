import 'package:attune/features/chat/data/repositories/chat_repository.dart';
import 'package:attune/features/chat/domain/services/chat_image_preparer.dart';

/// Uploads a photo added to a place (owner 2026-12-12: the photo travels in
/// the place message, not as a second bubble) and returns its storage key
/// for post_place_update's p_media_url. Throws when it can't, and then the
/// place isn't sent either.
typedef PlacePhotoUploader =
    Future<String> Function(String relationshipId, String localPath);

/// The real one: the chat's own photo path. [ChatImagePreparer] re-encodes
/// the picture (so its EXIF, a photo's exact coordinates among it, is gone)
/// within the 800KB image ceiling the server checks; then an image upload
/// slot for this space, then the upload.
PlacePhotoUploader chatPlacePhotoUploader(ChatRepository chat) => (
  relationshipId,
  localPath,
) async {
  final image = await const ChatImagePreparer().prepare(localPath);
  try {
    final intent = await chat.createMediaUploadIntent(
      relationshipId: relationshipId,
      mimeType: image.mimeType,
      mediaType: 'image',
    );
    await chat.uploadChatMedia(
      intent: intent,
      localPath: image.file.path,
      mimeType: image.mimeType,
    );
    return intent.storageKey;
  } finally {
    // The prepared copy is ours (the OS temp dir); the upload has it now.
    try {
      await image.file.delete();
    } catch (_) {}
  }
};
