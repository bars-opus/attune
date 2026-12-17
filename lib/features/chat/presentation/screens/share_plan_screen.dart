import 'dart:async';
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/chat/presentation/widgets/chat_card_caption_sheet.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/widgets/planning_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// What the plan sheet sends: the plan and its caption ('' for none).
typedef SharedPlan = ({PlanningRecentEntry plan, String caption});

/// Share one of the couple's plans in the chat, in one sheet over the chat
/// (owner 2026-12-11/12):
///   1. pick a plan: every plan, pinned first and then the ones worked on
///      last (Planning's own Recent order), and a search over titles,
///      notes and list items;
///   2. the caption: the card as it will look and the composer, keyboard
///      up; its send sends, with or without a caption.
/// The sheet walks between them like New plan (the shared [SteppedSheet]):
/// it slides to the caption and shrinks to fit it; the close turns into a
/// back arrow to choose another plan. Up to 750 high.
///
/// [preview] draws the card for a plan, given the close for the card's own
/// close (which puts the whole sheet away). Returns null when put away.
Future<SharedPlan?> showSharePlanSheet(
  BuildContext context, {
  required String relationshipId,
  required Widget Function(PlanningRecentEntry plan, VoidCallback close)
  preview,
}) => showSteppedSheet<SharedPlan>(
  context,
  builder:
      (_) => SharePlanSheet(relationshipId: relationshipId, preview: preview),
);

/// The two steps inside [showSharePlanSheet].
class SharePlanSheet extends ConsumerStatefulWidget {
  const SharePlanSheet({
    super.key,
    required this.relationshipId,
    required this.preview,
  });

  final String relationshipId;
  final Widget Function(PlanningRecentEntry plan, VoidCallback close) preview;

  /// The list step's body, so the sheet with the drag handle and the
  /// header comes to about 750 (owner 2026-12-12).
  static const double listHeight = 660;

  @override
  ConsumerState<SharePlanSheet> createState() => _SharePlanSheetState();
}

class _SharePlanSheetState extends ConsumerState<SharePlanSheet> {
  final _steps = SteppedSheetController();
  final _captionFocus = FocusNode();
  PlanningRecentEntry? _plan;

  @override
  void dispose() {
    _captionFocus.dispose();
    super.dispose();
  }

  void _pick(PlanningRecentEntry plan) {
    FocusScope.of(context).unfocus();
    setState(() => _plan = plan);
    unawaited(_steps.next());
  }

  /// The keyboard's height over the home-indicator space the sheet already
  /// leaves.
  double _keyboard(BuildContext context) =>
      math.max(0, MediaQuery.viewInsetsOf(context).bottom - _safeBottom);

  /// The home-indicator space under the sheet, held at the most it has
  /// been: a phone drops it to 0 the moment the keyboard starts rising,
  /// which would make the sheet's own bottom space jump while the step's
  /// height eases (a bounce). Held, the bottom never moves.
  double _safeBottom = 0;

  /// The tallest keyboard seen this run, with a phone keyboard's usual
  /// height before one has been: the caption step keeps this much room
  /// from the moment it slides in, so the keyboard rising (or going away)
  /// never changes the sheet's height (owner 2026-12-12).
  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final media = MediaQuery.of(context);
    _safeBottom = math.max(_safeBottom, media.padding.bottom);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: _safeBottom),
      ),
      child: SteppedSheet(
        controller: _steps,
        tallHeight: SharePlanSheet.listHeight,
        // No step dots (owner 2026-12-12).
        showProgress: false,
        steps: [
          SheetStep(
            id: 'plans',
            // No title: the sheet over the chat speaks for itself (owner
            // 2026-12-12).
            title: '',
            fill: true,
            showAction: false,
            // The search waits for a tap (owner 2026-12-12).
            focusField: false,
            padding: EdgeInsets.zero,
            child: Padding(
              padding: EdgeInsets.only(bottom: _keyboard(context)),
              child: _PlanList(
                relationshipId: widget.relationshipId,
                onPick: _pick,
              ),
            ),
          ),
          SheetStep(
            id: 'caption',
            title: '',
            showAction: false,
            padding: const EdgeInsets.only(top: Spacing.sm),
            onShown: _captionFocus.requestFocus,
            // Room for the keyboard from the start: one height, keyboard
            // up or down (the shared sheet's keyboard room).
            keyboardRoom: true,
            child:
                plan == null
                    ? const SizedBox(height: 160)
                    : ChatCardCaptionSheet(
                      key: ValueKey('share-plan-caption-${plan.entry.id}'),
                      preview: (close) => widget.preview(plan, close),
                      ownSheet: false,
                      autofocus: false,
                      focusNode: _captionFocus,
                      onSend:
                          (caption) => Navigator.of(
                            context,
                          ).pop<SharedPlan>((plan: plan, caption: caption)),
                    ),
          ),
        ],
      ),
    );
  }
}

