// The date idea library under the couple's own ideas (owner 2026-12-07): a
// pool to browse by section, filter and search, each idea explained with
// things to do. Liking or planning one adds it to the couple's ideas (by
// name); ideas already there show above, not here.
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/notes/note_search.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/date_idea_library.dart';
import '../../domain/planning_idea_icon.dart';
import '../planning_ui.dart';

/// Ideas a section shows before "Show all", with no filter or search.
const dateIdeaSectionPreview = 4;

/// What the library sheet chose.
enum DateIdeaChoice { add, plan }

/// The bank's search, typed in the app bar (owner 2026-12-07, as the
/// personal journal's): null while closed. Keyed by the bank's plan.
final planningIdeaSearchProvider = StateProvider.autoDispose
    .family<String?, String>((ref, entryId) => null);

/// The app bar's search field for the bank; Cancel or back closes it.
class DateIdeaSearchField extends ConsumerStatefulWidget {
  const DateIdeaSearchField({super.key, required this.entryId});

  final String entryId;

  @override
  ConsumerState<DateIdeaSearchField> createState() =>
      _DateIdeaSearchFieldState();
}

class _DateIdeaSearchFieldState extends ConsumerState<DateIdeaSearchField> {
  late final _controller = TextEditingController(
    text: ref.read(planningIdeaSearchProvider(widget.entryId)) ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _set(String q) =>
      ref.read(planningIdeaSearchProvider(widget.entryId).notifier).state = q;

  void _close() {
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(planningIdeaSearchProvider(widget.entryId).notifier).state = null;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Back closes search first, then the plan.
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: NoteSearchField(
      key: const ValueKey('date-idea-search'),
      hintText: AppLocalizations.of(context)!.planning_entScrSearchIdeas,
      controller: _controller,
      onChanged: (q) {
        if (q.isEmpty) _controller.clear();
        _set(q);
      },
      onSubmitted: _set,
      onCancel: _close,
    ),
  );
}

/// The categories under "You both liked this": the couple's own ideas in
/// the section their library idea is in (their own wording first, under
/// "Your own ideas"), with the library's other ideas beside them.
class DateIdeaLibraryView extends StatefulWidget {
  const DateIdeaLibraryView({
    super.key,
    required this.query,
    required this.ownItems,
    required this.onList,
    required this.ownRow,
    required this.onHeart,
    required this.onOpen,
    this.mineOnly = false,
    this.searching = false,
    this.topGap = Spacing.sm,
    this.addField,
  });

  /// "Add an idea": the last row of "Your own ideas"' grey box (owner
  /// 2026-12-07), so that group shows even before they have any. Not
  /// while searching.
  final Widget? addField;

  /// Room above the categories (more under "You both liked this").
  final double topGap;

  /// Search is open: the filters step aside (and don't apply) so results
  /// start at the top (owner 2026-12-07).
  final bool searching;

  /// The bank's search, shared with the couple's own ideas.
  final String query;

  /// The couple's ideas to place (not matches), already searched and
  /// filtered by "Only my likes".
  final List<PlanningItem> ownItems;

  /// Name keys ([dateIdeaNameKey]) of every idea on the couple's list.
  final Set<String> onList;

  /// A row for one of the couple's own ideas (hearts, swipe, its sheet).
  final Widget Function(PlanningItem item) ownRow;
  final ValueChanged<DateIdea> onHeart;
  final ValueChanged<DateIdea> onOpen;

  /// "Only my likes": the library's other ideas step aside.
  final bool mineOnly;

  @override
  State<DateIdeaLibraryView> createState() => _DateIdeaLibraryViewState();
}

/// The group of the couple's ideas the library doesn't have.
const _ownGroup = 'own';

class _DateIdeaLibraryViewState extends State<DateIdeaLibraryView> {
  DateIdeaSection? _section;
  final _tags = <DateIdeaTag>{};

