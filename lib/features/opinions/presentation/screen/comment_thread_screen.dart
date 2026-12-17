// lib/features/opinions/presentation/screens/comment_thread_screen.dart

import 'package:attune/core/utils/date_formatter.dart';
import 'dart:async';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/utils/relationship_status_display.dart';
import 'package:attune/core/utils/relative_time.dart';
import 'package:attune/core/widgets/reply_avatar_stack.dart';
import 'package:attune/core/widgets/shop_listview_loading_shimmer.dart';
import 'package:attune/features/chat/presentation/widgets/chat_text_field.dart';
import 'package:attune/features/opinions/data/models/comment_model.dart';
import 'package:attune/features/opinions/data/models/opinion_model.dart';
import 'package:attune/features/opinions/data/opinion_more_data.dart';
import 'package:attune/features/opinions/presentation/providers/opinion_providers.dart';
import 'package:attune/features/opinions/presentation/widgets/opinion_card.dart';
import 'package:attune/features/opinions/presentation/providers/opinions_safety_provider.dart';
import 'package:attune/features/opinions/presentation/widgets/need_support_link.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/features/opinions/domain/content_filter_error.dart';
import 'package:attune/features/opinions/presentation/widgets/content_filter_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:attune/core/ui/text/large_text.dart';

class CommentThreadScreen extends ConsumerStatefulWidget {
  final String opinionId;
  final OpinionModel opinion;

  const CommentThreadScreen({
    super.key,
    required this.opinionId,
    required this.opinion,
  });

  @override
  ConsumerState<CommentThreadScreen> createState() =>
      _CommentThreadScreenState();
}

