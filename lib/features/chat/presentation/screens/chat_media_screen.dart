import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/entities/conversation.dart';
import 'package:attune/features/chat/domain/entities/message.dart';
import 'package:attune/features/chat/presentation/state/chat_state.dart';
import 'package:attune/features/chat/presentation/widgets/message_status_rule.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_placeholder.dart';
import 'package:attune/features/chat/presentation/widgets/chat_cached_picture.dart';
import 'package:attune/features/chat/presentation/widgets/voice_message_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Reached from Chat settings' "Media, docs and links" row. Five tabs —
/// Images/Videos use a GridView of thumbnails (tap opens the same
/// full-screen swipeable viewer used from the chat bubble); Audio, Links,
/// and Documents use a ListView of InfoRowWidget/VoiceMessagePlayer rows,
/// matching the design spec's grid-for-visual, list-for-everything-else
/// split. Links and Documents have no real data source yet (no link
/// detection, no file-sending — see chat_text_field.dart's Files stub), so
/// those two tabs render a friendly empty state rather than fake content.
class ChatMediaScreen extends ConsumerWidget {
  const ChatMediaScreen({super.key, required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        // title: const Text('Media, docs and links')
      ),
      body: TabsWithContent(
        showContent: true,
        initialIndex: 0,
        scrollable: true,
        tabs: [
          AppTabItem(
            label: AppLocalizations.of(context)!.chat_mediaImages,
            icon: Icons.image_outlined,
            content: _MediaGridTab(
              conversation: conversation,
              mediaType: 'image',
            ),
          ),
          AppTabItem(
            label: AppLocalizations.of(context)!.chat_mediaVideos,
            icon: Icons.videocam_outlined,
            content: _MediaGridTab(
              conversation: conversation,
              mediaType: 'video',
            ),
          ),
          AppTabItem(
            label: AppLocalizations.of(context)!.chat_mediaAudio,
            icon: Icons.mic_none_rounded,
            content: _AudioListTab(conversation: conversation),
          ),
          AppTabItem(
            label: AppLocalizations.of(context)!.chat_mediaLinks,
            icon: Icons.link,
            content: _EmptyMediaTab(icon: Icons.link, message: AppLocalizations.of(context)!.chat_mediaNoLinks),
          ),
          AppTabItem(
            label: AppLocalizations.of(context)!.chat_mediaDocuments,
            icon: Icons.insert_drive_file_outlined,
            content: _EmptyMediaTab(
              icon: Icons.insert_drive_file_outlined,
              message: AppLocalizations.of(context)!.chat_mediaNoDocuments,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fetches every message of [mediaType] ('image' or 'video') for
/// [conversation] and renders them as a 3-column thumbnail grid. Tapping a
/// tile opens the same full-screen viewer the chat bubble uses, seeded
/// with this tab's own filtered list (not the live chat's message list —
/// this screen has no ChatController subscription, just a one-shot fetch),
/// so swiping moves through media in THIS grid's order.
class _MediaGridTab extends ConsumerStatefulWidget {
  const _MediaGridTab({required this.conversation, required this.mediaType});

  final Conversation conversation;
  final String mediaType;

  @override
  ConsumerState<_MediaGridTab> createState() => _MediaGridTabState();
}

class _MediaGridTabState extends ConsumerState<_MediaGridTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late Future<List<Message>> _future = _fetch();

  Future<List<Message>> _fetch() {
    return ref
        .read(chatRepositoryProvider)
        .getMediaMessages(
          widget.conversation.relationshipId,
          mediaType: widget.mediaType,
        );
  }

  Future<void> _refresh() async {
    final next = _fetch();
    await next;
    if (mounted) setState(() => _future = next);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<Message>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              widget.mediaType == 'image'
                  ? AppLocalizations.of(context)!.chat_mediaImagesLoadFailed
                  : AppLocalizations.of(context)!.chat_mediaVideosLoadFailed,
            ),
          );
        }
        // rows come back newest-first (getMediaMessages' own ordering);
        // the viewer wants chronological order to swipe forward the same
        // direction as ImageViewerScreen/VideoViewerScreen's other call
        // site, so reverse here once rather than re-deriving per tap.
        final items = snapshot.data ?? const <Message>[];
        if (items.isEmpty) {
          return Center(
            child: Text(
              widget.mediaType == 'image' ? AppLocalizations.of(context)!.chat_mediaNoImages : AppLocalizations.of(context)!.chat_mediaNoVideos,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          );
        }
        final chronological = items.reversed.toList();

        return RefreshIndicator(
          onRefresh: _refresh,
          child: GridView.builder(
            padding: const EdgeInsets.all(2),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: chronological.length,
            itemBuilder: (context, index) {
              final message = chronological[index];
              return _MediaGridTile(
                message: message,
                onTap: () async {
                  final jumpToId =
                      widget.mediaType == 'image'
                          ? await context.pushNamed<String>(
                            'imageViewer',
                            extra: ImageViewerRouteArgs(
                              images: chronological,
                              initialIndex: index,
                            ),
                          )
                          : await context.pushNamed<String>(
                            'videoViewer',
                            extra: VideoViewerRouteArgs(
                              videos: chronological,
                              initialIndex: index,
                            ),
                          );
                  if (jumpToId != null && context.mounted) {
                    context.pop();
                    context.pushNamed(
                      'chatScreen',
                      queryParameters: {'jumpTo': jumpToId},
                      extra: widget.conversation,
                    );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _MediaGridTile extends StatelessWidget {
  const _MediaGridTile({required this.message, required this.onTap});

  final Message message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isVideo = message.mediaType == 'video';
    final fill = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
    final broken = Container(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
    // From this phone first, like the chat bubble (owner 2026-12-12): the
    // sender's own file, then the disk cache under the storage key, so a
    // picture already here paints at once with no link to sign. Videos
    // show their poster (media_thumbnail_url), never a decoded video frame.
    // Decoded at the tile's size: a full-size photo behind every tile adds
    // up fast.
    final thumbnail = LayoutBuilder(
      builder: (context, constraints) {
        final decode = thumbnailDecodeSize(
          displayPx:
              (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .round(),
          mediaWidth: message.mediaWidth,
          mediaHeight: message.mediaHeight,
        );
        return ChatCachedPicture(
          mediaKey: isVideo ? message.mediaThumbnailKey : message.mediaKey,
          localPath:
              isVideo ? message.localThumbnailPath : message.localMediaPath,
          signedUrl:
              isVideo ? message.signedThumbnailUrl : message.signedMediaUrl,
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          decodeWidth: decode.width,
          decodeHeight: decode.height,
          // Its own colours, blurred, until it lands.
          placeholder: ChatBlurPlaceholder(
            blurHash: message.mediaBlurhash,
            fallback: fill,
          ),
          error: broken,
          // A broken video poster still opens the video on tap; a broken
          // photo is the retry button.
          retryOnTap: !isVideo,
        );
      },
    );

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          thumbnail,
          if (message.mediaType == 'video')
            const Center(
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
        ],
      ),
    );
  }
}

/// Every audio message for [conversation], newest first, each rendered as
/// its real VoiceMessagePlayer (waveform + scrub + play) rather than a
/// static InfoRowWidget — the design spec's list-for-non-visual-media
/// still benefits from the real player here, same as the chat bubble.
class _AudioListTab extends ConsumerStatefulWidget {
  const _AudioListTab({required this.conversation});

  final Conversation conversation;

  @override
  ConsumerState<_AudioListTab> createState() => _AudioListTabState();
}

class _AudioListTabState extends ConsumerState<_AudioListTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final Future<List<Message>> _future = ref
      .read(chatRepositoryProvider)
      .getMediaMessages(widget.conversation.relationshipId, mediaType: 'audio');

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<Message>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(AppLocalizations.of(context)!.chat_mediaAudioLoadFailed));
        }
        final items = snapshot.data ?? const <Message>[];
        if (items.isEmpty) {
          return Center(
            child: Text(
              AppLocalizations.of(context)!.chat_mediaNoAudio,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final message = items[index];
            final audioUrl = message.localMediaPath ?? message.signedMediaUrl;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.yMMMd().add_jm().format(message.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                if (audioUrl != null)
                  VoiceMessagePlayer(
                    key: ValueKey(message.clientMessageId),
                    messageId: message.clientMessageId,
                    // Owned by this conversation, so leaving the chat stops
                    // it like any other of its notes.
                    ownerId: message.relationshipId,
                    // A realtime hard delete names only the server id.
                    serverMessageId: message.id,
                    // Played from ChatMediaCache when the bytes are on disk;
                    // otherwise this URL is downloaded there once (an
                    // expired token is re-signed by the cache).
                    mediaKey: message.mediaKey,
                    // Already resolved on this screen, so the resolver is
                    // just the value it holds.
                    resolveAudioUrl: () async => audioUrl,
                    durationMs: message.mediaDurationMs ?? 0,
                    waveform: message.waveform ?? const [],
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _EmptyMediaTab extends StatelessWidget {
  const _EmptyMediaTab({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: EmptyStateWidget(
      type: EmptyStateType.custom,
      icon: icon,
      title: message,
    ),
  );
}