  /// The groups as last built, for an open "Show all" sheet to follow (a
  /// like there moves a row as it does here).
  final _shown = ValueNotifier<List<(String, String, IconData, List<Widget>)>>(
    const [],
  );

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dl = AppLocalizations.of(context)!;
    final scheme = theme.colorScheme;
    final query = widget.query.trim();
    final section = widget.searching ? null : _section;
    final tags = widget.searching ? const <DateIdeaTag>{} : _tags;
    final filtering = section != null || tags.isNotEmpty || query.isNotEmpty;
    final own = {for (final i in widget.ownItems) dateIdeaNameKey(i.text): i};
    // The library ideas this view may show: the couple's own placed, the
    // rest offered unless they are on the list another way (a match, or
    // searched away) or only my likes are shown.
    final ideas = dateIdeasMatching(
      dl,
      query: widget.mineOnly ? '' : query,
      section: section,
      tags: tags,
    );
    // Each category A to Z, theirs and the library's together, so a glance
    // finds one (owner 2026-12-07).
    final bySection = <DateIdeaSection, List<(String, Widget)>>{};
    void put(DateIdeaSection s, String name, Widget row) =>
        (bySection[s] ??= []).add((dateIdeaNameKey(name), row));
    final placed = <String>{};
    for (final i in ideas) {
      final key = dateIdeaNameKey(i.title(dl));
      final mine = own[key];
      if (mine != null) {
        placed.add(key);
        put(i.section, mine.text, widget.ownRow(mine));
      } else if (!widget.mineOnly && !widget.onList.contains(key)) {
        put(i.section, i.title(dl), _row(i));
      }
    }
    // A library idea of theirs the search left out of [ideas] (it matched
    // their note, say) still shows, in its section.
    for (final i in widget.ownItems) {
      final key = dateIdeaNameKey(i.text);
      final lib = dateIdeaNamed(i.text);
      if (lib == null || placed.contains(key)) continue;
      if (section != null && lib.section != section) continue;
      if (!tags.every(lib.tags.contains)) continue;
      put(lib.section, i.text, widget.ownRow(i));
    }
    List<Widget> sorted(List<(String, Widget)> rows) =>
        (rows..sort((a, b) => a.$1.compareTo(b.$1))).map((r) => r.$2).toList();
    final groups = <(String, String, IconData, List<Widget>)>[
      for (final s in DateIdeaSection.values)
        if (bySection[s] case final rows? when rows.isNotEmpty)
          (s.name, s.label(dl), s.icon, sorted(rows)),
    ];
    // Their own wording, first: no section, so none when one is chosen.
    final custom = sorted([
      for (final i in widget.ownItems)
        if (dateIdeaNamed(i.text) == null)
          (dateIdeaNameKey(i.text), widget.ownRow(i)),
    ]);
    final adding = widget.addField != null && !widget.searching;
    if ((custom.isNotEmpty || adding) && section == null && tags.isEmpty) {
      groups.insert(0, (
        _ownGroup,
        AppLocalizations.of(context)!.planning_ideaLibOwnGroup,
        Icons.lightbulb_outline_rounded,
        custom,
      ));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _shown.value = groups;
    });
    return Column(
      key: const ValueKey('date-idea-library'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Gap(widget.topGap),
        if (!widget.searching) ...[
          _chips([
            for (final s in DateIdeaSection.values)
              AppFilterChip(
                key: ValueKey('date-idea-section-${s.name}'),
                label: s.label(dl),
                avatarIcon: s.icon,
                selected: _section == s,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (v) => setState(() => _section = v ? s : null),
              ),
          ]),
          _chips([
            for (final t in DateIdeaTag.values)
              AppFilterChip(
                key: ValueKey('date-idea-tag-${t.name}'),
                label: t.label(dl),
                selected: _tags.contains(t),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected:
                    (v) => setState(() => v ? _tags.add(t) : _tags.remove(t)),
              ),
          ]),
          // Room before the first category (owner 2026-12-07).
          const Gap(Spacing.lg),
        ],
        if (widget.searching) const Gap(Spacing.sm),
        if (groups.isEmpty)
          Padding(
            key: const ValueKey('date-idea-none'),
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            child: Text(
              AppLocalizations.of(context)!.planning_ideaLibNoMatch,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (key, label, icon, rows) in groups)
          // Browsing: a few deep, "Show all" for the rest. A section, a
          // filter or a search: every one.
          _group(
            theme,
            key,
            label,
            icon,
            rows,
            capped: !filtering,
            footer:
                key == _ownGroup && adding
                    ? Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: Spacing.md,
                        top: Spacing.sm,
                        bottom: Spacing.xs,
                      ),
                      child: widget.addField,
                    )
                    : null,
          ),
      ],
    );
  }

  Widget _chips(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (n, c) in chips.indexed) ...[
          if (n > 0) const Gap(Spacing.xs),
          c,
        ],
      ],
    ),
  );

  Widget _group(
    ThemeData theme,
    String key,
    String label,
    IconData icon,
    List<Widget> rows, {
    required bool capped,
    Widget? footer,
  }) {
    final more = rows.length - dateIdeaSectionPreview;
    final shown = capped ? rows.take(dateIdeaSectionPreview).toList() : rows;
    return Padding(
      key: ValueKey('date-idea-group-$key'),
      // Room between the categories (owner 2026-12-07).
      padding: const EdgeInsets.only(bottom: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The section, and "Show all" at its far end (owner 2026-12-07).
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
                const Gap(Spacing.xs),
                Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
                if (capped && more > 0)
                  TextButton(
                    key: ValueKey('date-idea-more-$key'),
                    onPressed: () => _showAll(key, label),
                    child: Text(AppLocalizations.of(context)!.planning_progressShowAll),
                  ),
              ],
            ),
          ),
          _box([...shown, if (footer != null) footer]),
        ],
      ),
    );
  }

  /// Every idea of one category in a sheet (owner 2026-12-07: clearer than
  /// growing the box in place). It follows the page, so a like or a delete
  /// there shows at once.
  void _showAll(String key, String label) {
    BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.neutral,
      widget: Column(
        key: ValueKey('date-idea-all-$key'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BottomSheetHeader(title: label),
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: _shown,
              builder: (context, groups, _) {
                final rows =
                    groups.where((g) => g.$1 == key).firstOrNull?.$4 ??
                    const <Widget>[];
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: Spacing.lg,
                    bottom: Spacing.md,
                  ),
                  child:
                      rows.isEmpty
                          ? Text(
                            AppLocalizations.of(context)!.planning_ideaLibNoneHere,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                          : _box(rows),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// The ideas on one grey container, as the couple's own (dividers
  /// between).
  Widget _box(List<Widget> rows) => Container(
    padding: const EdgeInsetsDirectional.only(
      start: Spacing.md,
      top: Spacing.xs,
      bottom: Spacing.xs,
    ),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(BorderRadiusTokens.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, r) in rows.indexed) ...[
          if (n > 0) const AppDivider(),
          r,
        ],
      ],
    ),
  );

  Widget _row(DateIdea idea) {
    final theme = Theme.of(context);
    final dl = AppLocalizations.of(context)!;
    final scheme = theme.colorScheme;
    final tone = planningTone(context, planningIdeaColor(idea.title(dl)));
    return InfoRowWidget(
      key: ValueKey('date-idea-${idea.key}'),
      title: idea.title(dl),
      titleStyle: theme.textTheme.titleSmall?.copyWith(
        color: scheme.onSurface,
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
      ),
      subtitle: idea.about(dl),
      titleMaxLines: 2,
      subTitleMaxLines: 2,
      showDivider: false,
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      onTap: () => widget.onOpen(idea),
      leadingWidget: ExcludeSemantics(
        child: CircleAvatar(
          radius: 20,
          backgroundColor: tone.container,
          child: Icon(
            planningIdeaIcon(idea.title(dl)),
            size: 22,
            color: tone.onContainer,
          ),
        ),
      ),
      trailing: IconButton(
        key: ValueKey('date-idea-heart-${idea.key}'),
        tooltip: AppLocalizations.of(context)!.planning_ideaLibLike(idea.title(dl)),
        icon: Icon(
          Icons.favorite_border_rounded,
          color: scheme.onSurfaceVariant,
        ),
        onPressed: () => widget.onHeart(idea),
      ),
    );
  }
}