class _CommentThreadScreenState extends ConsumerState<CommentThreadScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  String? _replyToCommentId;
  String? _replyToQuotedText;
  bool _isSubmitting = false;

  // Spec 1 W10a: the floating composer's height, measured only while the
  // text is scaled up (see _listBottomRoom).
  final GlobalKey _composerKey = GlobalKey();
  double? _composerHeight;
  final ScrollController _noticeScroll = ScrollController();

  // The phone's own text size: the composer's notice reads it through
  // AllowLargeText even while the root clamp holds the thread at 1.0.
  static bool _phoneTextScaledUp(BuildContext context) =>
      MediaQueryData.fromView(View.of(context)).textScaler.scale(10) > 10;

  static bool _scaledUp(BuildContext context) =>
      isTextScaledUp(context) || _phoneTextScaledUp(context);

  void _measureComposer() {
    final box = _composerKey.currentContext?.findRenderObject();
    if (!mounted || box is! RenderBox || !box.hasSize) return;
    if (box.size.height != _composerHeight) {
      setState(() => _composerHeight = box.size.height);
    }
  }

  // Spec 1 W10a: the composer's refusal notice, held to a quarter of the
  // screen once the text (the thread's or the phone's own) is scaled up,
  // so the floating composer never covers the thread. It scrolls, and
  // its scrollbar always shows that it does. At the normal size, as before.
  Widget _composerNotice(BuildContext context, Widget notice) {
    if (!_scaledUp(context)) return notice;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.25,
      ),
      child: Scrollbar(
        controller: _noticeScroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _noticeScroll,
          child: notice,
        ),
      ),
    );
  }

  // The room under the last comment, so the floating composer never covers
  // it. At the normal size, as before.
  double _listBottomRoom(BuildContext context) {
    final room = Spacing.xxl.h + Spacing.xl.h;
    if (!_scaledUp(context)) return room;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureComposer());
    final scaled = MediaQuery.textScalerOf(context).scale(room);
    final measured = (_composerHeight ?? 0) + Spacing.md.h;
    return measured > scaled ? measured : scaled;
  }

  // Inline edit state (§8.11 "Editing"). Only ONE comment can be in edit mode
  // at a time — a second Edit replaces the first — so a single id plus a
  // single controller is the whole model here. Editing happens in place
  // rather than on a pushed screen: a comment is at most 5000 characters and
  // its meaning depends on the thread around it, so replacing the text with a
  // field keeps the parent comment and sibling replies visible while typing.
  String? _editingCommentId;
  final TextEditingController _editController = TextEditingController();
  final FocusNode _editFocusNode = FocusNode();
  bool _isSavingEdit = false;

  /// Spec 1 W9b: opinions_safety_v1 as read when the comment report list
  /// opened, so the list and what a tap sends always agree (batch-6 M-2).
  bool _reportSafety = false;

  /// Spec 1 W9a: the content filter's refusal of a new comment (shown
  /// above the field) and of an inline edit (under the editor).
  ContentFilterReason? _commentFilterReason;
  ContentFilterPart _commentFilterPart = ContentFilterPart.text;
  ContentFilterReason? _editFilterReason;

  /// The comment text the filter refused: typing anything else clears the
  /// notice, a cursor move does not (batch-3 review I-2).
  String? _refusedCommentText;

  @override
  void initState() {
    super.initState();
    _commentController.addListener(_clearStaleCommentNotice);
  }

  void _clearStaleCommentNotice() {
    if (_commentFilterReason != null &&
        _commentController.text != _refusedCommentText) {
      setState(() => _commentFilterReason = null);
    }
  }

  void _startEditingComment(CommentModel comment) {
    setState(() {
      _editingCommentId = comment.id;
      _editController.text = comment.content;
      _editFilterReason = null;
    });
    _editFocusNode.requestFocus();
  }

  void _cancelEditingComment() {
    setState(() {
      _editingCommentId = null;
      _editController.clear();
      _editFilterReason = null;
    });
  }

  /// Saves an inline comment edit. The 15-minute window is enforced by the
  /// RPC, so a window that lapses while the field is open surfaces here as a
  /// snackbar rather than being silently swallowed.
  Future<void> _saveCommentEdit(CommentModel comment) async {
    final content = _editController.text.trim();
    if (content.isEmpty || _isSavingEdit) return;
    // Nothing changed — close the field rather than stamping an "(edited)"
    // marker on a comment nobody actually edited.
    if (content == comment.content.trim()) {
      _cancelEditingComment();
      return;
    }

    final metrics = ref.read(metricCounterProvider); // Spec 1 W9a
    setState(() {
      _isSavingEdit = true;
      _editFilterReason = null; // a repeat refusal re-announces (Spec 1 W9a)
    });
    try {
      await editComment(
        ref,
        commentId: comment.id,
        content: content,
        opinionId: widget.opinionId,
      );
      if (mounted) _cancelEditingComment();
    } catch (error) {
      // Spec 1 W9a: a filter refusal shows under the editor; the edit stays.
      final reason = ContentFilterReason.of(error);
      if (reason != null) {
        metrics.bump(reason.metric);
        if (mounted) setState(() => _editFilterReason = reason);
      } else if (mounted) {
        final text = error.toString();
        context.showInfoSnackbar(
          text.contains('not_editable')
              ? AppLocalizations.of(context)!.opinions_commentEditClosed
              : text.contains('invalid_content')
              ? AppLocalizations.of(context)!.opinions_commentLength
              : AppLocalizations.of(context)!.opinions_editSaveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingEdit = false);
    }
  }

  /// Whether this comment can still be edited: yours, and inside the window.
  /// UX only — edit_opinion_comment re-checks both server-side.
  bool _canEditComment(CommentModel comment) {
    return comment.isMine &&
        DateTime.now().difference(comment.createdAt) < kOpinionEditWindow;
  }

  // Shared with a reply's own InfoRowWidget.avatarRadius, so a reply's
  // leading avatar stays the same size once expanded as it was stacked in
  // the collapsed row above it.
  static const _replyAvatarSize = 22.0;

  // How many of a parent comment's replies are currently visible, keyed by
  // parent comment id. Absent (or 0) means collapsed. Revealed in batches
  // of 5 via "See more" rather than all at once.
  static const _replyBatchSize = 5;
  final Map<String, int> _visibleReplyCounts = {};

  // Ids seen on a prior build, so a freshly-posted comment can be told
  // apart from ones that were already in the list — only ids that show up
  // for the first time after the initial load get the slide-in entrance.
  // Null until the first successful load, so existing comments never
  // animate on first open.
  Set<String>? _knownCommentIds;

  Set<String> _newCommentIds(List<CommentModel> comments) {
    final ids = comments.map((c) => c.id).toSet();
    final previouslyKnown = _knownCommentIds;
    _knownCommentIds = ids;
    if (previouslyKnown == null) return const {};
    return ids.difference(previouslyKnown);
  }

  void _revealFirstReplyBatch(String parentCommentId) {
    setState(() => _visibleReplyCounts[parentCommentId] = _replyBatchSize);
  }

  void _revealMoreReplies(String parentCommentId, int totalReplies) {
    setState(() {
      final current = _visibleReplyCounts[parentCommentId] ?? 0;
      final next = current + _replyBatchSize;
      _visibleReplyCounts[parentCommentId] =
          next > totalReplies ? totalReplies : next;
    });
  }

  void _collapseReplies(String parentCommentId) {
    setState(() => _visibleReplyCounts.remove(parentCommentId));
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    _editController.dispose();
    _editFocusNode.dispose();
    _noticeScroll.dispose();
    super.dispose();
  }

  /// Blocks an action a guest cannot perform and tells them why. Mirrors
  /// OpinionCard._blockedForGuest — guests can read a whole thread, but every
  /// action in it (like, reply, report) calls an authenticated-only RPC, so
  /// the tap needs an explanation rather than a raw permission error.
  ///
  /// Returns true when the caller should stop.
  bool _blockedForGuest() {
    if (ref.read(currentUserIdProvider) != null) return false;
    context.showErrorSnackbar(AppLocalizations.of(context)!.opinions_signInNeeded);
    return true;
  }

  void _setReplyTarget(String? commentId, String? quotedText) {
    if (_blockedForGuest()) return;
    setState(() {
      _replyToCommentId = commentId;
      _replyToQuotedText = quotedText;
    });
    _commentFocusNode.requestFocus();
  }

  void _clearReplyTarget() {
    setState(() {
      _replyToCommentId = null;
      _replyToQuotedText = null;
    });
  }

  // Bridges ConfirmationDialog's VoidCallback onto the Future<bool>
  // DismissiblePane.confirmDismiss expects, so a full swipe past Delete
  // still asks before removing the comment rather than firing instantly.
  Future<bool> _confirmDeleteComment(BuildContext context) {
    final completer = Completer<bool>();
    BottomSheetUtils.showDocumentationBottomSheet(
      maxHeight: 320.h,
      context: context,
      widget: ConfirmationDialog(
        noIcon: true,
        type: ConfirmationType.destructive,
        title: AppLocalizations.of(context)!.opinions_deleteCommentTitle,
        confirmText: AppLocalizations.of(context)!.opinions_delete,
        message: AppLocalizations.of(context)!.opinions_cannotUndo,
        onConfirm: () => completer.complete(true),
        onCancel: () => completer.complete(false),
      ),
    ).then((_) {
      if (!completer.isCompleted) completer.complete(false);
    });
    return completer.future;
  }

  Future<void> _postComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty || _isSubmitting) return;

    final metrics = ref.read(metricCounterProvider); // Spec 1 W9a
    setState(() {
      _isSubmitting = true;
      _commentFilterReason = null; // a repeat refusal re-announces (Spec 1 W9a)
    });

    try {
      await postComment(
        ref,
        opinionId: widget.opinionId,
        content: content,
        replyToCommentId: _replyToCommentId,
        quotedText: _replyToQuotedText,
      );

      _commentFilterReason = null;
      _commentController.clear();
      _clearReplyTarget();
      setState(() => _isSubmitting = false);
    } catch (e) {
      setState(() => _isSubmitting = false);
      // Spec 1 W9a: a filter refusal shows above the field; the draft stays.
      final reason = ContentFilterReason.of(e);
      if (reason != null) {
        metrics.bump(reason.metric);
        if (mounted) {
          setState(() {
            _commentFilterReason = reason;
            _commentFilterPart = ContentFilterPart.of(e);
            _refusedCommentText = _commentController.text;
          });
        }
      } else if (mounted) {
        print(e);
        context.showErrorSnackbar(AppLocalizations.of(context)!.opinions_postCommentFailed(e.toString()));
      }
    }
  }

  // AppBar action — the single moderation entry point (report/copy/delete)
  // for the opinion, built from OpinionMoreData's SettingsConfig list so it
  // renders with the same SettingsItem row ProfileMoreData uses elsewhere.
  void _showOpinionMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        // Each action closes this sheet first (Navigator.pop(sheetContext))
        // before running, so a follow-up UI action (report reasons, a
        // snackbar, popping the detail screen after delete) doesn't stack
        // on top of an already-dismissed sheet.
        final sections = OpinionMoreData.getSections(
          context: context,
          ref: ref,
          opinion: widget.opinion,
          onReport: () {
            Navigator.pop(sheetContext);
            // Guarded before the reason sheet: report_opinion is
            // authenticated-only, so a guest would otherwise pick a reason and
            // still be thanked after the call had already failed.
            if (_blockedForGuest()) return;
            OpinionMoreData.showReportReasons(
              context: context,
              ref: ref,
              opinionId: widget.opinion.id,
            );
          },
          onDelete: () async {
            Navigator.pop(sheetContext);
            await ref.read(deleteOpinionProvider(widget.opinion.id).future);
            if (context.mounted) Navigator.pop(context);
          },
          // This screen renders the opinion from the immutable `widget.opinion`
          // it was constructed with, not from a provider, so it cannot show
          // the new text in place. Popping back to the feed — whose copy
          // editOpinion has already patched — is what makes the edit visible,
          // and matches what Delete above already does.
          onEdit: () async {
            Navigator.pop(sheetContext);
            final edited = await context.pushNamed<bool>(
              'editOpinion',
              extra: widget.opinion,
            );
            if (edited == true && context.mounted) Navigator.pop(context);
          },
        );

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final section in sections)
                for (final item in section.items)
                  SettingsItem(config: item, showDivider: false),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final commentsAsync = ref.watch(commentsProvider(widget.opinionId));
    final isAuthenticated = ref.watch(currentUserIdProvider) != null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: true,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.opinions_opinionWord,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
              // The word rides on the counter, so it sits on the digits'
              // line (owner 2026-12-12).
              AnimatedRollingCounter(
                count:
                    commentsAsync.valueOrNull?.length ??
                    widget.opinion.commentCount,
                compact: true,
                suffix: AppLocalizations.of(context)!.opinions_commentsSuffix(commentsAsync.valueOrNull?.length ?? widget.opinion.commentCount),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface.withOpacity(.4),
                ),
              ),
            ],
          ),
          // Text(
          //   'Opinion',
          //   style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600,

          //   color: colorScheme.onBackground,

          // ),

          // ),
          actions: [
            AppIconButton(
              icon: Icons.more_vert_rounded,
              onPressed: () => _showOpinionMenu(context, ref),
            ),
          ],
        ),
        body: Stack(
          children: [
            // Opinion + comment list, opinion pinned as the list's first item
            // so it scrolls away with the comments rather than staying fixed.
            // Bottom padding reserves room so the last comment doesn't sit
            // behind the floating input.
            //
            // The opinion card renders from widget.opinion (already
            // available synchronously, not itself async) unconditionally —
            // only the comments section below it swaps for a loading/error
            // state, so a refetch doesn't blank out the already-loaded
            // opinion or the floating input underneath.
            // Pull-to-refresh is the one deliberate way another user's new
            // comments, edits, or likes reach this screen — everything YOUR
            // OWN actions do (post/edit/delete/like) already patches the list
            // locally and instantly, so a refetch here is never a side effect
            // of something the viewer themselves just did.
            RefreshIndicator(
              onRefresh:
                  () =>
                      ref
                          .read(commentsProvider(widget.opinionId).notifier)
                          .refresh(),
              child: Scrollbar(
                thumbVisibility: true,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    Spacing.md.w,
                    Spacing.md.h,
                    Spacing.md.w,
                    _listBottomRoom(context),
                  ),
                  children: [
                    OpinionCard(
                      opinion: widget.opinion,
                      showFollowButton: false,
                      // The comment textfield below replaces the need to
                      // tap into a thread, and the AppBar already carries
                      // the same report/copy/delete menu as showMoreButton.
                      showCommentAction: false,
                      showMoreButton: false,
                    ),

                    // The opinion's poll, if it has one (§8.11). Renders nothing
                    // when there is no poll, which is the common case.
                    Gap(Spacing.md.h),
                    commentsAsync.when(
                      loading:
                          () => const ListviewLoadingShimmer(isComment: true),
                      error: (error, stack) => ErrorStateWidget.from(error),
                      data: (comments) {
                        if (comments.isEmpty) {
                          return Center(
                            child: EmptyStateWidget(
                              icon: Icons.comment,
                              title: AppLocalizations.of(context)!.opinions_noComments,
                              subtitle:
                                  AppLocalizations.of(context)!.opinions_noCommentsSub,
                            ),
                          );
                        }
                        return Column(
                          children: _buildCommentThread(comments, ref),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Floating input, overlaid on the list rather than stacked in
            // flow below it — comments keep scrolling visibly behind/through
            // it instead of being blocked by an opaque full-width bar.
            //
            // Guests can read the whole thread but not reply: create_opinion_comment
            // is authenticated-only, so showing the field would just produce a
            // permission error on send. The entire block is dropped rather than
            // only ChatTextField, so its padding and reply-preview chrome do not
            // linger as dead space at the bottom of the screen.
            if (isAuthenticated)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  key: _composerKey,
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Spacing.md.w,
                      0,
                      Spacing.md.w,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Reply indicator
                        if (_replyToCommentId != null)
                          AnimatedScaleFade(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutBack,

                            child: CardInkWell(
                              padding: const EdgeInsets.only(left: Spacing.md),
                              margin: const EdgeInsets.all(0),
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: Spacing.md,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ShakeTransition(
                                        duration: const Duration(
                                          milliseconds: 800,
                                        ),
                                        curve: Curves.easeOutBack,
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: AppLocalizations.of(context)!.opinions_replyingTo,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          colorScheme.primary,
                                                    ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '\n${_replyToQuotedText?.substring(0, (_replyToQuotedText!.length > 40) ? 40 : _replyToQuotedText!.length)}...',
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: colorScheme
                                                          .onSurface
                                                          .withValues(
                                                            alpha: 0.8,
                                                          ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                          textAlign: TextAlign.start,
                                        ),
                                      ),
                                    ),
                                    ShakeTransition(
                                      offset: -140,
                                      curve: Curves.easeOutBack,
                                      child: IconButton(
                                        icon: const Icon(Icons.close, size: 16),
                                        onPressed: _clearReplyTarget,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (_commentFilterReason != null)
                          _composerNotice(
                            context,
                            ContentFilterNotice(
                              reason: _commentFilterReason!,
                              part: _commentFilterPart,
                            ),
                          ),
                        // Comment input, floating pill over the list instead
                        // of a full-width opaque bar.
                        ChatTextField(
                          controller: _commentController,
                          focusNode: _commentFocusNode,
                          onSend: _postComment,
                          enabled: !_isSubmitting,
                          hintText: AppLocalizations.of(context)!.opinions_addComment,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Groups the flat comment list into top-level comments with their replies
  // nested underneath, instead of every reply rendering as its own
  // top-level comment mixed into the thread.
  List<Widget> _buildCommentThread(List<CommentModel> comments, WidgetRef ref) {
    final newIds = _newCommentIds(comments);

    // commentsProvider returns oldest-first (needed so each reply group
    // reads top-to-bottom in the order it was actually written). Top-level
    // comments get reversed to newest-first here, client-side, so a
    // freshly-posted comment lands at the top of the list — immediately
    // visible without scrolling — while replies inside a thread keep
    // reading chronologically.
    final repliesByParent = <String, List<CommentModel>>{};
    final topLevel = <CommentModel>[];
    for (final comment in comments) {
      final parentId = comment.replyToCommentId;
      if (parentId == null) {
        topLevel.add(comment);
      } else {
        repliesByParent.putIfAbsent(parentId, () => []).add(comment);
      }
    }
    final orderedTopLevel = topLevel.reversed;

    final widgets = <Widget>[];
    for (final comment in orderedTopLevel) {
      final replies = repliesByParent[comment.id];
      widgets.add(
        _buildCommentCard(
          comment,
          ref,
          replies: replies,
          isNew: newIds.contains(comment.id),
          newIds: newIds,
        ),
      );
    }
    return widgets;
  }

  // Row shown under each revealed batch of replies: "See more" (only while
  // more remain) plus a close icon at the far end that always fully
  // re-collapses back to the stacked-avatar row, even on the last batch.
  Widget _buildRepliesBatchFooter(
    String parentCommentId,
    int visibleCount,
    int totalReplies,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasMore = visibleCount < totalReplies;

    return Padding(
      padding: EdgeInsets.only(top: Spacing.xs.h, bottom: Spacing.sm.h),
      child: Row(
        children: [
          if (hasMore)
            GestureDetector(
              onTap: () => _revealMoreReplies(parentCommentId, totalReplies),
              behavior: HitTestBehavior.opaque,
              child: Text(
                AppLocalizations.of(context)!.opinions_seeMore,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const Spacer(),
          GestureDetector(
            onTap: () => _collapseReplies(parentCommentId),
            behavior: HitTestBehavior.opaque,
            child: Icon(Icons.close, size: 20.h, color: colorScheme.primary),
          ),
        ],
      ),
    );
  }

  // The currently-visible batch of reply cards plus the batch footer
  // (See more / close) underneath.
  Widget _buildExpandedReplies(
    String parentCommentId,
    List<CommentModel> replies,
    WidgetRef ref, {
    Set<String> newIds = const {},
  }) {
    final visibleCount = (_visibleReplyCounts[parentCommentId] ?? 0).clamp(
      0,
      replies.length,
    );
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(left: Spacing.md.w),
      child: Container(
        // Reddit-style thread line connecting this reply group back to its
        // parent comment. A left border on the Column paints along however
        // tall the content naturally ends up, unlike a stretched sibling
        // Container, which needs a bounded height up front and isn't
        // available here (bottomWidget sizes to its own content).
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: colorScheme.outline, width: 0.5),
          ),
        ),
        padding: EdgeInsets.only(left: Spacing.sm.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < visibleCount; i++)
              _buildCommentCard(
                replies[i],
                ref,
                showReplyAction: false,
                // No divider on any visible reply — the batch footer
                // below (See more / close) is the visual break for
                // this group, and the parent's own divider (after this
                // whole bottomWidget) separates the group from the
                // next top-level comment.
                showDivider: false,
                isNew: newIds.contains(replies[i].id),
              ),
            _buildRepliesBatchFooter(
              parentCommentId,
              visibleCount,
              replies.length,
            ),
          ],
        ),
      ),
    );
  }

  /// The in-place editor shown in a comment's own row while it is being
  /// edited: a field pre-filled with the current text, plus Cancel/Save.
  ///
  /// Deliberately plain — no character counter competing with the thread's
  /// existing chrome. The 5000-char limit is enforced by maxLength here and
  /// by the RPC's `invalid_content` check regardless.
  Widget _buildInlineCommentEditor(CommentModel comment) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(top: Spacing.xs.h, bottom: Spacing.sm.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: _editController,
            focusNode: _editFocusNode,
            // Spec 1 W9a: typing clears a refusal (batch-3 review I-2).
            onChanged: (_) {
              if (_editFilterReason != null) {
                setState(() => _editFilterReason = null);
              }
            },
            enabled: !_isSavingEdit,
            maxLines: 5,
            minLines: 1,
            maxLength: 5000,
            autofocus: true,
            style: theme.textTheme.bodyMedium,
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              contentPadding: EdgeInsets.symmetric(
                horizontal: Spacing.sm.w,
                vertical: Spacing.sm.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(BorderRadiusTokens.sm.r),
              ),
            ),
          ),
          if (_editFilterReason != null)
            ContentFilterNotice(reason: _editFilterReason!),
          Gap(Spacing.xs.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: _isSavingEdit ? null : _cancelEditingComment,
                child: Text(
                  AppLocalizations.of(context)!.opinions_cancel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              TextButton(
                onPressed:
                    _isSavingEdit ? null : () => _saveCommentEdit(comment),
                child: Text(
                  _isSavingEdit ? AppLocalizations.of(context)!.opinions_saving : AppLocalizations.of(context)!.opinions_save,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentCard(
    CommentModel comment,
    WidgetRef ref, {
    bool showReplyAction = true,
    bool showDivider = true,
    List<CommentModel>? replies,
    bool isNew = false,
    Set<String> newIds = const {},
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // Server-computed; the real user_id never reaches the client (FORUM.md §3).
    final isOwnComment = comment.isMine;
    final canEditComment = _canEditComment(comment);
    final isEditing = _editingCommentId == comment.id;

    final statusDisplay = statusDisplayFor(comment.relationshipStatus);
    final statusIcon = statusIconFor(statusDisplay);
    final statusIconColor = statusColorFor(
      statusDisplay,
      Theme.of(context).colorScheme,
    );
    // Same treatment as OpinionCard: the marker rides on the timestamp, and
    // the timestamp itself stays createdAt — an edit never moves it.
    final timeAgo = MyDateFormat.join([
      formatTimeAgo(comment.createdAt),
      if (comment.editedAt != null) 'edited',
    ]);

    final card = Slidable(
      key: ValueKey(comment.id),
      // Swipe right-to-left reveals Reply, and Edit on your own in-window
      // comments. Tapping either fires it, same as before — but a FULL swipe
      // past the threshold now also fires Reply directly (DismissiblePane),
      // instead of requiring a tap once revealed. This is the interchange
      // with the end pane below: Reply is non-destructive, so it's safe to
      // fire on release the way Delete used to; Edit stays tap-only (no
      // dismiss semantics of its own — DismissiblePane fires once per pane,
      // not per action, so a full swipe always resolves to Reply here
      // regardless of Edit's presence). Replies-to-replies aren't a thing
      // here, so a reply card omits Reply (showReplyAction: false); when
      // that leaves only Edit, confirmDismiss below refuses the full-swipe
      // dismiss entirely and it just snaps back to revealed, exactly like a
      // pane with no dismissible ever did.
      startActionPane:
          (!showReplyAction && !canEditComment)
              ? null
              : ActionPane(
                motion: const DrawerMotion(),
                extentRatio: canEditComment && showReplyAction ? 0.5 : 0.25,
                dismissible:
                    !showReplyAction
                        ? null
                        : DismissiblePane(
                          // Reply doesn't remove the comment from the list,
                          // so this must NEVER actually dismiss — a
                          // DismissiblePane that returns true resizes the
                          // widget to zero and expects it gone from the
                          // tree, and throws "A dismissed Slidable widget is
                          // still part of the tree" on the next build when
                          // it isn't. Firing Reply from confirmDismiss and
                          // then vetoing (returning false) gets the "full
                          // swipe past threshold" gesture detection
                          // DismissiblePane uniquely provides, without ever
                          // entering its resize/removal flow.
                          confirmDismiss: () async {
                            _setReplyTarget(
                              comment.id,
                              comment.content.length > 60
                                  ? '${comment.content.substring(0, 60)}...'
                                  : comment.content,
                            );
                            return false;
                          },
                          onDismissed: () {},
                          // closeOnCancel defaults to false — a vetoed
                          // dismiss otherwise leaves the pane wherever the
                          // drag ended (fully revealed) instead of snapping
                          // shut. Explicit true so tapping Reply via a full
                          // swipe closes the pane afterward, same as tapping
                          // the Reply button itself does.
                          closeOnCancel: true,
                        ),
                children: [
                  if (showReplyAction)
                    SlidableAction(
                      onPressed:
                          (_) => _setReplyTarget(
                            comment.id,
                            comment.content.length > 60
                                ? '${comment.content.substring(0, 60)}...'
                                : comment.content,
                          ),
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      icon: Icons.reply,
                      label: AppLocalizations.of(context)!.opinions_reply,
                    ),
                  if (canEditComment)
                    SlidableAction(
                      onPressed: (_) => _startEditingComment(comment),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      foregroundColor: colorScheme.onSurface,
                      icon: Icons.edit_outlined,
                      label: AppLocalizations.of(context)!.opinions_edit,
                    ),
                ],
              ),
      // Swipe left-to-right reveals Report (others' comments) or Delete
      // (own comments) — same actions already in the ⋮ menu below. Tap-only
      // now, no DismissiblePane: a full swipe just reveals the pane instead
      // of auto-firing, since Delete is destructive and shouldn't fire on
      // release the way Reply now does. Delete still confirms first either
      // way (_confirmDeleteComment), same as before this swap.
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          if (!isOwnComment)
            SlidableAction(
              onPressed: (_) => _showReportDialog(context, ref, comment.id),
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              icon: Icons.flag_outlined,
              label: AppLocalizations.of(context)!.opinions_report,
            ),
          if (isOwnComment)
            SlidableAction(
              onPressed: (_) async {
                if (await _confirmDeleteComment(context)) {
                  await deleteComment(
                    ref,
                    commentId: comment.id,
                    opinionId: widget.opinionId,
                  );
                }
              },
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              icon: Icons.delete_outline,
              label: AppLocalizations.of(context)!.opinions_delete,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content
          InfoRowWidget(
            title: '',
            // Blanked while this comment is being edited — the editable field
            // in bottomWidget below takes its place, so the text appears
            // once, not twice.
            subtitle: isEditing ? '' : comment.content,
            icon: statusIcon,
            iconColor: colorScheme.background,
            backgroundColor: statusIconColor,
            subTitleFontSize: 20.h,
            subTitleFontColor: colorScheme.onBackground,

            // Replies keep the same avatar size they had stacked in the
            // collapsed row above, instead of jumping to the larger
            // top-level comment size once expanded.
            avatarRadius: showReplyAction ? 15.h : _replyAvatarSize,
            subTitleMaxLines: 10,
            iconSize: showReplyAction ? 12.h : _replyAvatarSize * 0.5,
            pinAvatar: true,
            onTap: () {},
            showDivider: showDivider,
            onAvatarTap: () {},
            disableTrailing: true,
            showAvatar: true,
            showTrailingArrow: false,
            bottomWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Inline editor, in place of this comment's text. Kept in the
                // thread rather than on a pushed screen so the parent comment
                // and sibling replies stay visible while revising.
                if (isEditing) _buildInlineCommentEditor(comment),
                Row(
                  children: [
                    _buildCommentReactionButton(
                      icon: Icons.favorite_border_outlined,
                      activeIcon: Icons.favorite,
                      count: comment.likeCount,
                      isActive: comment.likedByMe,
                      onTap: () async {
                        if (_blockedForGuest()) return;
                        try {
                          await toggleCommentLiked(
                            ref,
                            opinionId: widget.opinionId,
                            commentId: comment.id,
                            isCurrentlyLiked: comment.likedByMe,
                          );
                        } catch (e) {
                          if (mounted) {
                            context.showErrorSnackbar(
                              AppLocalizations.of(context)!.opinions_likeFailed,
                            );
                          }
                        }
                      },
                    ),
                    if (showReplyAction) ...[
                      Gap(Spacing.md.w),
                      // Reply button
                      GestureDetector(
                        onTap:
                            () => _setReplyTarget(
                              comment.id,
                              comment.content.length > 60
                                  ? '${comment.content.substring(0, 60)}...'
                                  : comment.content,
                            ),
                        child: Text(
                          AppLocalizations.of(context)!.opinions_reply,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                    if (!isTextScaledUp(context)) const Spacer(),

                    // Spec 1 W10a: at the normal size the Spacer pushes the
                    // time right and the time is unflexed, as before; above
                    // it the time takes the free space itself (no Spacer to
                    // split it with), right-aligned, at most two lines.
                    Flexible(
                      flex: isTextScaledUp(context) ? 1 : 0,
                      fit:
                          isTextScaledUp(context)
                              ? FlexFit.tight
                              : FlexFit.loose,
                      child: Text(
                        timeAgo,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onBackground.withOpacity(0.5),
                        ),
                      ),
                    ),
                    Gap(Spacing.md.w),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_horiz, size: 16),
                      onSelected: (value) async {
                        if (value == 'report') {
                          _showReportDialog(context, ref, comment.id);
                        } else if (value == 'edit' && canEditComment) {
                          _startEditingComment(comment);
                        } else if (value == 'delete' && isOwnComment) {
                          await deleteComment(
                            ref,
                            commentId: comment.id,
                            opinionId: widget.opinionId,
                          );
                        } else if (value == 'support') {
                          openSupportNow(
                            context,
                            ref,
                            SupportLinkSource.opinions,
                          );
                        }
                      },
                      itemBuilder:
                          (context) => [
                            if (!isOwnComment)
                              PopupMenuItem(
                                value: 'report',
                                child: Text(AppLocalizations.of(context)!.opinions_report),
                              ),
                            // Own comment, still inside the 15-minute window.
                            // Duplicates the Edit swipe action deliberately —
                            // the swipe is discoverable only if you try it,
                            // same reason Delete appears in both places.
                            if (canEditComment)
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(AppLocalizations.of(context)!.opinions_edit),
                              ),
                            if (isOwnComment)
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(AppLocalizations.of(context)!.opinions_delete),
                              ),
                            // Spec 1 W9b: on every comment (flag on only).
                            if (ref.read(opinionsSafetyProvider))
                              PopupMenuItem(
                                value: 'support',
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.support_needSupportNow,
                                ),
                              ),
                          ],
                    ),
                  ],
                ),
                // Replies: stacked avatars + expand toggle, inside this
                // comment's own bottomWidget (ahead of InfoRowWidget's
                // divider) so they read as belonging to this comment rather
                // than looking like a separate section below the divider.
                // The heading row stays visible whether collapsed or
                // expanded — it's what tells you you're looking at replies
                // to this comment, not a standalone comment. Revealed in
                // batches of 5 via "See more" rather than all at once.
                if (replies != null && replies.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.only(
                      top: Spacing.xs.h,
                      bottom: Spacing.sm.h,
                    ),
                    child: RepliesRow(
                      replyStatuses: [
                        for (final reply in replies) reply.relationshipStatus,
                      ],
                      replyCount: replies.length,
                      avatarSize: _replyAvatarSize,
                      isExpanded: (_visibleReplyCounts[comment.id] ?? 0) > 0,
                      onTap:
                          () =>
                              (_visibleReplyCounts[comment.id] ?? 0) > 0
                                  ? _collapseReplies(comment.id)
                                  : _revealFirstReplyBatch(comment.id),
                    ),
                  ),
                  if ((_visibleReplyCounts[comment.id] ?? 0) > 0)
                    _buildExpandedReplies(
                      comment.id,
                      replies,
                      ref,
                      newIds: newIds,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    // Only the comment that just arrived slides in — everything already on
    // screen renders as normal, unanimated. Comments drop in from above
    // (negative Y), unlike chat/forum content which rises from below —
    // matches how this list already reads top-to-bottom, newest at top.
    return isNew
        ? SlideFadeIn(beginOffset: const Offset(0, -0.15), child: card)
        : card;
  }

  Widget _buildCommentReactionButton({
    required IconData icon,
    required IconData activeIcon,

    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            isActive ? activeIcon : icon,
            size: 14,
            color: isActive ? Colors.pink : Colors.grey,
          ),
          Gap(Spacing.xs.w),
          if (count > 0)
            AnimatedRollingCounter(
              count: count,
              style: const TextStyle(fontSize: 11),
            ),
        ],
      ),
    );
  }

  void _showReportDialog(
    BuildContext context,
    WidgetRef ref,
    String commentId,
  ) {
    if (_blockedForGuest()) return;
    // Spec 1 W9b: read once, as the list opens (opinions_safety_v1).
    final safety = _reportSafety = ref.read(opinionsSafetyProvider);
    showDialog(
      context: context,
      builder:
          (context) => _safetyDialog(
            safety,
            AlertDialog(
            // Spec 1 W9b: with the flag on, the seven reasons scroll and let
            // large text through; with it off, the dialog is as before.
            // Spec 1 W10a: flag off, they scroll once the text is scaled up.
            scrollable: safety || isTextScaledUp(context),
            title: Text(AppLocalizations.of(context)!.opinions_reportThisComment),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Spec 1 W9b: the at-risk reason, first (flag on only).
                if (safety)
                  _buildReportOption(
                    context,
                    ref,
                    commentId,
                    atRiskReportReason,
                  ),
                _buildReportOption(
                  context,
                  ref,
                  commentId,
                  'Identifies a real person', // i18n-ignore: stored reason
                ),
                _buildReportOption(
                  context,
                  ref,
                  commentId,
                  'Harmful or dangerous content', // i18n-ignore: stored reason
                ),
                _buildReportOption(
                  context,
                  ref,
                  commentId,
                  'Explicit sexual content', // i18n-ignore: stored reason
                ),
                _buildReportOption(
                  context,
                  ref,
                  commentId,
                  'Hate speech or discrimination', // i18n-ignore: stored reason
                ),
                _buildReportOption(context, ref, commentId, 'Spam'), // i18n-ignore: stored reason
                _buildReportOption(context, ref, commentId, 'Other'), // i18n-ignore: stored reason
              ],
            ),
          ),
          ),
    );
  }

  static Widget _safetyDialog(bool on, Widget dialog) =>
      on ? AllowLargeText(child: dialog) : dialog;

  Widget _buildReportOption(
    BuildContext context,
    WidgetRef ref,
    String commentId,
    String reason,
  ) {
    return ListTile(
      title: Text(
        opinionReportReasonLabel(AppLocalizations.of(context)!, reason),
      ),
      onTap: () async {
        Navigator.pop(context);
        // Spec 1 W9b (owner ruling (c)): with opinions_safety_v1 on, every
        // reason reaches the server. An at-risk report goes to a person
        // (the RPC records it as priority; it never hides the comment) and
        // thanks the reporter with the emergency numbers; the others'
        // thanks promises only that it was sent. With the flag off, the
        // other reasons are unchanged.
        if (reason == atRiskReportReason || _reportSafety) {
          final screen = this.context;
          Future<void> send() => ref
              .read(opinionRepositoryProvider)
              .reportComment(commentId: commentId, reason: reason);
          if (reason == atRiskReportReason) {
            await sendAtRiskReport(screen, ref, send);
          } else {
            await sendReport(screen, send);
          }
          return;
        }
        // Implement comment report provider
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.opinions_reportThanks24),
          ),
        );
      },
    );
  }

}
