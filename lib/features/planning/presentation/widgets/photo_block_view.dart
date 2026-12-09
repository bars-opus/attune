import 'package:attune/core/widgets/photo_source_sheet.dart';
import 'dart:typed_data';
import 'package:gap/gap.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/media/stacked_media_cards.dart';
import 'package:attune/features/chat/domain/services/chat_image_preparer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_compress/video_compress.dart';
import 'package:attune/app/routing/app_router.dart' show VideoTrimRouteArgs;
import 'package:attune/features/chat/domain/services/chat_video_preparer.dart';
import 'package:attune/features/chat/presentation/widgets/video_message_player.dart';
import 'package:attune/features/chat/presentation/widgets/video_prepare_progress_dialog.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/planning_error.dart';
import '../../data/planning_media.dart' show PlanningPhotoLinkFailed, PlanningPreparedVideo;
import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import 'planning_info_note.dart';

const _maxPhotos = 10;

/// A date night's photo block (102600): the night's memories.
const planningMemoriesTitle = 'Memories';

/// Photos ready to upload, and how many of those picked couldn't be used.
typedef PlanningPickedPhotos = ({List<Uint8List> photos, int rejected});

/// Picks up to [limit] photos (several from the library, one from the
/// camera) and re-encodes each to a JPEG with EXIF and GPS removed. Empty
/// when the person cancels.
typedef PlanningPhotoPicker = Future<PlanningPickedPhotos> Function(ImageSource source, int limit);

/// A provider so tests can stand in for the camera and gallery.
final planningPhotoPickerProvider = Provider<PlanningPhotoPicker>((ref) => (source, limit) async {
      final picker = ImagePicker();
      // The library's multi-pick needs room for at least two.
      final files = source == ImageSource.gallery && limit > 1
          ? await picker.pickMultiImage(limit: limit)
          : [if (await picker.pickImage(source: source) case final one?) one];
      final photos = <Uint8List>[];
      var rejected = 0;
      for (final f in files.take(limit)) {
        try {
          photos.add(await (await const ChatImagePreparer().prepare(f.path)).file.readAsBytes());
        } on ChatImageRejected {
          rejected++;
        }
      }
      return (photos: photos, rejected: rejected);
    });

/// Picks one video (library or camera), trims it to chat's 3 minutes and
/// compresses it with a poster (chat's pipeline). Null when put away or
/// unusable (said here). A provider so tests stand in for the phone.
/// [anchor] is the tapped button (its glass menu grows from there).
typedef PlanningVideoPicker = Future<PlanningPreparedVideo?> Function(BuildContext context, Rect? anchor);

final planningVideoPickerProvider = Provider<PlanningVideoPicker>((ref) => (context, anchor) async {
      final source = await showPhotoSourceSheet(context, video: true, anchor: anchor);
      if (source == null || !context.mounted) return null;
      final picked = await ImagePicker().pickVideo(source: source, maxDuration: ChatVideoPreparer.maxDuration);
      if (picked == null || !context.mounted) return null;
      int? ms;
      try {
        ms = (await VideoCompress.getMediaInfo(picked.path)).duration?.round();
      } catch (_) {}
      if (!context.mounted) return null;
      if (ms == null) {
        context.showWarningSnackbar("That video couldn't be read. Try a different one.");
        return null;
      }
      final window = await context.pushNamed<({Duration start, Duration end})>(
        'videoTrim',
        extra: VideoTrimRouteArgs(sourcePath: picked.path, sourceDuration: Duration(milliseconds: ms)),
      );
      if (window == null || !context.mounted) return null;
      try {
        final v = await VideoPrepareProgressDialog.show(context,
            localPath: picked.path, trimStart: window.start, trimEnd: window.end);
        final poster = await v.thumbnailFile.readAsBytes();
        try {
          v.thumbnailFile.deleteSync();
        } catch (_) {}
        return PlanningPreparedVideo(
          file: v.file,
          poster: poster,
          durationMs: v.durationMs,
          width: v.width,
          height: v.height,
        );
      } on ChatVideoRejected catch (e) {
        if (context.mounted) context.showWarningSnackbar(planningVideoRejectedMessage(e.code));
        return null;
      }
    });

/// What to say when a video couldn't be used.
String planningVideoRejectedMessage(String code) => switch (code) {
      'media_too_large' => 'That video is too big. Try a shorter one.',
      'media_too_long' => 'Videos can be up to 3 minutes. Trim it a little shorter.',
      'media_type_unsupported' => "That video type can't be used. Try another.",
      _ => "That video couldn't be used. Try another.",
    };

