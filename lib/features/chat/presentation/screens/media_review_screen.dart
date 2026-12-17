import 'dart:io';
import 'dart:typed_data';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/services/chat_file_picker.dart';
import 'package:attune/features/chat/domain/services/chat_video_preparer.dart';
import 'package:attune/features/chat/presentation/widgets/chat_file_tile.dart';
import 'package:attune/features/chat/presentation/widgets/chat_text_field.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// One photo, video or document picked to send, with the part of a video
/// to send.
class ReviewedMedia {
  const ReviewedMedia.photo(this.path)
    : isVideo = false,
      document = null,
      duration = null,
      start = Duration.zero,
      end = Duration.zero;

  const ReviewedMedia.video(
    this.path, {
    required Duration this.duration,
    required this.start,
    required this.end,
  }) : isVideo = true,
       document = null;

  /// A document from the phone's files (owner 2026-12-12: reviewed, and
  /// captioned or not, as photos are).
  ReviewedMedia.document(ChatPickedFile this.document)
    : path = document.path,
      isVideo = false,
      duration = null,
      start = Duration.zero,
      end = Duration.zero;

  final String path;
  final bool isVideo;

  /// The document's name, type and size. Null for a photo or video.
  final ChatPickedFile? document;

  bool get isDocument => document != null;

  /// The whole video's length. Null for a photo.
  final Duration? duration;

  /// The part of a video that is sent.
  final Duration start;
  final Duration end;

  /// A video longer than the chat sends, until it is trimmed.
  bool get isCut => isVideo && end - start < duration!;

  ReviewedMedia withWindow(Duration start, Duration end) =>
      ReviewedMedia.video(path, duration: duration!, start: start, end: end);
}

/// What the review screen sends: the items left, in order, and the caption.
class MediaReviewResult {
  const MediaReviewResult(this.items, this.caption);

  final List<ReviewedMedia> items;
  final String caption;
}

/// Several photos and videos picked together, before they go (owner
/// 2026-12-11, as WhatsApp and iMessage do): swipe through them, take any
/// out, trim a video, add a caption, send. One photo or one video alone
/// keeps its own screen (ImageCaptionScreen, VideoTrimScreen). Documents,
/// one or several, are reviewed here too (owner 2026-12-12).
///
/// Returns null when the person backs out, or takes every item out.
class MediaReviewScreen extends StatefulWidget {
  const MediaReviewScreen({super.key, required this.items});

  final List<ReviewedMedia> items;

  @override
  State<MediaReviewScreen> createState() => _MediaReviewScreenState();
}

class _MediaReviewScreenState extends State<MediaReviewScreen> {
  late final List<ReviewedMedia> _items = [...widget.items];
  final _pages = PageController();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() =>
      Navigator.of(context).pop(MediaReviewResult(_items, _controller.text));