/// What the idea is and things to do on it: the library sheet's body, and
/// a card on the couple's own idea when it is a library one.
class DateIdeaAboutCard extends StatelessWidget {
  const DateIdeaAboutCard({super.key, required this.idea});

  final DateIdea idea;

  @override
  Widget build(BuildContext context) {
    final dl = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurface.withValues(alpha: 0.6),
    );
    return CardInkWell(
      key: ValueKey('date-idea-about-${idea.key}'),
      elevation: 0,
      semanticContainer: false,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppLocalizations.of(context)!.planning_ideaLibAbout, style: muted),
          const Gap(Spacing.xs),
          Text(idea.about(dl), style: theme.textTheme.bodyMedium),
          const Gap(Spacing.md),
          Text(AppLocalizations.of(context)!.planning_ideaLibThingsToDo, style: muted),
          const Gap(Spacing.xs),
          for (final a in idea.activities(dl))
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                  const Gap(Spacing.sm),
                  Expanded(child: Text(a, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A library idea's sheet: what it is, things to do, then add it to the
/// couple's ideas or plan it. Null when put away.
Future<DateIdeaChoice?> showDateIdeaSheet(
  BuildContext context,
  DateIdea idea, {
  bool canPlan = true,
}) => BottomSheetUtils.showDocumentationBottomSheet<DateIdeaChoice>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _DateIdeaSheet(idea: idea, canPlan: canPlan),
);

class _DateIdeaSheet extends StatelessWidget {
  const _DateIdeaSheet({required this.idea, required this.canPlan});

  final DateIdea idea;
  final bool canPlan;

  @override
  Widget build(BuildContext context) {
    final dl = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tone = planningTone(context, planningIdeaColor(idea.title(dl)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: ''),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(Spacing.lg),
                Row(
                  children: [
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: tone.container,
                        child: Icon(
                          planningIdeaIcon(idea.title(dl)),
                          size: 26,
                          color: tone.onContainer,
                        ),
                      ),
                    ),
                    const Gap(Spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(idea.title(dl), style: theme.textTheme.titleLarge),
                          Text(
                            [
                              idea.section.label(dl),
                              for (final t in idea.tags) t.label(dl),
                            ].join(' - '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(Spacing.lg),
                DateIdeaAboutCard(idea: idea),
                const Gap(Spacing.xl),
                AppButton(
                  key: const ValueKey('date-idea-sheet-add'),
                  label: AppLocalizations.of(context)!.planning_ideaLibAddToOurs,
                  variant: ButtonVariant.outline,
                  iconData: Icons.add_rounded,
                  onPressed:
                      () => popPlanningSheet(context, DateIdeaChoice.add),
                ),
                if (canPlan) ...[
                  const Gap(Spacing.sm),
                  AppButton(
                    key: const ValueKey('date-idea-sheet-plan'),
                    label: AppLocalizations.of(context)!.planning_ideaLibPlanThis,
                    iconData: Icons.event_available_rounded,
                    onPressed:
                        () => popPlanningSheet(context, DateIdeaChoice.plan),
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
