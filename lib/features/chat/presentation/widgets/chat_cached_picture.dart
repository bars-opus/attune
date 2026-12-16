import 'dart:async';
import 'dart:io';

import 'package:attune/features/chat/domain/services/chat_poster_prewarmer.dart';
import 'package:attune/features/chat/presentation/widgets/resolved_media_url.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// A chat picture (a photo, or a video's poster) drawn from this phone
/// first (owner 2026-12-12).
///
/// In order: the sender's own file ([localPath]); the copy already in the
/// disk cache under [mediaKey] ([ChatPosterPrewarmer.readyPathFor]); and
/// only then a download through a signed link. A picture on this phone
/// therefore paints on its first frame with no network wait — coming back
/// to a chat shows its photos at once, the way WhatsApp and iMessage do.
///
/// [placeholder] fills the space while a picture loads; [error] is the
/// broken tile (a tap-to-retry button when [retryOnTap]).
class ChatCachedPicture extends ConsumerStatefulWidget {
  const ChatCachedPicture({
    super.key,
    required this.mediaKey,
    required this.localPath,
    required this.signedUrl,
    required this.placeholder,
    required this.error,
    this.width,
    this.height,
    this.decodeWidth,
    this.decodeHeight,
    this.fit = BoxFit.cover,
    this.retryOnTap = true,
    this.retryLabel,
    this.fadeIn = const Duration(milliseconds: 150),
  });

  final String? mediaKey;
  final String? localPath;
  final String? signedUrl;
  final Widget placeholder;
  final Widget error;
  final double? width;
  final double? height;

  /// In-memory decode size, so a 1600 px photo is never decoded whole for
  /// a small tile.
  final int? decodeWidth;
  final int? decodeHeight;
  final BoxFit fit;
  final bool retryOnTap;
  final String? retryLabel;
  final Duration fadeIn;

  @override
  ConsumerState<ChatCachedPicture> createState() =>
      _ChatCachedPictureState();
}

class _ChatCachedPictureState extends ConsumerState<ChatCachedPicture> {
  /// Set once the network path has painted the picture: a later cache path
  /// for the same picture must not swap it (that would blink it).
  bool _networkShown = false;

  /// Set once the file path has painted a frame: a later source (the
  /// sender's staging file handing over to its cached copy, a new decode
  /// size) keeps showing the picture instead of fading through the
  /// placeholder again (review 2026-12-12).
  bool _hadFrame = false;

  /// The file would not decode (a truncated or corrupt cache entry): the
  /// network path takes over.
  bool _fileFailed = false;

  /// The key already looked up on disk by this tile.
  String? _lookedUp;

  @override
  void initState() {
    super.initState();
    _lookUpOnDisk();
  }