/// Adds one video to [block] (a photo block in the plan; a trip's Cover
/// stays photos only). [onBusy] runs once it is ready and uploading.
Future<void> addPlanningVideo(
  BuildContext context,
  WidgetRef ref,
  PlanningEntryArgs args,
  PlanningBlock block, {
  VoidCallback? onBusy,
  Rect? anchor,
}) async {
  final ctl = ref.read(planningEntryProvider(args).notifier);
  final video = await ref.read(planningVideoPickerProvider)(context, anchor);
  if (video == null || !context.mounted) return;
  onBusy?.call();
  try {
    await ctl.addVideo(block.id, video);
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Adds photos from the phone to [block] (owner 2026-12-07: shared by the
/// block and a Trips cover's camera button). [onProgress] hears (which
/// one, of how many) while several upload. Returns once done; errors are
/// shown here.
Future<void> addPlanningPhotos(
  BuildContext context,
  WidgetRef ref,
  PlanningEntryArgs args,
  PlanningBlock block, {
  void Function(int n, int of)? onBusy,
  Rect? anchor,
}) async {
  // Taken up front: the picker and re-encode can outlast this screen.
  final ctl = ref.read(planningEntryProvider(args).notifier);
  final pick = ref.read(planningPhotoPickerProvider);
  final source = await showPhotoSourceSheet(context, anchor: anchor);
  if (source == null || !context.mounted) return;
  final room = _maxPhotos - block.photoPaths.length;
  onBusy?.call(0, 0);
  try {
    final picked = await pick(source, room);
    // One after another, in the order picked, so they stack in that order.
    for (var i = 0; i < picked.photos.length; i++) {
      if (picked.photos.length > 1) onBusy?.call(i + 1, picked.photos.length);
      await ctl.addPhoto(block.id, picked.photos[i]);
    }
    if (picked.rejected > 0 && context.mounted) {
      context.showWarningSnackbar(picked.rejected == 1
          ? "A photo couldn't be used. Try JPEG or PNG."
          : "${picked.rejected} photos couldn't be used. Try JPEG or PNG.");
    }
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// A photo from a web address (owner 2026-12-07): a Pinterest pin, a
/// travel page or an image's own address. The server fetches it, keeps a
/// re-encoded copy (no one's phone loads the site) and adds it to [block].
/// [onBusy] runs once the address is given and the fetch starts.
Future<void> addPlanningPhotoFromLink(
  BuildContext context,
  WidgetRef ref,
  PlanningEntryArgs args,
  PlanningBlock block, {
  VoidCallback? onBusy,
}) async {
  final ctl = ref.read(planningEntryProvider(args).notifier);
  final raw = await askPlanningText(
    context,
    title: 'Add from a link',
    label: 'Web address',
    hint: 'A Pinterest pin, a page or an image',
    maxLength: 2048,
    keyboardType: TextInputType.url,
    validator: planningUrlError,
  );
  if (raw == null || !context.mounted) return;
  final url = normalizePlanningUrl(raw);
  if (url == null) {
    showPlanningError(context, const PlanningInvalidInput('url'));
    return;
  }
  onBusy?.call();
  try {
    await ctl.addPhotoFromLink(block.id, url);
  } on PlanningPhotoLinkFailed catch (e) {
    if (context.mounted) context.showWarningSnackbar(planningPhotoLinkMessage(e.code));
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Removes [path] from [blockId] once confirmed. True when removed.
Future<bool> removePlanningPhoto(
  BuildContext context,
  WidgetRef ref,
  PlanningEntryArgs args,
  String blockId,
  String path,
) async {
  final ok = await planningConfirm(context,
      title: planningIsVideoPath(path) ? 'Remove this video?' : 'Remove this photo?',
      message: 'It is removed for both of you.', confirmText: 'Remove', destructive: true);
  if (!ok || !context.mounted) return false;
  try {
    await ref.read(planningEntryProvider(args).notifier).removePhoto(blockId, path);
    return true;
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
    return false;
  }
}

/// The full-screen viewer for [block]'s photos, open at [index].
Future<void> openPlanningPhotos(BuildContext context, PlanningEntryArgs args, PlanningBlock block, int index) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _PhotoViewer(args: args, block: block, index: index),
    ));

/// Up to 10 photos, private to the couple. Each is re-encoded to JPEG on
/// the device (EXIF and GPS stripped) before it is uploaded.
class PhotoBlockView extends ConsumerStatefulWidget {
  const PhotoBlockView({super.key, required this.args, required this.block, this.menu});
  final PlanningEntryArgs args;
  final PlanningBlock block;

  /// The block's options menu, at the end of the heading row.
  final Widget? menu;

  @override
  ConsumerState<PhotoBlockView> createState() => _PhotoBlockViewState();
}

class _PhotoBlockViewState extends ConsumerState<PhotoBlockView> {
  bool _busy = false;

  /// While several upload: (which one, of how many).
  (int, int)? _progress;

  /// While a photo from a link is being fetched.
  bool _fromLink = false;

  /// While a video uploads.
  bool _video = false;

  // [anchor]: the tapped button; this State's context stays the one for
  // snackbars, as the buttons go once the block is full.
  Future<void> _addVideo(Rect? anchor) async {
    try {
      await addPlanningVideo(context, ref, widget.args, widget.block, anchor: anchor, onBusy: () {
        if (mounted) {
          setState(() {
            _busy = true;
            _video = true;
          });
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _video = false;
        });
      }
    }
  }

  Future<void> _add(Rect? anchor) async {
    try {
      await addPlanningPhotos(context, ref, widget.args, widget.block, anchor: anchor,
          onBusy: (n, of) {
            if (mounted) {
              setState(() {
                _busy = true;
                _progress = of > 1 ? (n, of) : null;
              });
            }
          });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _addFromLink() async {
    try {
      await addPlanningPhotoFromLink(context, ref, widget.args, widget.block,
          onBusy: () {
            if (mounted) {
              setState(() {
                _busy = true;
                _fromLink = true;
              });
            }
          });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _fromLink = false;
        });
      }
    }
  }

  Future<void> _open(int index) => openPlanningPhotos(context, widget.args, widget.block, index);

  @override
  Widget build(BuildContext context) {
    final paths = widget.block.photoPaths;
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(widget.block.title ?? 'Photos', style: Theme.of(context).textTheme.titleMedium)),
        if (widget.menu != null) widget.menu!,
      ]),
      const Gap(Spacing.sm),
      if (paths.isNotEmpty)
        // The app's stacked-photos look, the same as a chat album.
        Semantics(
          label: '${planningMediaCount(paths)}. '
              '${paths.length > 1 ? 'Swipe to browse. ' : ''}Double tap to open.',
          child: StackedMediaCards(
            itemCount: paths.length,
            itemKey: (i) => paths[i],
            // A video shows its poster with a play badge (102700).
            itemBuilder: (_, i) => planningIsVideoPath(paths[i])
                ? Stack(fit: StackFit.expand, children: [
                    PlanningStoredImage(path: planningPosterPath(paths[i])),
                    Center(
                      key: ValueKey('planning-video-badge-${paths[i]}'),
                      child: const CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                      ),
                    ),
                  ])
                : PlanningStoredImage(path: paths[i]),
            borderColor: scheme.surfaceContainerHighest,
            backColor: scheme.surfaceContainerHighest,
            // The other photos peek out beneath the front one.
            peekBehind: true,
            onTap: _open,
          ),
        ),
      if (_busy)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.sm),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_progress case (final n, final of)) ...[
              Text('Adding $n of $of', style: Theme.of(context).textTheme.bodySmall),
              const Gap(Spacing.xs),
            ] else if (_video) ...[
              Text('Adding the video…', style: Theme.of(context).textTheme.bodySmall),
              const Gap(Spacing.xs),
            ] else if (_fromLink) ...[
              Text('Getting the picture…', style: Theme.of(context).textTheme.bodySmall),
              const Gap(Spacing.xs),
            ],
            LinearProgressIndicator(value: _progress == null ? null : _progress!.$1 / _progress!.$2),
          ]),
        ),
      if (paths.length < _maxPhotos)
        // From the phone, or from a link (owner 2026-12-07).
        Wrap(children: [
          Builder(
            builder: (b) => TextButton.icon(
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Add photos'),
              onPressed: _busy ? null : () => _add(globalRectOf(b)),
            ),
          ),
          Builder(
            builder: (b) => TextButton.icon(
              icon: const Icon(Icons.videocam_outlined),
              label: const Text('Add a video'),
              onPressed: _busy ? null : () => _addVideo(globalRectOf(b)),
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.add_link_rounded),
            label: const Text('Add from a link'),
            onPressed: _busy ? null : _addFromLink,
          ),
        ]),
      // A date night's Memories, still empty: what goes here (owner 2026-12-07).
      if (paths.isEmpty && !_busy && widget.block.title == planningMemoriesTitle)
        Padding(
          key: const ValueKey('planning-memories-note'),
          padding: const EdgeInsets.only(top: Spacing.sm),
          child: const PlanningInfoNote(text: planningMemoriesNote),
        ),
    ]);
  }
}