  void _remove() {
    if (_items.length == 1) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _items.removeAt(_index);
      _index = _index.clamp(0, _items.length - 1);
    });
    if (_pages.hasClients) _pages.jumpToPage(_index);
  }

  void _show(int index) {
    setState(() => _index = index);
    _pages.animateToPage(
      index,
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  Future<void> _trim(ReviewedMedia video) async {
    final window = await context.pushNamed<({Duration start, Duration end})>(
      'videoTrim',
      extra: VideoTrimRouteArgs(
        sourcePath: video.path,
        sourceDuration: video.duration!,
      ),
    );
    if (window == null || !mounted) return;
    final at = _items.indexOf(video);
    if (at < 0) return;
    setState(() => _items[at] = video.withWindow(window.start, window.end));
  }

  @override
  Widget build(BuildContext context) {
    final current = _items[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          tooltip: AppLocalizations.of(context)!.chat_cancel,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.chat_positionOf(_index + 1, _items.length),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          IconButton(
            key: const ValueKey('media-review-remove'),
            tooltip:
                current.isDocument
                    ? AppLocalizations.of(context)!.chat_removeDocument
                    : current.isVideo
                    ? AppLocalizations.of(context)!.chat_removeVideo
                    : AppLocalizations.of(context)!.chat_removePhoto,
            icon: const Icon(Icons.delete_outline),
            onPressed: _remove,
          ),
          // Always live: the photos, videos or documents are the message,
          // so an empty caption is the skip.
          TextButton(
            key: const ValueKey('media-review-send'),
            onPressed: _send,
            child: Text(AppLocalizations.of(context)!.chat_send, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _items.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final item = _items[i];
                  if (item.document case final document?) {
                    return _DocumentPage(
                      key: ValueKey('document-${item.path}'),
                      document: document,
                    );
                  }
                  return item.isVideo
                      ? _VideoPage(
                        key: ValueKey('video-${item.path}'),
                        video: item,
                        onTrim: () => _trim(item),
                      )
                      : _PhotoPage(key: ValueKey(item.path), path: item.path);
                },
              ),
            ),
            SizedBox(
              height: 64,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: _items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder:
                    (context, i) => _Thumb(
                      key: ValueKey('thumb-${_items[i].path}'),
                      item: _items[i],
                      selected: i == _index,
                      label: AppLocalizations.of(context)!.chat_positionOf(i + 1, _items.length),
                      onTap: () => _show(i),
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: ChatTextField(
                controller: _controller,
                focusNode: _focusNode,
                hintText: AppLocalizations.of(context)!.chat_addCaption,
                onSend: _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A document can't be previewed here: its type, name and size, as the
/// bubble will show them.
class _DocumentPage extends StatelessWidget {
  const _DocumentPage({super.key, required this.document});

  final ChatPickedFile document;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatFileBadge(fileName: document.name, scale: 2),
            const SizedBox(height: 20),
            Text(
              document.name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              chatFileDetails(document.name, document.sizeBytes),
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPage extends StatelessWidget {
  const _PhotoPage({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InteractiveViewer(
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          // The original, full size: decode it no wider than the screen.
          cacheWidth:
              (MediaQuery.sizeOf(context).width *
                      MediaQuery.devicePixelRatioOf(context))
                  .round(),
          errorBuilder: (_, _, _) => const _Unreadable(),
        ),
      ),
    );
  }
}

/// A video's first frame, its length, and Trim.
class _VideoPage extends StatelessWidget {
  const _VideoPage({super.key, required this.video, required this.onTrim});

  final ReviewedMedia video;
  final VoidCallback onTrim;

  @override
  Widget build(BuildContext context) {
    final sending = video.end - video.start;
    final over = video.duration! > ChatVideoPreparer.maxDuration;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: _Frame(
              path: video.path,
              at: video.start,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              const Icon(
                Icons.videocam_outlined,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  video.isCut
                      ? AppLocalizations.of(context)!.chat_videoCutLength(_clock(sending), _clock(video.duration!))
                      : _clock(sending),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              TextButton.icon(
                key: const ValueKey('media-review-trim'),
                onPressed: onTrim,
                icon: const Icon(
                  Icons.content_cut,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text(
                  AppLocalizations.of(context)!.chat_trim,
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        if (over && video.isCut && video.start == Duration.zero)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              AppLocalizations.of(context)!.chat_videoMaxLength(ChatVideoPreparer.maxDuration.inMinutes),
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.item,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final ReviewedMedia item;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final decode = (56 * MediaQuery.devicePixelRatioOf(context)).round();
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${item.isDocument
              ? AppLocalizations.of(context)!.chat_previewDocument
              : item.isVideo
              ? AppLocalizations.of(context)!.chat_previewVideo
              : AppLocalizations.of(context)!.chat_previewPhoto} $label',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 56,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? Colors.white : Colors.transparent,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (item.document case final document?)
                  ColoredBox(
                    color: const Color(0xFF1C1C1E),
                    child: Center(
                      child: ChatFileBadge(fileName: document.name, scale: 0.8),
                    ),
                  )
                else if (item.isVideo)
                  _Frame(path: item.path, at: item.start, fit: BoxFit.cover)
                else
                  Image.file(
                    File(item.path),
                    fit: BoxFit.cover,
                    cacheWidth: decode,
                    errorBuilder: (_, _, _) => const _Unreadable(),
                  ),
                if (item.isVideo)
                  const Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(
                        Icons.videocam,
                        color: Colors.white,
                        size: 14,
                        shadows: [Shadow(blurRadius: 4)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A frame of the video at [at], read once.
class _Frame extends StatefulWidget {
  const _Frame({required this.path, required this.at, required this.fit});

  final String path;
  final Duration at;
  final BoxFit fit;

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  late Future<Uint8List?> _bytes = _read();

  Future<Uint8List?> _read() async {
    try {
      return await VideoThumbnail.thumbnailData(
        video: widget.path,
        timeMs: widget.at.inMilliseconds,
        maxWidth: 720,
        quality: 80,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void didUpdateWidget(_Frame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path || oldWidget.at != widget.at) {
      _bytes = _read();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return snapshot.connectionState == ConnectionState.done
              ? const _Unreadable()
              : const ColoredBox(color: Color(0xFF1C1C1E));
        }
        return Image.memory(bytes, fit: widget.fit, gaplessPlayback: true);
      },
    );
  }
}

class _Unreadable extends StatelessWidget {
  const _Unreadable();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFF1C1C1E),
    child: Center(
      child: Icon(Icons.broken_image_outlined, color: Colors.white38),
    ),
  );
}

String _clock(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
