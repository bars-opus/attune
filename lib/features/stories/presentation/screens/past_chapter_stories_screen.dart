// lib/features/stories/presentation/screens/past_chapter_stories_screen.dart
/// Download my data → "Your stories from past chapters" (stories Wave 5,
/// review 05 #3): an author's own stories from spaces that are paused or
/// have ended, with Delete all and per-story delete. Dates and kinds only:
/// Storage is closed at an ending, so there are no thumbnails, and nothing
/// here names the other person.
library;

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'dart:async';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/stories/data/past_story_chapters_repository.dart';
import 'package:attune/features/stories/data/story_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/app/text_scale_policy.dart';

/// 48 dp targets for the screen's buttons, whatever the theme says.
const _target = Size(Spacing.xxl, Spacing.xxl);

String _kind(PastStoryItem item) => item.isVideo ? 'video' : 'photo'; // i18n-ignore: picks the wording, never shown

/// What a failed delete says. UNAVAILABLE means the space was resumed while
/// deleting: its stories are back on the calendar and deleted there.
({String message, bool retry}) _deleteFailure(AppLocalizations l, Object error) {
  if (error is StoryApiError && error.code == 'UNAVAILABLE') {
    return (
      message: l.stories_pastOpenAgain,
      retry: false,
    );
  }
  if (error is StoryApiError && error.code != StoryErrorCodes.network) {
    return (message: l.stories_pastDeleteFailed, retry: true);
  }
  return (
    message: l.stories_pastDeleteOffline,
    retry: true,
  );
}

/// A spinner with a label for screen readers.
Widget _spinner(String label) =>
    Center(child: CircularProgressIndicator(semanticsLabel: label));

/// The row on Download my data. Nothing at all while loading, on error, or
/// when there is nothing to show, so the screen looks as before for most
/// people.
class PastChapterStoriesEntry extends ConsumerWidget {
  const PastChapterStoriesEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(pastStoryChaptersProvider).valueOrNull;
    if (chapters == null || chapters.isEmpty) return const SizedBox.shrink();
    final total = chapters.fold<int>(0, (n, c) => n + c.storyCount);
    return Padding(
      padding: EdgeInsets.only(top: Spacing.lg.h),
      child: CardInkWell(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        enableFeedback: false,
        child: ListTile(
          minVerticalPadding: Spacing.sm,
          leading: Icon(Icons.auto_stories_outlined, size: IconSizes.md),
          title: Text(AppLocalizations.of(context)!.stories_pastTitle),
          subtitle: Text(AppLocalizations.of(context)!.stories_pastSubtitle(total)),
          trailing: Icon(Icons.chevron_right, size: IconSizes.md),
          onTap:
              () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PastChapterStoriesScreen(),
                ),
              ),
        ),
      ),
    );
  }
}

class PastChapterStoriesScreen extends ConsumerWidget {
  const PastChapterStoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => KeepsDefaultTextSize(
    // Spec 1 W10a (B6 I-3): pushed outside GoRouter and not audited yet.
    child: Builder(builder: (context) => _buildAtDefaultSize(context, ref)),
  );

  Widget _buildAtDefaultSize(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final async = ref.watch(pastStoryChaptersProvider);
    final children = <Widget>[
      Text(
        AppLocalizations.of(context)!.stories_pastIntro,
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      Gap(Spacing.lg.h),
    ];
    async.when(
      loading: () => children.add(_spinner(AppLocalizations.of(context)!.stories_loadingYours)),
      error:
          (_, __) => children.addAll([
            Text(AppLocalizations.of(context)!.stories_loadYoursFailed, style: text.bodyLarge),
            Gap(Spacing.sm.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: _target),
                onPressed: () => ref.invalidate(pastStoryChaptersProvider),
                child: Text(AppLocalizations.of(context)!.stories_tryAgain),
              ),
            ),
          ]),
      data: (chapters) {
        if (chapters.isEmpty) {
          children.add(Text(AppLocalizations.of(context)!.stories_pastNothingLeft, style: text.bodyLarge));
          return;
        }
        for (final chapter in chapters) {
          children
            ..add(
              _ChapterCard(
                key: ValueKey(chapter.relationshipId),
                chapter: chapter,
              ),
            )
            ..add(Gap(Spacing.md.h));
        }
      },
    );
    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.stories_pastScreenTitle)),
      body: ListView(padding: EdgeInsets.all(Spacing.lg.w), children: children),
    );
  }
}

