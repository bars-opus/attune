import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/ui/glass/liquid_glass.dart';
import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz_providers;
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/together_need.dart';
import '../../domain/together_ritual.dart';
import '../../domain/together_story.dart';
import '../together_providers.dart';

/// The ritual lengths to choose from, in minutes.
const _lengths = [20, 45, 60, 120];

String _lengthLabel(AppLocalizations l, int minutes) =>
    minutes == 60 || minutes == 120
        ? l.together_lengthHours(minutes ~/ 60)
        : l.together_lengthMinutes(minutes);

/// Short weekday name; 2024-01-01 was a Monday.
String _shortDay(int weekday) =>
    DateFormat.E().format(DateTime(2024, 1, weekday));

Future<void> _sheet(
  BuildContext context,
  Widget child, {
  double? padding,
  double? maxHeight,
}) async {
  final message = await BottomSheetUtils.showDocumentationBottomSheet<String>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    widget: child,
    padding: padding,
    maxHeight: maxHeight,
  );
  if (message != null && context.mounted) context.showSuccessSnackbar(message);
}

void _refresh(WidgetRef ref) {
  ref.invalidate(togetherRitualsProvider);
  ref.invalidate(togetherRangeProvider);
  ref.invalidate(togetherNeedsProvider);
}

Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action,
  String done,
) async {
  try {
    await action();
    _refresh(ref);
    if (context.mounted) Navigator.of(context).pop(done);
  } catch (_) {
    if (context.mounted) {
      context.showErrorSnackbar(
        AppLocalizations.of(context)!.together_ritualCouldNot,
      );
    }
  }
}

/// "Add a ritual": straight into the editor (owner 2026-12-08: every kind
/// asks the same things), starting from Date night; the kind is a choice
/// on the editor itself.
Future<void> showRitualTemplatesSheet(
  BuildContext context,
  String relationshipId,
) => showRitualEditor(
  context,
  relationshipId,
  template: ritualTemplates.first,
);

Future<void> showRitualEditor(
  BuildContext context,
  String relationshipId, {
  RitualTemplate? template,
  TogetherRitual? ritual,
}) => _sheet(
  context,
  _RitualEditor(
    relationshipId: relationshipId,
    template: template,
    ritual: ritual,
  ),
  // Less room either side (owner 2026-12-08): the cards run wider.
  padding: Spacing.md,
);

Future<void> showRitualSheet(
  BuildContext context,
  String relationshipId,
  TogetherRitual ritual,
) => _sheet(
  context,
  _RitualSheet(relationshipId: relationshipId, ritual: ritual),
);

Future<void> showRitualProposalSheet(BuildContext context, TogetherNeed need) =>
    _sheet(context, _RitualProposalSheet(need: need));

/// My suggestion, still waiting on my partner: withdrawable.
Future<void> showSentRitualSheet(BuildContext context, TogetherRitual ritual) =>
    _sheet(
      context,
      _SentRitualSheet(ritual: ritual),
      padding: Spacing.md,
      // As tall as what it shows, not the whole screen.
      maxHeight: 640,
    );

/// "Skip this week?" — one light check so a mis-tap doesn't drop a date
/// (a skipped week can't be brought back). True when confirmed.
Future<bool> confirmRitualSkip(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: l.together_skipTitle,
      message: l.together_skipMessage,
      confirmText: l.together_skipIt,
      cancelText: l.together_keepIt,
    );
  return ok == true;
}

class _RitualEditor extends ConsumerStatefulWidget {
  const _RitualEditor({
    required this.relationshipId,
    this.template,
    this.ritual,
  });
  final String relationshipId;
  final RitualTemplate? template;
  final TogetherRitual? ritual;
  @override
  ConsumerState<_RitualEditor> createState() => _RitualEditorState();
}