/// The first step: search, then every plan (or the search's results).
class _PlanList extends ConsumerStatefulWidget {
  const _PlanList({required this.relationshipId, required this.onPick});

  final String relationshipId;
  final ValueChanged<PlanningRecentEntry> onPick;

  @override
  ConsumerState<_PlanList> createState() => _PlanListState();
}

class _PlanListState extends ConsumerState<_PlanList> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.trim().isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SearchFormField(
            controller: _search,
            hintText: AppLocalizations.of(context)!.chat_planSearch,
            onChanged: (value) => setState(() => _query = value),
            onClearPressed: () => setState(() => _query = ''),
          ),
        ),
        Expanded(
          // Inset from the sheet's edges (owner 2026-12-12).
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child:
                searching
                    ? PlanningSearchResults(
                      relationshipId: widget.relationshipId,
                      query: _query,
                      onOpen: widget.onPick,
                    )
                    : _AllPlans(
                      relationshipId: widget.relationshipId,
                      onPick: widget.onPick,
                    ),
          ),
        ),
      ],
    );
  }
}

class _AllPlans extends ConsumerWidget {
  const _AllPlans({required this.relationshipId, required this.onPick});

  final String relationshipId;
  final ValueChanged<PlanningRecentEntry> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = planningRecentListProvider(relationshipId);
    final state = ref.watch(provider);
    final theme = Theme.of(context);
    return state.when(
      loading: () => const _PlansSkeleton(count: 8),
      error:
          (_, _) => _Message(
            text:
                AppLocalizations.of(context)!.chat_planLoadFailed,
            action: TextButton(
              onPressed: () => ref.invalidate(provider),
              child: Text(AppLocalizations.of(context)!.chat_tryAgain),
            ),
          ),
      data: (data) {
        final plans = [...data.pinned, ...data.entries];
        if (plans.isEmpty) {
          return _Message(
            text:
                AppLocalizations.of(context)!.chat_planNone,
          );
        }
        final now = DateTime.now();
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 400) {
              ref.read(provider.notifier).loadMore();
            }
            return false;
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: plans.length + (data.loadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= plans.length) {
                return const _PlansSkeleton(count: 2, shrinkWrap: true);
              }
              final recent = plans[index];
              return InfoRowWidget(
                key: ValueKey('share-plan-${recent.entry.id}'),
                leadingWidget: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: planningCategoryFill(context, recent.categoryColor),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    planningIcon(recent.categoryIcon),
                    size: 20,
                    color: theme.colorScheme.surface,
                  ),
                ),
                title: recent.entry.title,
                subtitle: MyDateFormat.join([
                  recent.categoryName,
                  planningRowDate(recent.entry.lastActivityAt, now),
                ]),
                titleMaxLines: 1,
                subTitleMaxLines: 1,
                showDivider: index < plans.length - 1,
                disableTrailing: true,
                onTap: () => onPick(recent),
              );
            },
          ),
        );
      },
    );
  }
}

/// Rows shaped like the plan rows (a category tile, a title and a line),
/// the app's skeleton in place of a spinner.
class _PlansSkeleton extends StatelessWidget {
  const _PlansSkeleton({required this.count, this.shrinkWrap = false});

  final int count;
  final bool shrinkWrap;

  static const _widths = [0.6, 0.45, 0.7, 0.5, 0.65, 0.4, 0.55, 0.5];

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.chat_planLoading,
    child: ExcludeSemantics(
      child: ListView.builder(
        shrinkWrap: shrinkWrap,
        physics:
            shrinkWrap
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
        itemCount: count,
        itemBuilder:
            (context, i) => Padding(
              // The list around it has the side inset already.
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              child: Row(
                children: [
                  const SchimmerSkeleton(width: 40, height: 40, raduis: 10),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: SchimmerSkeletonRowLines(
                      title: _widths[i % _widths.length],
                      subtitle: 0.4,
                    ),
                  ),
                ],
              ),
            ),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}