class _ChapterCard extends ConsumerStatefulWidget {
  const _ChapterCard({super.key, required this.chapter});
  final PastStoryChapter chapter;

  @override
  ConsumerState<_ChapterCard> createState() => _ChapterCardState();
}

class _ChapterCardState extends ConsumerState<_ChapterCard> {
  bool _open = false;
  bool _busy = false;
  final _deleting = <String>{};

  PastStoryChaptersGateway get _gateway =>
      ref.read(pastStoryChaptersGatewayProvider);

  /// Re-reads through the scope's container, captured before any await, so
  /// the Download my data entry's count refreshes even if this screen was
  /// left mid-delete (review M3).
  void _refresh(ProviderContainer container) {
    container
      ..invalidate(pastStoryChaptersProvider)
      ..invalidate(pastStoryItemsProvider(widget.chapter.relationshipId));
  }

  void _showFailure(Object error, VoidCallback again) {
    if (!mounted) return;
    final f = _deleteFailure(AppLocalizations.of(context)!, error);
    context.showErrorSnackbar(
      f.message,
      actionLabel: f.retry ? AppLocalizations.of(context)!.stories_tryAgain : null,
      onAction: f.retry ? again : null,
    );
  }

  Future<void> _deleteAll() async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final n = widget.chapter.storyCount;
    // Only a chapter still in the export may suggest a copy (review I1):
    // after 30 days, a seal or the archive, the download no longer has them.
    final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.destructive,
      title: AppLocalizations.of(context)!.stories_pastDeleteTitle,
      message:
          widget.chapter.canDownload
              ? AppLocalizations.of(context)!.stories_pastDeleteCanDownload(n)
              : AppLocalizations.of(context)!.stories_pastDeleteNoDownload(n),
      confirmText: AppLocalizations.of(context)!.stories_delete,
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final gateway = _gateway;
    try {
      final left = await deleteAllMyPastStories(
        gateway,
        widget.chapter.relationshipId,
      );
      if (mounted) {
        if (left <= 0) {
          context.showSuccessSnackbar(AppLocalizations.of(context)!.stories_pastDeleted);
        } else {
          context.showErrorSnackbar(
            AppLocalizations.of(context)!.stories_pastNotAll(left),
            actionLabel: AppLocalizations.of(context)!.stories_tryAgain,
            onAction: () => unawaited(_deleteAll()),
          );
        }
      }
    } catch (e) {
      // Some may be gone already; the refresh below shows what is left.
      _showFailure(e, () => unawaited(_deleteAll()));
    } finally {
      if (mounted) setState(() => _busy = false);
      _refresh(container);
    }
  }

  Future<void> _deleteOne(PastStoryItem item) async {
    if (!mounted) return;
    final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.destructive,
      title: AppLocalizations.of(context)!.stories_pastDeleteOneTitle,
      message: AppLocalizations.of(context)!.stories_pastDeleteOneBody,
      confirmText: AppLocalizations.of(context)!.stories_delete,
    );
    if (ok != true || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _deleting.add(item.id));
    try {
      await _gateway.deleteOne(item.id);
    } catch (e) {
      _showFailure(e, () => unawaited(_deleteOne(item)));
    } finally {
      if (mounted) setState(() => _deleting.remove(item.id));
      _refresh(container);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = widget.chapter;
    final range =
        c.firstOn == c.lastOn
            ? MyDateFormat.toDateShort(c.firstOn)
            : AppLocalizations.of(context)!.stories_pastRange(
              MyDateFormat.toDateShort(c.firstOn),
              MyDateFormat.toDateShort(c.lastOn),
            );
    final items =
        _open ? ref.watch(pastStoryItemsProvider(c.relationshipId)) : null;
    return CardInkWell(
      margin: EdgeInsets.zero,
      enableFeedback: false,
      padding: EdgeInsets.all(Spacing.md.w),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pastStoryChapterTitle(AppLocalizations.of(context)!, c), style: text.titleMedium),
            Gap(Spacing.xs.h),
            Text(
              MyDateFormat.join([
                AppLocalizations.of(context)!.stories_countStories(c.storyCount),
                range,
              ]),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Gap(Spacing.md.h),
            Wrap(
              spacing: Spacing.sm.w,
              runSpacing: Spacing.sm.h,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: _target,
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: _busy ? null : _deleteAll,
                  child: Text(
                    _busy ? AppLocalizations.of(context)!.stories_pastDeleting : AppLocalizations.of(context)!.stories_pastDeleteAll(c.storyCount),
                    semanticsLabel:
                        _busy
                            ? AppLocalizations.of(context)!.stories_pastDeletingSem
                            : AppLocalizations.of(context)!.stories_pastDeleteAllSem(c.storyCount),
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: _target),
                  onPressed: () => setState(() => _open = !_open),
                  child: Text(_open ? AppLocalizations.of(context)!.stories_hideThem : AppLocalizations.of(context)!.stories_seeThem),
                ),
              ],
            ),
            if (items != null) ...[
              Gap(Spacing.sm.h),
              items.when(
                loading:
                    () => Padding(
                      padding: const EdgeInsets.all(Spacing.md),
                      child: _spinner(AppLocalizations.of(context)!.stories_loadingYours),
                    ),
                error:
                    (_, __) => Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Spacing.sm.w,
                      children: [
                        Text(AppLocalizations.of(context)!.stories_couldntLoadThem, style: text.bodyMedium),
                        TextButton(
                          style: TextButton.styleFrom(minimumSize: _target),
                          onPressed:
                              () => ref.invalidate(
                                pastStoryItemsProvider(c.relationshipId),
                              ),
                          child: Text(AppLocalizations.of(context)!.stories_tryAgain),
                        ),
                      ],
                    ),
                data:
                    (list) => Column(
                      children: [
                        for (final item in list)
                          ListTile(
                            key: ValueKey(item.id),
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              item.isVideo
                                  ? Icons.videocam_outlined
                                  : Icons.photo_outlined,
                              size: IconSizes.md,
                            ),
                            title: Text(
                              MyDateFormat.join([
                                MyDateFormat.toDate(item.occurredOn),
                                item.isVideo ? AppLocalizations.of(context)!.stories_video : AppLocalizations.of(context)!.stories_photo,
                              ]),
                            ),
                            trailing:
                                _deleting.contains(item.id)
                                    ? Semantics(
                                      label: AppLocalizations.of(context)!.stories_deleting,
                                      liveRegion: true,
                                      child: SizedBox.fromSize(
                                        size: _target,
                                        child: Center(
                                          child: SizedBox.square(
                                            dimension: IconSizes.md,
                                            child:
                                                const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                          ),
                                        ),
                                      ),
                                    )
                                    : IconButton(
                                      tooltip:
                                          AppLocalizations.of(context)!.stories_pastDeleteItem(
                                        _kind(item),
                                        MyDateFormat.toDate(item.occurredOn),
                                      ),
                                      constraints: BoxConstraints.tight(
                                        _target,
                                      ),
                                      icon: Icon(
                                        Icons.delete_outline,
                                        size: IconSizes.md,
                                      ),
                                      onPressed:
                                          () => unawaited(_deleteOne(item)),
                                    ),
                          ),
                      ],
                    ),
              ),
            ],
          ],
        ),
    );
  }
}
