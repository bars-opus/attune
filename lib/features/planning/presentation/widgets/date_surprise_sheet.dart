/// Round 7 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
/// Surprise us — any date idea at random, the library's and the couple's
/// own (owner 2026-12-08) — and
/// "Plan this date", which turns an idea into a plan from the Date nights
/// template. The pick stays on this phone: nothing is sent to the partner
/// until a plan is made.
library;

import 'dart:async';
import 'dart:math';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';

import 'date_surprise_reveal.dart';
import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../../data/planning_repository.dart' show PlanningRepository;
import '../../domain/date_idea_library.dart' show dateIdeaNameKey;
import '../../domain/date_surprise.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../screens/planning_entry_screen.dart';
import 'planning_block_picker.dart';

/// Date nights v2: asks "When's the date?" (a date, or Not yet), then makes
/// the plan from the template with the idea's note and link, and opens it.
/// Closing the question makes nothing. Errors show as Planning's own.
Future<void> planDateFromIdea(
  BuildContext context,
  WidgetRef ref, {
  required String relationshipId,
  required String categoryId,
  required PlanningItem idea,
  String? categoryName,
}) async {
  final when = await pickPlanningLink(
    context,
    title: AppLocalizations.of(context)!.planning_surpriseWhen,
    current: null,
    sheetKey: const ValueKey('planning-date-when-sheet'),
    options: [
      PlanningLinkOption(
        id: _pickDate,
        title: AppLocalizations.of(context)!.planning_newPlanPickDate,
        subtitle: '',
        icon: Icons.event_rounded,
      ),
      PlanningLinkOption(
        id: _notYet,
        title: AppLocalizations.of(context)!.planning_newPlanDatesLater,
        subtitle: AppLocalizations.of(context)!.planning_surpriseNotYetHint,
        icon: Icons.schedule_rounded,
      ),
    ],
  );
  if (when == null || !context.mounted) return;
  DateTime? date;
  if (when == _pickDate) {
    date = await pickPlanningDate(context);
    if (!context.mounted) return;
  }
  // An earlier try for this idea and date that got no answer may have made
  // the plan: the same id again returns it, so there is one (review 2).
  final last = _planRetry[idea.id];
  final id = last != null && last.date == date ? last.id : const Uuid().v4();
  _planRetry[idea.id] = (date: date, id: id);
  try {
    final PlanningEntryDetail detail;
    try {
      detail = await ref
          .read(planningRepositoryProvider)
          .planDateIdea(
            id: id,
            ideaId: idea.id,
            date: date,
            currency: planningDeviceCurrency(),
          );
    } on PlanningNetwork {
      rethrow; // kept: it may have landed
    } catch (_) {
      _planRetry.remove(idea.id);
      rethrow;
    }
    _planRetry.remove(idea.id);
    // "Last time" reads the new plan once it has passed (review 7).
    ref.invalidate(planningIdeaLastDatesProvider);
    // The idea's link became a Link block: fetch its preview, as adding
    // one in the plan does.
    final media = ref.read(planningMediaGatewayProvider);
    for (final b in detail.blocks) {
      if (b.type == PlanningBlockType.link && b.linkUrl != null && b.linkPreview == null) {
        unawaited(media.requestLinkPreview(b.id).then((_) {}, onError: (Object _) {}));
      }
    }
    ref.invalidate(
      planningEntriesProvider((
        relationshipId: relationshipId,
        categoryId: categoryId,
        group: 'open',
      )),
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      planningRoute(
        PlanningEntryScreen(
          relationshipId: relationshipId,
          entryId: detail.entry.id,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      ),
    );
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Plan this date tries with no answer, by idea: the date and plan id sent.
final _planRetry = <String, ({DateTime? date, String id})>{};

const _pickDate = 'date';
const _notYet = 'later';

/// Surprise us picks with this (owner 2026-12-08); a test sets its own.
final dateSurpriseRandomProvider = Provider<Random>((ref) => Random());

/// Opens Surprise us. "Plan this date" closes the sheet and makes the plan:
/// a library idea goes onto their ideas list first, as the library's own
/// "Plan this date" does.
Future<void> showDateSurpriseSheet(
  BuildContext context,
  WidgetRef ref, {
  required String relationshipId,
  required String categoryId,
  required String ideasEntryId,
  required String? ideasBlockId,
  String? categoryName,
}) async {
  final pick = await BottomSheetUtils.showDocumentationBottomSheet<DateSurprisePick>(
    context: context,
    showButtons: false,
    widget: _DateSurpriseSheet(ideasEntryId: ideasEntryId, ideasBlockId: ideasBlockId),
  );
  if (pick == null || !context.mounted) return;
  final PlanningItem idea;
  try {
    final had = pick.item;
    if (had != null) {
      idea = had;
    } else if (ideasBlockId == null) {
      throw const PlanningNotFound();
    } else {
      idea = await _onTheList(ref.read(planningRepositoryProvider), ideasEntryId, ideasBlockId, pick.title);
    }
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
    return;
  }
  if (!context.mounted) return;
  await planDateFromIdea(
    context,
    ref,
    relationshipId: relationshipId,
    categoryId: categoryId,
    idea: idea,
    categoryName: categoryName,
  );
}

/// [title] on the couple's ideas list: added, or the one already there.
Future<PlanningItem> _onTheList(PlanningRepository repo, String entryId, String blockId, String title) async {
  try {
    return await repo.savePick(id: const Uuid().v4(), blockId: blockId, label: title);
  } on PlanningPickDuplicate {
    final d = await repo.getEntry(entryId);
    final there = [
      for (final b in d.blocks)
        if (b.id == blockId)
          for (final i in b.items)
            if (dateIdeaNameKey(i.text) == dateIdeaNameKey(title)) i,
    ].firstOrNull;
    if (there == null) rethrow;
    return there;
  }
}

class _DateSurpriseSheet extends ConsumerStatefulWidget {
  const _DateSurpriseSheet({required this.ideasEntryId, required this.ideasBlockId});
  final String ideasEntryId;
  final String? ideasBlockId;

  @override
  ConsumerState<_DateSurpriseSheet> createState() => _DateSurpriseSheetState();
}

class _DateSurpriseSheetState extends ConsumerState<_DateSurpriseSheet> {
  /// Every idea, once their own list is read (the library alone if it
  /// could not be).
  List<DateSurprisePick>? _pool;
  final _shown = <String>{};
  DateSurprisePick? _idea;
  bool _loading = true;

  /// The shuffle ticks only while picking (not while it fades out).
  final _turning = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _turning.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // After the first frame: the pick reads reduce motion from the context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pick();
    });
  }

  Future<List<DateSurprisePick>> _loadPool() async {
    final l = AppLocalizations.of(context)!;
    try {
      final repo = ref.read(planningRepositoryProvider);
      final d = await repo.getEntry(widget.ideasEntryId);
      final own = [
        for (final b in d.blocks)
          if (b.type == PlanningBlockType.pickList) ...b.items,
      ];
      final block = widget.ideasBlockId;
      // Planned in the last 30 days: not again so soon.
      final last = block == null
          ? const <String, DateTime>{}
          : await repo.ideaLastDates(block).catchError((Object _) => const <String, DateTime>{});
      final today = ref.read(planningTodayProvider);
      return dateSurprisePool(own, l: l, lastPlanned: last, since: today.subtract(const Duration(days: 30)));
    } catch (_) {
      // Offline: the library still has plenty.
      return dateSurprisePool(const [], l: l);
    }
  }

  Future<void> _pick() async {
    _turning.value = true;
    setState(() => _loading = true);
    // The shuffle shows long enough to read as a pick (owner 2026-12-07).
    final shuffle = MediaQuery.disableAnimationsOf(context)
        ? Future<void>.value()
        : Future<void>.delayed(dateSurpriseMinShuffle);
    final pool = _pool ??= await _loadPool();
    await shuffle;
    if (!mounted) return;
    _turning.value = false;
    setState(() {
      _idea = dateSurpriseNext(
        pool,
        shown: _shown,
        last: _idea?.key,
        random: ref.read(dateSurpriseRandomProvider),
      );
      _loading = false;
    });
  }

  Widget _body(BuildContext context) {
    // Picking (Another too): the kinds of date turning.
    if (_loading) {
      return DateSurpriseShuffle(key: const ValueKey('surprise-loading'), turning: _turning);
    }
    final idea = _idea;
    if (idea == null) {
      final theme = Theme.of(context);
      return Padding(
        key: const ValueKey('surprise-none'),
        padding: const EdgeInsets.symmetric(vertical: Spacing.md),
        child: Text(
          AppLocalizations.of(context)!.planning_surpriseNone,
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.outline),
        ),
      );
    }
    return DateSurpriseReveal(key: ValueKey('surprise-${idea.key}'), pick: idea);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final idea = _idea;
    final showActions = idea != null && !_loading;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(
          // Just the close (owner 2026-12-07): the reveal says it.
          title: '',
          close: true,
          onPressed: () => popPlanningSheet<DateSurprisePick>(context),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The idea swaps in place: it rises in, or only fades with
                // reduce motion.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.topStart,
                    children: [...previous, if (current != null) current],
                  ),
                  transitionBuilder: (child, animation) {
                    final fade = FadeTransition(opacity: animation, child: child);
                    if (reduceMotion) return fade;
                    return SlideTransition(
                      position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(animation),
                      child: fade,
                    );
                  },
                  child: _body(context),
                ),
                if (showActions) ...[
                  const Gap(Spacing.lg),
                  AppButton(
                    label: AppLocalizations.of(context)!.planning_ideaLibPlanThis,
                    iconData: Icons.event_available_rounded,
                    onPressed: () => popPlanningSheet<DateSurprisePick>(context, idea),
                  ),
                  const Gap(Spacing.xs),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.casino_outlined),
                      label: Text(AppLocalizations.of(context)!.planning_surpriseAnother),
                      onPressed: _pick,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