  @override
  void didUpdateWidget(ChatCachedPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaKey != widget.mediaKey) {
      _networkShown = false;
      _hadFrame = false;
      _fileFailed = false;
      _lookUpOnDisk();
    }
  }

  /// A picture chat-open discovery has not reached (or a surface outside
  /// the chat list): look on disk before waiting on a signed link. When it
  /// is there, [ChatPosterPrewarmer.readyPaths] rebuilds this tile.
  void _lookUpOnDisk() {
    final key = widget.mediaKey;
    if (key == null || key == _lookedUp) return;
    if (_existing(widget.localPath) != null) return;
    if (ChatPosterPrewarmer.readyPathFor(key) != null) return;
    _lookedUp = key;
    try {
      unawaited(ref.read(chatPosterPrewarmerProvider).discover(key));
    } catch (_) {
      // No store on this host: the signed link still works.
    }
  }

  static String? _existing(String? path) {
    if (path == null || path.isEmpty) return null;
    return File(path).existsSync() ? path : null;
  }

  /// The provider the network path decodes into, at this tile's size.
  /// Its cache identity is the storage key and size, never the URL.
  ImageProvider _networkProvider(String url) => ResizeImage.resizeIfNeeded(
    widget.decodeWidth,
    widget.decodeHeight,
    CachedNetworkImageProvider(url, cacheKey: widget.mediaKey),
  );

  /// The network-decoded picture, when it is already in memory from earlier
  /// this session: drawn from there, at once, rather than decoding the disk
  /// copy again (a received photo first shown from the network).
  ImageProvider? _networkInMemory() {
    if (widget.mediaKey == null) return null;
    final provider = _networkProvider('');
    Object? key;
    provider
        .obtainKey(ImageConfiguration.empty)
        .then((value) => key = value);
    // Both providers answer synchronously; anything else is a miss.
    if (key == null) return null;
    return PaintingBinding.instance.imageCache.containsKey(key!)
        ? provider
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ChatPosterPrewarmer.readyPaths,
      builder: (context, _) {
        final own = _existing(widget.localPath);
        if (own != null && !_fileFailed) return _fromFile(own);
        final inMemory = _networkShown ? null : _networkInMemory();
        if (inMemory != null) return _picture(inMemory);
        final path =
            _networkShown || _fileFailed
                ? null
                : ChatPosterPrewarmer.readyPathFor(widget.mediaKey);
        if (path != null) return _fromFile(path);
        return _fromNetwork();
      },
    );
  }

  Widget _picture(ImageProvider image) => Image(
    image: image,
    width: widget.width,
    height: widget.height,
    fit: widget.fit,
    gaplessPlayback: true,
    errorBuilder: (context, error, stackTrace) => widget.error,
  );

  Widget _fromFile(String path) {
    final FileImage file = FileImage(File(path));
    final ImageProvider image = ResizeImage.resizeIfNeeded(
      widget.decodeWidth,
      widget.decodeHeight,
      file,
    );
    return Image(
      image: image,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      // The sender's staging file handing over to its cached copy keeps
      // the picture up rather than blanking between the two.
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame != null) _hadFrame = true;
        // Already decoded (a chat re-opened this session), or already
        // shown once by this tile: straight in, no placeholder between.
        if (wasSynchronouslyLoaded || _hadFrame) return child;
        // Read from disk: the placeholder until the first frame, then a
        // short cross-fade that leaves only the picture.
        return AnimatedSwitcher(
          duration: widget.fadeIn,
          switchInCurve: Curves.easeOut,
          layoutBuilder:
              (current, previous) => Stack(
                fit: StackFit.passthrough,
                children: [
                  for (final p in previous) Positioned.fill(child: p),
                  if (current != null) current,
                ],
              ),
          child:
              frame == null
                  ? SizedBox(
                    key: const ValueKey('chat-picture-waiting'),
                    width: widget.width,
                    height: widget.height,
                    child: widget.placeholder,
                  )
                  : KeyedSubtree(
                    key: const ValueKey('chat-picture-ready'),
                    child: child,
                  ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        // A file that will not decode: fall back to the network copy.
        if (!_fileFailed && widget.mediaKey != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _fileFailed = true);
          });
          return widget.placeholder;
        }
        return widget.error;
      },
    );
  }

  Widget _fromNetwork() {
    final key = widget.mediaKey;
    return ResolvedMediaUrl(
      signedMediaUrl: widget.signedUrl,
      mediaKey: key,
      loading: widget.placeholder,
      error: widget.error,
      retryOnTap: widget.retryOnTap,
      retryLabel:
          widget.retryLabel ?? AppLocalizations.of(context)!.chat_photoRetry,
      builder:
          (context, url) => CachedNetworkImage(
            imageUrl: url,
            // The signed URL changes on every re-sign; the storage key is
            // stable, so this is the entry every later open hits.
            cacheKey: key,
            memCacheWidth: widget.decodeWidth,
            memCacheHeight: widget.decodeHeight,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            fadeInDuration: widget.fadeIn,
            placeholder: (context, url) => widget.placeholder,
            errorWidget: (context, url, error) => widget.error,
            imageBuilder: (context, provider) {
              _networkShown = true;
              // The same decode size OctoImage resolved (imageBuilder is
              // handed the unresized provider): never the 1600 px photo.
              return _picture(_networkProvider(url));
            },
          ),
    );
  }
}
