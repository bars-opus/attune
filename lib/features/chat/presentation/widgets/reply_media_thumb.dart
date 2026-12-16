import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_placeholder.dart';
import 'package:attune/features/chat/presentation/widgets/chat_cached_picture.dart';
import 'package:attune/features/chat/presentation/widgets/message_status_rule.dart';
import 'package:flutter/material.dart';

/// The photo or video being replied to, small, beside "Replying to…"
/// (owner 2026-12-11: the picture itself, not a type icon). A photo is
/// read from the same cache entry its bubble fills, a video shows its
/// poster with a small play mark; both from the phone's own copy while
/// still on their way out. Never a view-once video or a streak: those are
/// not previewed.
///
/// Decorative: the line beside it says "Photo", "Video" or the caption.
class ReplyMediaThumb extends StatelessWidget {
  const ReplyMediaThumb({
    super.key,
    required this.message,
    required this.fallback,
    this.size = 34,
    this.radius = 8,
  });

  final Message message;
  final double size;
  final double radius;

  /// Shown if it can't load: the type icon tile.
  final Widget fallback;

  /// Whether [message] has a picture a reply may show.
  static bool canShow(Message message) {
    if (message.isStreak || message.isViewOnce) return false;
    return message.hasImage ||
        message.mediaType == 'image' ||
        message.hasVideo ||
        message.mediaType == 'video';
  }

  bool get _isVideo => message.hasVideo || message.mediaType == 'video';

  @override
  Widget build(BuildContext context) {
    // Cover in a square: the side it is bound by, so a landscape picture
    // is never decoded shorter than the tile (review 2026-12-12).
    final decode = thumbnailDecodeSize(
      displayPx: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      mediaWidth: message.mediaWidth,
      mediaHeight: message.mediaHeight,
    );
    final video = _isVideo;
    final key = video ? message.mediaThumbnailKey : message.mediaKey;
    // From this phone first (own file, then the disk cache), then a
    // signed download (owner 2026-12-12).
    final image = ChatCachedPicture(
      mediaKey: key,
      localPath: video ? message.localThumbnailPath : message.localMediaPath,
      signedUrl: video ? message.signedThumbnailUrl : message.signedMediaUrl,
      width: size,
      height: size,
      decodeWidth: decode.width,
      decodeHeight: decode.height,
      // A calm fill while it loads; the type icon only if it can't.
      placeholder: ChatBlurPlaceholder(
        blurHash: message.mediaBlurhash,
        fallback: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
      error: fallback,
      retryOnTap: false,
      fadeIn: const Duration(milliseconds: 120),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (video)
                Center(
                  child: Container(
                    width: size * 0.5,
                    height: size * 0.5,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: size * 0.36,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
