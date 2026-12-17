import 'dart:io';

import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_placeholder.dart';
import 'package:attune/features/chat/presentation/widgets/chat_cached_picture.dart';
import 'package:attune/features/chat/presentation/widgets/message_status_rule.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Full-screen, swipeable image gallery — tapping any image bubble in chat,
/// or a thumbnail in ChatMediaScreen's Images tab, opens this at that
/// image's position. Pinch/double-tap to zoom the current image, swipe
/// left/right to move between every OTHER image message in the set (order
/// and filtering are the caller's responsibility — see [images]). Reached
/// via the 'imageViewer' named route (registered in app_router.dart),
/// which takes an ImageViewerRouteArgs via `extra` and returns the
/// tapped-through message's id as a typed pop result.
///
/// "Go to message" pops with the current image's message id. The two
/// callers handle that pop result differently: chat_screen.dart is already
/// on ChatScreen, so it just jump-scrolls in place; chat_media_screen.dart
/// pops itself too and pushes a fresh ChatScreen with that id, since it's
/// reached from Chat Settings, not from an open chat.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  /// Every image message in the conversation, in chronological (oldest to
  /// newest) order — already filtered to hasImage entries by the caller.
  final List<Message> images;

  /// Index into [images] of the image that was tapped to open this screen.
  final int initialIndex;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          AppLocalizations.of(context)!.chat_positionOf(_currentIndex + 1, widget.images.length),
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final message = widget.images[index];
                return _ZoomableImage(message: message);
              },
            ),
          ),
          SafeArea(
            top: false,
            child: TextButton(
              onPressed: () => context.pop(widget.images[_currentIndex].id),
              child: Text(
                AppLocalizations.of(context)!.chat_goToMessage,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One page of the gallery — pinch-to-zoom / double-tap-to-zoom via
/// InteractiveViewer, resolving the same way MessageBubble's thumbnail
/// does (local file first, else on-demand signed URL via ResolvedMediaUrl).
class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({required this.message});

  final Message message;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage>
    with SingleTickerProviderStateMixin {
  final _transformationController = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDetails = details;
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
      return;
    }
    final position = _doubleTapDetails?.localPosition ?? Offset.zero;
    // Zoom in 2.5x centered on the double-tap point.
    _transformationController.value =
        Matrix4.identity()
          ..translate(-position.dx * 1.5, -position.dy * 1.5)
          ..scale(2.5);
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final localPath = message.localMediaPath;
    final playableLocalPath =
        localPath != null && File(localPath).existsSync() ? localPath : null;
    final bubbleDecode = thumbnailDecodeSize(
      displayPx: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
      mediaWidth: message.mediaWidth,
      mediaHeight: message.mediaHeight,
    );
    return GestureDetector(
      onDoubleTapDown: _handleDoubleTapDown,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1.0,
        maxScale: 5.0,
        child: Center(
          // Keyed on clientMessageId — the same identity MessageBubble's
          // chat thumbnail tags its own Hero with, so a push from there
          // flies its thumbnail into this full image. ChatMediaScreen's
          // grid tiles don't carry a matching Hero (out of scope for
          // now), so a push from there is just a normal, un-animated
          // route change — Hero only activates when both ends of a
          // navigation carry the same tag.
          child: Hero(
            tag: message.clientMessageId,
            // No spinner and no shimmer (owner 2026-12-12). Underneath: the
            // very picture the chat bubble drew (same source, same decode
            // size), so it is usually already in memory and the Hero lands
            // on it; else the photo's own blur. On top: the full picture,
            // fading in over it once it is here.
            child: SizedBox.expand(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ChatCachedPicture(
                    mediaKey: message.mediaKey,
                    localPath: playableLocalPath,
                    signedUrl: message.signedMediaUrl,
                    decodeWidth: bubbleDecode.width,
                    decodeHeight: bubbleDecode.height,
                    fit: BoxFit.contain,
                    retryOnTap: false,
                    placeholder: _ViewerBlur(message: message),
                    error: const SizedBox.shrink(),
                  ),
                  ChatCachedPicture(
                    mediaKey: message.mediaKey,
                    localPath: playableLocalPath,
                    signedUrl: message.signedMediaUrl,
                    fit: BoxFit.contain,
                    retryLabel: AppLocalizations.of(context)!.chat_photoRetry,
                    placeholder: const SizedBox.shrink(),
                    error: const _ViewerError(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo's own colours, blurred, in its shape, while nothing of it is
/// here yet. Nothing at all when it has no code (black, like before).
class _ViewerBlur extends StatelessWidget {
  const _ViewerBlur({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final w = message.mediaWidth;
    final h = message.mediaHeight;
    if (message.mediaBlurhash == null || w == null || h == null) {
      return const SizedBox.shrink();
    }
    if (w <= 0 || h <= 0) return const SizedBox.shrink();
    return Center(
      child: AspectRatio(
        aspectRatio: w / h,
        child: ChatBlurPlaceholder(
          blurHash: message.mediaBlurhash,
          fallback: const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _ViewerError extends StatelessWidget {
  const _ViewerError();

  @override
  Widget build(BuildContext context) {
    // A real tile, not a bare icon: it is the tap-to-retry target when the
    // photo cannot be signed, and carries the retry glyph in its corner.
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        color: Colors.white54,
        size: 64,
      ),
    );
  }
}