/// A file from planning-media, through a short-lived signed URL; cached by
/// path so a re-signed URL does not download it again.
class PlanningStoredImage extends ConsumerWidget {
  const PlanningStoredImage({super.key, required this.path, this.fit = BoxFit.cover, this.borderRadius = BorderRadiusTokens.smAll});
  final String path;
  final BoxFit fit;

  /// Its corners; a Trips cover runs edge to edge with none.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(planningSignedUrlProvider(path)).valueOrNull;
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(color: scheme.surfaceContainerHighest);
    return ClipRRect(
      borderRadius: borderRadius,
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              cacheKey: path,
              fit: fit,
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) =>
                  Container(color: scheme.surfaceContainerHighest, child: Icon(Icons.broken_image_outlined, color: scheme.outline)),
            ),
    );
  }
}

class _PhotoViewer extends ConsumerStatefulWidget {
  const _PhotoViewer({required this.args, required this.block, required this.index});
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final int index;

  @override
  ConsumerState<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends ConsumerState<_PhotoViewer> {
  late final _page = PageController(initialPage: widget.index);
  late int _current = widget.index;
  List<String> get _paths => widget.block.photoPaths;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    final removed = await removePlanningPhoto(context, ref, widget.args, widget.block.id, _paths[_current]);
    if (removed && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final video = planningIsVideoPath(_paths[_current]);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_current + 1} of ${_paths.length}'),
        actions: [
          IconButton(
            tooltip: video ? 'Remove video' : 'Remove photo',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _remove,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _page,
        itemCount: _paths.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (_, i) => planningIsVideoPath(_paths[i])
            ? _VideoPage(path: _paths[i], meta: widget.block.videoMeta(_paths[i]))
            : InteractiveViewer(child: Center(child: PlanningStoredImage(path: _paths[i], fit: BoxFit.contain))),
      ),
    );
  }
}

