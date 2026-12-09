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

const _lengths = {20: '20 min', 45: '45 min', 60: '1 hour', 120: '2 hours'};
const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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
      context.showErrorSnackbar('Could not do that. Please try again.');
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
  final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: 'Skip this week?',
      message: 'No problem — it’ll be back the week after.',
      confirmText: 'Skip it',
      cancelText: 'Keep it',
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
    _title = TextEditingController(
      text: r?.title ?? (t.id == 'custom' ? '' : t.title),
    );
    _cadence = r?.cadence ?? t.cadence;
    _weekday = r?.weekday ?? t.weekday;
    _hour = r?.hour ?? t.hour;
    _minute = r?.minute ?? t.minute;
    _length = r?.durationMin ?? t.durationMin;
    _templateId = r?.template ?? t.id;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save(String partner) async {
    if (_busy) return;
    if (_title.text.trim().isEmpty) {
      context.showErrorSnackbar('Give it a name');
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
    }, widget.ritual == null ? 'Sent to $partner.' : 'Saved.');
    if (mounted) setState(() => _busy = false);
  }

  RitualTemplate get _template => ritualTemplates.firstWhere(
    (t) => t.id == _templateId,
    orElse: () => ritualTemplates.last,
  );

  /// Another kind: its day, time and length fill in, and its name too
  /// unless they've named it themselves.
  void _applyTemplate(RitualTemplate t) {
    final named = _title.text.trim();
    setState(() {
      if (named.isEmpty || named == _template.title) {
        _title.text = t.id == 'custom' ? '' : t.title;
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
            label: t.title,
            subtitle: t.blurb,
            icon: t.icon,
          ),
      ],
    );
    if (id == null || !mounted) return;
    _applyTemplate(ritualTemplates.firstWhere((t) => t.id == id));
  }

  @override
  Widget build(BuildContext context) {
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        'your partner';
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
              title: isNew ? 'New ritual' : 'Change ritual',
              actionLabel: isNew ? 'Send to $partner' : 'Save',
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
                      title: 'Kind',
                      hint:
                          'A ritual is something small you do together on a set day, like a weekly date night or a Sunday check-in. Tap above to change the type of ritual you\'re creating.',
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
                                title: template.title,
                                subtitle: template.blurb,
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
                      title: 'Name',
                      hint: "What you'll both call it on the calendar.",
                      children: [
                        AppTextFormField(
                          controller: _title,
                          label: 'Name',
                          labelColor: labelColor,
                          hintText: 'Sunday walk, Pancake morning...',
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'When',
                      hint:
                          'It comes back on this day and time. Every 2 weeks works if weekly feels like a lot.',
                      children: [
                        SegmentedButton<RitualCadence>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: RitualCadence.weekly,
                              label: Text('Every week'),
                            ),
                            ButtonSegment(
                              value: RitualCadence.fortnightly,
                              label: Text('Every 2 weeks'),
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
                                label: Text(_short[d - 1]),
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
                          subtitle: 'Time',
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
                      title: 'How long',
                      hint:
                          'Long enough to enjoy, short enough to keep doing every time.',
                      children: [
                        Wrap(
                          spacing: Spacing.xs,
                          children: [
                            for (final e in _lengths.entries)
                              ChoiceChip(
                                label: Text(e.value),
                                selected: _length == e.key,
                                onSelected: withSelectionHaptic(
                                  (_) => setState(() => _length = e.key),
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
                        title:
                            'A ritual for ${coupleInSentence(ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull)}',
                        content:
                            'It gives you both something to look forward to, and keeps '
                            'you close when life gets busy. $partner gets it to say yes '
                            'to first.',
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
            title: ritual.whenFor(deviceTz),
            subtitle:
                paused
                    ? 'Paused'
                    : (next == null
                        ? ''
                        : 'Next: ${DateFormat.MMMEd().format(next)}'),
            icon: Icons.event_repeat_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
          ),
          if (!paused && ritual.nextEventId != null) ...[
            AppDivider(),
            InfoRowWidget(
              title: 'Skip ${DateFormat.MMMEd().format(next!)}',
              subtitle: 'No problem — it’ll be back the week after',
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
                    'Skipped this week.',
                  );
                }
              },
            ),
          ],
          AppDivider(),
          InfoRowWidget(
            title: 'Change time',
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
            title: paused ? 'Resume' : 'Pause',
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
                  paused ? 'Back on.' : 'Paused.',
                ),
          ),
          AppDivider(),
          InfoRowWidget(
            title: 'End this ritual',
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
      title: 'End this ritual?',
      message: 'Its future weeks come off both calendars.',
      confirmText: 'End it',
      cancelText: 'Keep it',
    );
              if (ok == true && context.mounted) {
                await _run(
                  context,
                  ref,
                  () => repo.setRitualStatus(ritual.id, 'ended'),
                  'Ended.',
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
              'Memories',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (memories.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
              child: Text(
                'After a week, add a line about it from Together.',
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
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        'Your partner';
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
          BottomSheetHeader(title: '$partner suggested a ritual'),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.md.w),
            child: Text(
              need.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          InfoRowWidget(
            title: ritual.whenFor(deviceTz),
            subtitle:
                _lengths[ritual.durationMin] ?? '${ritual.durationMin} min',
            icon: Icons.event_repeat_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
          ),
          AppDivider(),
          InfoRowWidget(
            title: "We're in",
            subtitle: 'It goes on both calendars every week',
            icon: Icons.check_circle_outline_rounded,
            showAvatar: false,
            showDivider: false,
            disableTrailing: true,
            onTap:
                () => _run(
                  context,
                  ref,
                  () => repo.decideRitual(need.itemId, accept: true),
                  'On your calendars.',
                ),
          ),
          AppDivider(),
          InfoRowWidget(
            title: 'Not now',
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
                  'Sent.',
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
      'Withdrawn.',
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final ritual = widget.ritual;
    final partner =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        'your partner';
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
        ritual.cadence == RitualCadence.weekly ? 'Every week' : 'Every 2 weeks';
    // Whose 19:00, when they live apart.
    final zone =
        deviceTz == null || deviceTz == ritual.tz
            ? ''
            : ' · ${ritual.tz.split('/').last.replaceAll('_', ' ')} time';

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
                        'Waiting for $partner',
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
                        fact(_short[ritual.weekday - 1], 'Day'),
                        const VerticalDivider(width: 1),
                        fact(time, 'Time'),
                        const VerticalDivider(width: 1),
                        fact(
                          _lengths[ritual.durationMin] ??
                              '${ritual.durationMin} min',
                          'How long',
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
                          '$often$zone',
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
              title: 'What happens next',
              content:
                  '$partner sees it under Needs you. Once they say yes, it goes on both your calendars.',
              backgroundColor: scheme.info.withValues(alpha: 0.1),
              borderColor: scheme.info,
              iconColor: scheme.info,
              textTheme: theme.textTheme,
            ),
            Gap(Spacing.lg),
            AppButton(
              label: 'Withdraw',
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