class _RitualEditorState extends ConsumerState<_RitualEditor> {
  late final TextEditingController _title;
  late RitualCadence _cadence;
  late int _weekday;
  late int _hour;
  late int _minute;
  late int _length;
  late String _templateId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.ritual;
    final t = widget.template ?? ritualTemplates.last;
    _title = TextEditingController(text: r?.title);
    _cadence = r?.cadence ?? t.cadence;
    _weekday = r?.weekday ?? t.weekday;
    _hour = r?.hour ?? t.hour;
    _minute = r?.minute ?? t.minute;
    _length = r?.durationMin ?? t.durationMin;
    _templateId = r?.template ?? t.id;
  }

  bool _titleFilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The kind's name, in this language, until they name it themselves.
    if (!_titleFilled) {
      _titleFilled = true;
      final t = widget.template ?? ritualTemplates.last;
      if (widget.ritual == null && t.id != 'custom') {
        _title.text = t.titleOf(AppLocalizations.of(context)!);
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save(String partner) async {
    final l = AppLocalizations.of(context)!;
    if (_busy) return;
    if (_title.text.trim().isEmpty) {
      context.showErrorSnackbar(AppLocalizations.of(context)!.together_giveName);
      return;
    }
    setState(() => _busy = true);
    final existing = widget.ritual;
    final String tz =
        existing != null
            ? existing.tz
            : await ref.read(togetherDeviceTimezoneProvider.future);
    final draft = RitualDraft(
      template: _templateId,
      title: _title.text,
      cadence: _cadence,
      weekday: _weekday,
      hour: _hour,
      minute: _minute,
      durationMin: _length,
      tz: tz,
    );
    final repo = ref.read(togetherRepositoryProvider);
    if (!mounted) return;
    await _run(context, ref, () async {
      if (widget.ritual == null) {
        await repo.proposeRitual(widget.relationshipId, draft);
      } else {
        await repo.updateRitual(widget.ritual!.id, draft);
      }
    }, widget.ritual == null ? l.together_sentTo(partner) : l.together_saved);
    if (mounted) setState(() => _busy = false);
  }

  RitualTemplate get _template => ritualTemplates.firstWhere(
    (t) => t.id == _templateId,
    orElse: () => ritualTemplates.last,
  );

  /// Another kind: its day, time and length fill in, and its name too
  /// unless they've named it themselves.
  void _applyTemplate(RitualTemplate t) {
    final l = AppLocalizations.of(context)!;
    final named = _title.text.trim();
    setState(() {
      if (named.isEmpty || named == _template.titleOf(l)) {
        _title.text = t.id == 'custom' ? '' : t.titleOf(l);
      }
      _templateId = t.id;
      _cadence = t.cadence;
      _weekday = t.weekday;
      _hour = t.hour;
      _minute = t.minute;
      _length = t.durationMin;
    });
  }

  /// The kinds, in the app's glass menu grown from the row tapped.
  Future<void> _pickKind(BuildContext row) async {
    final box = row.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context)!;
    final id = await showGlassMenu<String>(
      context: row,
      anchorRect: box.localToGlobal(Offset.zero) & box.size,
      width: 320,
      rowDividers: true,
      variant: GlassVariant.dense,
      items: [
        for (final t in ritualTemplates)
          GlassMenuItem(
            value: t.id,
            label: t.titleOf(l),
            subtitle: t.blurbOf(l),
            icon: t.icon,
          ),
      ],
    );
    if (id == null || !mounted) return;
    _applyTemplate(ritualTemplates.firstWhere((t) => t.id == id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        l.together_yourPartnerLower;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = scheme.onSurface.withValues(alpha: 0.6);
    final time = DateFormat.jm().format(DateTime(2000, 1, 1, _hour, _minute));
    final template = _template;
    final isNew = widget.ritual == null;
    final info = scheme.info;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BottomSheetHeader(
              title: isNew ? l.together_newRitual : l.together_changeRitual,
              actionLabel: isNew ? l.together_sendTo(partner) : l.together_save,
              onPressed: _busy ? null : () => _save(partner),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: Spacing.sm,
                  bottom: Spacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The kind: a choice here, not a sheet of its own (owner
                    // 2026-12-08).
                    FormSectionCard(
                      key: const ValueKey('ritual-kind-card'),
                      headingBelow: true,
                      title: l.together_kind,
                      hint: l.together_kindHint,
                      children: [
                        Builder(
                          builder:
                              (row) => InfoRowWidget(
                                key: const ValueKey('ritual-kind'),
                                icon: template.icon,
                                // Centred on the row, like the time.
                                padAvatarTop: false,
                                iconSize: 20.h,
                                iconColor: scheme.primary,
                                showAvatar: false,
                                title: template.titleOf(l),
                                subtitle: template.blurbOf(l),
                                padding: const EdgeInsets.symmetric(
                                  vertical: Spacing.xs,
                                ),
                                showDivider: false,
                                trailing: Icon(
                                  Icons.unfold_more_rounded,
                                  size: 20,
                                  color: scheme.onSurfaceVariant,
                                ),
                                onTap: () => _pickKind(row),
                              ),
                        ),
                        // A line between the kind and the note under it.
                        const AppDivider(padding: EdgeInsets.only(top: Spacing.xs)),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: l.together_nameHeading,
                      hint: l.together_nameHint,
                      children: [
                        AppTextFormField(
                          controller: _title,
                          label: l.together_nameHeading,
                          labelColor: labelColor,
                          hintText: l.together_namePlaceholder,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: l.together_whenHeading,
                      hint: l.together_whenHint,
                      children: [
                        SegmentedButton<RitualCadence>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: RitualCadence.weekly,
                              label: Text(l.together_everyWeek),
                            ),
                            ButtonSegment(
                              value: RitualCadence.fortnightly,
                              label: Text(l.together_every2Weeks),
                            ),
                          ],
                          selected: {_cadence},
                          onSelectionChanged:
                              (s) => setState(() => _cadence = s.first),
                        ),
                        Gap(Spacing.sm),
                        Wrap(
                          spacing: Spacing.xs,
                          children: [
                            for (var d = 1; d <= 7; d++)
                              ChoiceChip(
                                label: Text(_shortDay(d)),
                                selected: _weekday == d,
                                onSelected: withSelectionHaptic(
                                  (_) => setState(() => _weekday = d),
                                ),
                              ),
                          ],
                        ),
                        // A line between the day chips and the time.
                        const AppDivider(padding: EdgeInsets.only(top: Spacing.xs)),
                        InfoRowWidget(
                          key: const ValueKey('ritual-time'),
                          // The time rolls over when a kind changes it.
                          titleBuilder:
                              (t) => AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                layoutBuilder:
                                    (current, previous) => Stack(
                                      alignment: AlignmentDirectional.centerStart,
                                      children: [...previous, if (current != null) current],
                                    ),
                                child: KeyedSubtree(
                                  key: ValueKey(time),
                                  child: t,
                                ),
                              ),
                          title: time,
                          subtitle: l.together_time,
                          icon: Icons.schedule_rounded,
                          // Centred on the row, not nudged down to the title.
                          padAvatarTop: false,
                          iconSize: 20.h,
                          iconColor: scheme.primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: Spacing.xs,
                          ),
                          showAvatar: false,
                          showDivider: true,
                          disableTrailing: true,
                          onTap:
                              () => showCupertinoDateTimeSheet(
                                context: context,
                                mode: CupertinoDatePickerMode.time,
                                initialDateTime: DateTime(
                                  2000,
                                  1,
                                  1,
                                  _hour,
                                  _minute,
                                ),
                                sheetHeight: 350.h,
                                onChanged:
                                    (v) => setState(() {
                                      _hour = v.hour;
                                      _minute = v.minute;
                                    }),
                              ),
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: l.together_howLong,
                      hint: l.together_howLongHint,
                      children: [
                        Wrap(
                          spacing: Spacing.xs,
                          children: [
                            for (final minutes in _lengths)
                              ChoiceChip(
                                label: Text(_lengthLabel(l, minutes)),
                                selected: _length == minutes,
                                onSelected: withSelectionHaptic(
                                  (_) => setState(() => _length = minutes),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    // What a ritual is and why it helps (new ones), for the
                    // couple by the name they chose ("couples" until then).
                    if (isNew)
                      SemanticContainerWidget(
                        key: const ValueKey('ritual-intro'),
                        icon: Icons.info_outline_rounded,
                        title: l.together_ritualIntroTitle(
                          coupleInSentence(
                            ref
                                .watch(coupleNameProvider(widget.relationshipId))
                                .valueOrNull,
                          ),
                        ),
                        content: l.together_ritualIntroBody(partner),
                        backgroundColor: info.withValues(alpha: 0.1),
                        borderColor: info,
                        iconColor: info,
                        textTheme: theme.textTheme,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RitualSheet extends ConsumerWidget {
  const _RitualSheet({required this.relationshipId, required this.ritual});
  final String relationshipId;
  final TogetherRitual ritual;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final repo = ref.read(togetherRepositoryProvider);
    final next = ritual.nextStartsAt;
    final paused = ritual.status == RitualStatus.paused;
    final deviceTz = ref.watch(togetherDeviceTimezoneProvider).valueOrNull;
    final memories =
        ref.watch(togetherRitualMemoriesProvider(ritual.id)).valueOrNull ??
        const <RitualMemory>[];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          BottomSheetHeader(title: ritual.title),
          InfoRowWidget(
            title: ritual.whenFor(l, deviceTz),
            subtitle:
                paused
                    ? l.together_paused
                    : (next == null
                        ? ''
                        : l.together_ritualNext(
                          DateFormat.MMMEd().format(next),
                        )),
            icon: Icons.event_repeat_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
          ),
          if (!paused && ritual.nextEventId != null) ...[
            AppDivider(),
            InfoRowWidget(
              title: l.together_skipDate(DateFormat.MMMEd().format(next!)),
              subtitle: l.together_skipSubtitle,
              icon: Icons.redo_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              onTap: () async {
                if (await confirmRitualSkip(context) && context.mounted) {
                  await _run(
                    context,
                    ref,
                    () => repo.skipRitualOccurrence(ritual.nextEventId!),
                    l.together_skippedWeek,
                  );
                }
              },
            ),
          ],
          AppDivider(),
          InfoRowWidget(
            title: l.together_changeTime,
            subtitle: '',
            icon: Icons.schedule_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap: () {
              final navigator = Navigator.of(context);
              final host = navigator.context;
              navigator.pop();
              showRitualEditor(host, relationshipId, ritual: ritual);
            },
          ),
          AppDivider(),
          InfoRowWidget(
            title: paused ? l.together_resume : l.together_pause,
            subtitle: '',
            icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap:
                () => _run(
                  context,
                  ref,
                  () => repo.setRitualStatus(
                    ritual.id,
                    paused ? 'active' : 'paused',
                  ),
                  paused ? l.together_backOn : l.together_pausedDone,
                ),
          ),
          AppDivider(),
          InfoRowWidget(
            title: l.together_endRitual,
            subtitle: '',
            icon: Icons.close_rounded,
            iconColor: Theme.of(context).colorScheme.error,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap: () async {
              final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: l.together_endRitualTitle,
      message: l.together_endRitualMessage,
      confirmText: l.together_endIt,
      cancelText: l.together_keepIt,
    );
              if (ok == true && context.mounted) {
                await _run(
                  context,
                  ref,
                  () => repo.setRitualStatus(ritual.id, 'ended'),
                  l.together_ended,
                );
              }
            },
          ),
          // Its memories, newest first — never a count (Phase 4 R9).
          AppDivider(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.md.w,
              Spacing.md,
              Spacing.md.w,
              Spacing.xs,
            ),
            child: Text(
              l.together_memories,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (memories.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
              child: Text(
                l.together_memoriesEmpty,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          for (final m in memories)
            InfoRowWidget(
              title: m.note ?? m.title,
              subtitle: DateFormat.MMMEd().format(m.day),
              icon: Icons.favorite_border_rounded,
              showAvatar: false,
              showDivider: false,
              disableTrailing: true,
              titleMaxLines: 2,
            ),
          Gap(Spacing.xl),
        ],
      ),
    );
  }
}

class _RitualProposalSheet extends ConsumerWidget {
  const _RitualProposalSheet({required this.need});
  final TogetherNeed need;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        l.together_yourPartner;
    final d = need.detail;
    final ritual = TogetherRitual.fromRow({
      'ritual_id': need.itemId,
      'template': d['template'],
      'title': need.title,
      'cadence': d['cadence'],
      'weekday': d['weekday'],
      'local_time': d['local_time'],
      'duration_min': d['duration_min'],
      'tz': d['tz'],
      'status': 'proposed',
    });
    final repo = ref.read(togetherRepositoryProvider);
    final deviceTz = ref.watch(togetherDeviceTimezoneProvider).valueOrNull;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          BottomSheetHeader(title: l.together_ritualProposalTitle(partner)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: Text(
              need.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          InfoRowWidget(
            title: ritual.whenFor(l, deviceTz),
            subtitle: _lengthLabel(l, ritual.durationMin),
            icon: Icons.event_repeat_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
          ),
          AppDivider(),
          InfoRowWidget(
            title: l.together_weAreIn,
            subtitle: l.together_weAreInHint,
            icon: Icons.check_circle_outline_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap:
                () => _run(
                  context,
                  ref,
                  () => repo.decideRitual(need.itemId, accept: true),
                  l.together_onYourCalendars,
                ),
          ),
          AppDivider(),
          InfoRowWidget(
            title: l.together_notNow,
            subtitle: '',
            icon: Icons.close_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap:
                () => _run(
                  context,
                  ref,
                  () => repo.decideRitual(need.itemId, accept: false),
                  l.together_sent,
                ),
          ),
          Gap(Spacing.xl),
        ],
      ),
    );
  }
}

/// My suggestion, waiting on my partner (owner 2026-12-08: more fun): the
/// ritual's icon breathing, an hourglass that turns over, its week at a
/// glance, and a plain way to take it back.
class _SentRitualSheet extends ConsumerStatefulWidget {
  const _SentRitualSheet({required this.ritual});
  final TogetherRitual ritual;

  @override
  ConsumerState<_SentRitualSheet> createState() => _SentRitualSheetState();
}

class _SentRitualSheetState extends ConsumerState<_SentRitualSheet>
    with TickerProviderStateMixin {
  // Three breaths, then still: alive without fidgeting forever.
  static const _breaths = 3;
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400 * _breaths),
  );
  // The hourglass keeps turning over while it waits (owner 2026-12-08):
  // a pause, then half a turn, again and again.
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wait.value = 1;
      _turn.stop();
    } else {
      if (!_wait.isAnimating && _wait.value == 0) _wait.forward();
      if (!_turn.isAnimating) _turn.repeat();
    }
  }

  @override
  void dispose() {
    _wait.dispose();
    _turn.dispose();
    super.dispose();
  }

  Future<void> _withdraw() async {
    setState(() => _busy = true);
    await _run(
      context,
      ref,
      () => ref
          .read(togetherRepositoryProvider)
          .setRitualStatus(widget.ritual.id, 'ended'),
      AppLocalizations.of(context)!.together_withdrawn,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ritual = widget.ritual;
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        l.together_yourPartnerLower;
    final deviceTz = ref.watch(togetherDeviceTimezoneProvider).valueOrNull;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = scheme.primary;
    final icon =
        ritualTemplates
            .firstWhere(
              (t) => t.id == ritual.template,
              orElse: () => ritualTemplates.last,
            )
            .icon;
    final time = DateFormat.jm().format(
      DateTime(2000, 1, 1, ritual.hour, ritual.minute),
    );
    final often =
        ritual.cadence == RitualCadence.weekly
            ? l.together_everyWeek
            : l.together_every2Weeks;
    // Whose 19:00, when they live apart.
    final cadenceLine =
        deviceTz == null || deviceTz == ritual.tz
            ? often
            : l.together_cadenceInZone(
              often,
              ritual.tz.split('/').last.replaceAll('_', ' '),
            );

    Widget fact(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const Gap(2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BottomSheetHeader(title: ''),
            Gap(Spacing.sm),
            // The ritual's icon, breathing while it waits.
            Center(
              child: AnimatedBuilder(
                animation: _wait,
                builder: (context, _) {
                  final phase = (_wait.value * _breaths) % 1;
                  final pulse = Curves.easeOut.transform(phase);
                  return SizedBox.square(
                    dimension: 120,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: 1 + 0.45 * pulse,
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(
                                alpha: _wait.isAnimating
                                    ? 0.22 * (1 - pulse)
                                    : 0,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color.alphaBlend(
                              accent.withValues(alpha: 0.14),
                              scheme.neutral,
                            ),
                          ),
                          child: Icon(icon, size: 40, color: accent),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Gap(Spacing.sm),
            Text(
              ritual.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.sm),
            // "Waiting for Harold", the hourglass turning over and over.
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.xs,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _turn,
                      builder: (context, child) {
                        final phase = _turn.value;
                        final flip =
                            phase < 0.6
                                ? 0.0
                                : Curves.easeInOutBack.transform(
                                  (phase - 0.6) / 0.4,
                                );
                        // Half a turn; the glass looks the same either way
                        // up, so each turn runs on from the last.
                        return Transform.rotate(
                          angle: flip * math.pi,
                          child: child,
                        );
                      },
                      child: Icon(
                        Icons.hourglass_empty_rounded,
                        size: 18,
                        color: accent,
                      ),
                    ),
                    Gap(Spacing.xs),
                    // A long name ends in … rather than spilling out.
                    Flexible(
                      child: Text(
                        l.together_waitingFor(partner),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Gap(Spacing.lg),
            // Its week at a glance.
            CardInkWell(
              key: const ValueKey('sent-ritual-card'),
              margin: EdgeInsets.zero,
              semanticContainer: false,
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        fact(_shortDay(ritual.weekday), l.together_day),
                        const VerticalDivider(width: 1),
                        fact(time, l.together_time),
                        const VerticalDivider(width: 1),
                        fact(
                          _lengthLabel(l, ritual.durationMin),
                          l.together_howLong,
                        ),
                      ],
                    ),
                  ),
                  const AppDivider(
                    padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_repeat_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      Gap(Spacing.xs),
                      Flexible(
                        child: Text(
                          cadenceLine,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Gap(Spacing.md),
            // What happens next, as an info note (owner 2026-12-08).
            SemanticContainerWidget(
              key: const ValueKey('sent-ritual-info'),
              icon: Icons.info_outline_rounded,
              title: l.together_whatNext,
              content: l.together_whatNextBody(partner),
              backgroundColor: scheme.info.withValues(alpha: 0.1),
              borderColor: scheme.info,
              iconColor: scheme.info,
              textTheme: theme.textTheme,
            ),
            Gap(Spacing.lg),
            AppButton(
              label: l.together_withdraw,
              variant: ButtonVariant.outline,
              width: double.infinity,
              isLoading: _busy,
              onPressed: _busy ? null : _withdraw,
            ),
            Gap(Spacing.xl),
          ],
        ),
      ),
    );
  }
}