/// A video in the viewer: chat's player, poster first, play on tap; a
/// lapsed link is signed again.
class _VideoPage extends ConsumerWidget {
  const _VideoPage({required this.path, required this.meta});
  final String path;
  final PlanningVideoMeta? meta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(planningSignedUrlProvider(path)).valueOrNull;
    final poster = ref.watch(planningSignedUrlProvider(planningPosterPath(path))).valueOrNull;
    // Still signing the link: its poster, no spinner (the workspaces' rule).
    if (url == null) {
      return Center(child: PlanningStoredImage(path: planningPosterPath(path), fit: BoxFit.contain));
    }
    return Center(
      child: VideoMessagePlayer(
        messageId: 'planning:$path',
        videoUrl: url,
        thumbnailUrl: poster,
        durationMs: meta?.durationMs ?? 0,
        width: meta?.width ?? 0,
        height: meta?.height ?? 0,
        onRequestFreshUrl: () async {
          ref.invalidate(planningSignedUrlProvider(path));
          try {
            return await ref.read(planningSignedUrlProvider(path).future);
          } catch (_) {
            return null;
          }
        },
      ),
    );
  }
}

/// "3 photos", "1 video", "2 photos and 1 video": what a stack holds.
String planningMediaCount(List<String> paths) {
  final videos = paths.where(planningIsVideoPath).length;
  final photos = paths.length - videos;
  String n(int c, String one) => '$c ${c == 1 ? one : '${one}s'}';
  if (videos == 0) return n(photos, 'photo');
  if (photos == 0) return n(videos, 'video');
  return '${n(photos, 'photo')} and ${n(videos, 'video')}';
}

/// What to say when a photo from a link wasn't added.
String planningPhotoLinkMessage(String code) => switch (code) {
  'limit_reached' => 'This holds up to 10 photos. Remove one to add another.',
  'rate_limited' => 'Too many links at once. Try again in a minute.',
  'too_large' || 'image_too_big' => 'That picture is too big. Try a smaller one.',
  'not_found' => 'This photo block was removed.',
  // The app's own wording for these (planning_error.dart).
  'inactive' => 'Planning is closed for this relationship.',
  'unauthenticated' => 'Please sign in again to keep planning.',
  'still_working' => "Still getting it. It'll appear here if it works.",
  // The link was read but held no usable picture.
  'no_image' => "Couldn't find a picture at that link. Try the image's own address.",
  // Anything else (the server unreachable, not updated, a fault): not the
  // link's fault, so don't send them hunting for another address.
  _ => "Couldn't add that photo right now. Try again in a moment.",
};
