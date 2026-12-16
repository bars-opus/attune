// Our time together (owner 2026-12-08): the days-together count on the
// Conversations card opens it once About us has "Together since".
//
// Laid out after the owner's reference (a wallet's "current value" page):
// a dark page with a green glow at its foot, then a white sheet.
//   - the red hearts (the only red on the page), then "Days together" and
//     the count, large;
//   - a strip of bars: the year from the last anniversary to the next;
//   - "Together since" and the date, and the days to the anniversary;
//   - the white sheet: days, hours, minutes, seconds, ticking.
// The rows will open things later.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:flutter/scheduler.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart'
    show AboutUsTarget;
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/domain/together_time.dart';
import 'package:attune/features/couple_profile/presentation/about_us_copy.dart'
    show sinceText;
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart'
    show openAboutUsQuestion;
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart'
    show coupleProfileProvider;
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart'
    show AboutUsQuestion;
import 'package:attune/features/couple_profile/presentation/widgets/together_breakdown_card.dart';
import 'package:attune/features/couple_profile/presentation/widgets/together_hearts_hero.dart';
import 'package:attune/features/couple_profile/presentation/widgets/together_love_note.dart';
import 'package:attune/features/planning/domain/planning_countdown.dart'
    show planningCountdownLines;
import 'package:attune/features/timeline/presentation/widgets/calendar_day_sheet.dart'
    show showCalendarDaySheet;
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart'
    show togetherRangeProvider;
import 'package:attune/features/stories/data/story_read_repository.dart'
    show StoryDayCount;
import 'package:attune/features/stories/presentation/providers/story_providers.dart'
    show StoryDayRangeKey, storyDayCountsProvider;
import 'package:attune/core/widgets/pull_to_grow.dart';
import 'package:attune/core/widgets/count_up_number.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show FrictionSimulation;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

// The page's own palette: dark whatever the app's theme, as the reference.
const Color _ink = Color(0xFF0B0C0B);
const Color _inkLow = Color(0xFF151715);
const Color _glow = Color(0xFF2B5A1E);
const Color _grey = Color(0xFF9A9A9A);
const Color _pill = Color(0xFF262626);
const Color _off = Color(0xFF3A3A3A);
const Color _green = Color(0xFF6CC94B);
const Color _heart = Color(0xFFE5484D);
const Color _sheet = Colors.white;

/// The strip's bars, as the reference.
const int togetherBars = 19;

/// The hearts' size, at the top.
const double _heartSize = 112;

class TogetherSinceScreen extends ConsumerWidget {
  const TogetherSinceScreen({
    super.key,
    required this.relationshipId,
    this.now,
  });

  final String relationshipId;

  /// Today, for tests; the clock otherwise.
  final DateTime? now;

  /// The app's theme turned dark for this page: the back button, the
  /// skeleton and the text all read on the dark page.
  static ThemeData _dark(ThemeData base) => base.copyWith(
    brightness: Brightness.dark,
    colorScheme: base.colorScheme.copyWith(
      brightness: Brightness.dark,
      surface: _pill,
      onSurface: Colors.white,
      onSurfaceVariant: _grey,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = AboutUsTarget.shared(relationshipId);
    final profile = ref.watch(coupleProfileProvider(target));
    return Theme(
      data: _dark(Theme.of(context)),
      // A see-through bar over the page: the hearts rise behind it, and the
      // page scrolls under it. The app bar stays put; only what's under it
      // waits.
      child: Scaffold(
        backgroundColor: _ink,
        extendBodyBehindAppBar: true,
        appBar: const CircleAppBar(
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        body: switch (profile) {
          AsyncValue(:final CoupleProfile value) => _Body(
            profile: value,
            target: target,
            now: now ?? DateTime.now(),
            fixedNow: now,
          ),
          AsyncValue(hasError: true) => _Message(
            AppLocalizations.of(context)!.coupleProfile_togetherLoadFailed,
          ),
          _ => const _Skeleton(),
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.profile,
    required this.target,
    required this.now,
    this.fixedNow,
  });

  final CoupleProfile profile;
  final AboutUsTarget target;
  final DateTime now;

  /// A fixed moment (tests): the breakdown stays still.
  final DateTime? fixedNow;

  void _ask(BuildContext context) =>
      openAboutUsQuestion(context, target, AboutUsQuestion.together);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final since = profile.togetherSince;
    final canAsk = !profile.readOnly;
    // Taken away since the card was tapped: ask again.
    if (since == null) {
      return _Message(
        loc.coupleProfile_togetherEmpty,
        action: canAsk ? loc.coupleProfile_togetherAdd : null,
        onAction: canAsk ? () => _ask(context) : null,
      );
    }
    final days = daysTogetherCount(since.date, now);
    final next = since.hasDay ? nextAnniversary(since.date, now) : null;
    final today = next != null && DateUtils.isSameDay(next.next, now);
    final media = MediaQuery.of(context);
    final header = _Header(
      relationshipId: target.relationshipId!,
      days: days,
      since: since,
      next: next,
      now: now,
      plays: today ? 2 : 1,
      onAsk: canAsk ? () => _ask(context) : null,
    );
    return _Collapsing(
      header: header,
      sheet:
          since.hasDay
              ? Column(
                children: [
                  TogetherBreakdownCard(since: since.date, now: fixedNow),
                  // How far they've come, and the day's message (owner
                  // 2026-12-08).
                  TogetherLoveNote(since: since.date, today: now, days: days),
                ],
              )
              : null,
      bottom: media.padding.bottom,
    );
  }
}

/// The page's scroll (owner 2026-12-08): the dark part stays where it is
/// and draws back (fading, a little smaller) as the white sheet slides up
/// over it, until the sheet meets the bar. The sheet is at least that tall,
/// so the dark part can always go all the way.
class _Collapsing extends StatefulWidget {
  const _Collapsing({
    required this.header,
    required this.sheet,
    required this.bottom,
  });

  final Widget header;

  /// The white sheet's rows; null: no sheet (no full date yet).
  final Widget? sheet;

  /// The phone's bottom inset.
  final double bottom;

  @override
  State<_Collapsing> createState() => _CollapsingState();
}

class _CollapsingState extends State<_Collapsing> {
  final _scroll = ScrollController();

  /// How far the page scrolls while the dark part draws back.
  static const double _drawBack = 360;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, box) {
        // Fully up, the sheet's (raised) top meets the bar's foot.
        final sheetMin = box.maxHeight - top - _Sheet.overlap;
        return Stack(
          children: [
            // Under the sheet, white to the foot of the page, so pulling
            // past the end never shows the dark page below it.
            if (sheet != null)
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 400,
                child: ColoredBox(color: _sheet),
              ),
            ListView(
              key: const ValueKey('together-since-scroll'),
              controller: _scroll,
              // Elastic at the top on every phone: the pull grows the heart.
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              children: [
                AnimatedBuilder(
                  animation: _scroll,
                  child: _Pull(scroll: _scroll, child: widget.header),
                  builder: (context, header) {
                    final offset =
                        _scroll.hasClients && _scroll.offset > 0
                            ? _scroll.offset
                            : 0.0;
                    final p = (offset / _drawBack).clamp(0.0, 1.0);
                    // Held in place while the list moves under it, so the
                    // sheet comes up over it. Only what's on the dark fades
                    // and draws back; the dark and its green glow stay
                    // exactly as they are (owner 2026-12-08).
                    return Transform.translate(
                      offset: Offset(0, offset),
                      child: DecoratedBox(
                        key: const ValueKey('together-glow'),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_ink, _inkLow, _glow],
                            stops: [0, 0.6, 1],
                          ),
                        ),
                        child: Opacity(
                          opacity: 1 - p,
                          child: Transform.scale(
                            scale: 1 - 0.08 * p,
                            alignment: Alignment.topCenter,
                            child: header,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (sheet != null)
                  _Sheet(
                    bottom: widget.bottom,
                    minHeight: sheetMin,
                    child: sheet,
                  )
                else
                  SizedBox(height: widget.bottom + Spacing.xl),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The page's scroll, for the heart: pulled down past the top, the heart
/// grows with the pull ([PullToGrow]).
class _Pull extends InheritedWidget {
  const _Pull({required this.scroll, required super.child});

  final ScrollController scroll;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Pull>()?.scroll;

  @override
  bool updateShouldNotify(_Pull old) => old.scroll != scroll;
}

/// Everything on the dark: hearts, count, strip, since and the days
/// to the anniversary, over the green glow.
class _Header extends StatelessWidget {
  const _Header({
    required this.relationshipId,
    required this.days,
    required this.since,
    required this.next,
    required this.now,
    required this.plays,
    required this.onAsk,
  });

  final int days;
  final TogetherSince since;
  final ({DateTime next, int number, DateTime previous})? next;
  final DateTime now;
  final int plays;

  /// Asks for the day (only a month or year given); null when read-only.
  final VoidCallback? onAsk;

  /// The couple: the strip's days open their calendar.
  final String relationshipId;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final format = NumberFormat.decimalPattern();
    final next = this.next;
    final lines =
        next == null
            ? null
            : planningCountdownLines(
              addedAt: next.previous,
              target: next.next,
              today: now,
              maxLines: 1 << 20,
            );
    final left = lines?.left;
    // The glow is the page's (_Collapsing), so it never moves with this.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ContentWidth.form),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Spacing.lg,
            // Under the bar (the page runs behind it).
            MediaQuery.paddingOf(context).top,
            Spacing.lg,
            Spacing.xl + 28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The hearts: the only red on the page. Pulled down at the
              // top, they grow with the pull (owner 2026-12-08).
              PullToGrow(
                scroll: _Pull.of(context),
                child: TogetherHeartsHero(
                  days: days,
                  color: _heart,
                  glow: _heart.withValues(alpha: 0.28),
                  onColor: Colors.white,
                  size: _heartSize,
                  showCount: false,
                  plays: plays,
                ),
              ),
              Text(
                AppLocalizations.of(context)!.coupleProfile_daysTogetherTitle,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(color: _grey),
              ),
              const SizedBox(height: Spacing.xs),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  // Counts up 0, 1, 2 … to the days (owner 2026-12-09).
                  child: Consumer(
                    builder: (context, ref, _) => CountUpNumber(
                    key: const ValueKey('together-days'),
                    count: days,
                    duration: const Duration(milliseconds: 1400),
                    format: format.format,
                    // A soft tick as each number changes (owner
                    // 2026-12-10): up to one a frame on a big count.
                    onStep:
                        (_) => ref
                            .read(soundServiceProvider)
                            .play(AppSound.togetherCountTick),
                    // Large, as the reference's figure (owner 2026-12-08);
                    // the FittedBox keeps a long count on one line.
                    style: text.displayLarge?.copyWith(
                      fontSize: 55,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xl + Spacing.md),
              _Strip(
                // A full date: a bar a day, from the day they got together
                // to the next anniversary.
                relationshipId: relationshipId,
                since: since.date,
                now: now,
                days: next == null ? null : days,
                left: left,
              ),
              const SizedBox(height: Spacing.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The date only (owner 2026-12-08).
                        Text(
                          sinceText(since),
                          key: const ValueKey('together-since-date'),
                          style: text.bodyLarge?.copyWith(
                            color: _green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  if (left != null)
                    _Trailing(
                      key: const ValueKey('together-to-anniversary'),
                      text: switch (left) {
                        0 =>
                          AppLocalizations.of(
                            context,
                          )!.coupleProfile_anniversaryToday,
                        _ => AppLocalizations.of(
                          context,
                        )!.coupleProfile_anniversaryIn(left),
                      },
                      icon: Icons.cake_outlined,
                    )
                  else if (onAsk != null)
                    _Trailing(
                      key: const ValueKey('together-add-day'),
                      text: AppLocalizations.of(context)!.coupleProfile_addTheDay,
                      icon: Icons.add_circle_outline_rounded,
                      onTap: onAsk,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The strip: a bar a day, from the day they got together to the next
/// anniversary (owner 2026-12-08). The bars keep their size and spacing
/// ([togetherBars] fill the width) and the row slides: every day they've
/// had together is a green bar to the left, today is green, and each day
/// still to go is a grey bar to the right, the last the anniversary.
///
/// Each bar is a day on the calendar. The bar in the middle is the day
/// shown: white, with its date over the strip; sliding settles a bar in
/// the middle, and each one passing gives a light tick, as a date wheel.
/// Tapping a bar (or the date) brings it to the middle and opens that
/// day: the calendar's own day sheet, with what happened. Under the bars,
/// a dot where the day has something on the calendar (neutral, owner
/// 2026-12-08), a small heart on the day they got together and each
/// anniversary since, and the cake under the next one.
///
/// On opening, today is in the middle, and the green to its left lights
/// up bar by bar; reduce motion, at once and no slides. No full date yet:
/// no countdown, so a still row of grey bars.
class _Strip extends ConsumerStatefulWidget {
  const _Strip({
    required this.relationshipId,
    required this.since,
    required this.now,
    required this.days,
    required this.left,
  });

  final String relationshipId;

  /// The day they got together: bar 0.
  final DateTime since;
  final DateTime now;

  /// Days together (today's bar); null without a full date.
  final int? days;

  /// Days to the next anniversary; null without a full date.
  final int? left;

  @override
  ConsumerState<_Strip> createState() => _StripState();
}

/// The space between two bars.
const double _barGap = 10;

/// A bar's height.
const double _barHeight = 60;

/// The bar in the middle: a little taller than the rest (owner 2026-12-08).
const double _focusHeight = 68;

/// The marks' row under the bars (dot, heart, cake).
const double _markRow = 12;

/// A day's dot, and the dot of the day in the middle (larger, owner
/// 2026-12-10).
const double _dot = 5;
const double _dotFocused = 14; // owner 2026-12-11: bigger when centred

class _StripState extends ConsumerState<_Strip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;
  ScrollController? _scroll;

  /// One bar and the space after it.
  double _extent = 0;

  /// The bar in the middle.
  late int _centre = widget.days ?? 0;

  /// The first bar in view on opening: the green lights from here.
  int _firstShown = 0;

  /// Moving it ourselves (a tap): no ticks on the way.
  bool _moving = false;

  /// The frame of the last bar click: a fling passes a bar every frame,
  /// so clicks are at most one each 35 ms (owner 2026-12-10).
  Duration? _clickedAt;

  int get _count => (widget.days ?? 0) + 1 + (widget.left ?? 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fill.value = 1;
    } else if (!_started) {
      _started = true;
      // After the hearts have met, so the two don't compete.
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _fill.forward();
      });
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  DateTime _dateOf(int i) =>
      DateTime(widget.since.year, widget.since.month, widget.since.day + i);

  void _onScroll() {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients || _extent == 0) return;
    final centre = (scroll.offset / _extent).round().clamp(0, _count - 1);
    if (centre == _centre) return;
    setState(() => _centre = centre);
    if (_moving) return;
    ref.read(hapticsProvider).selection();
    // A soft click as each day passes the middle (owner 2026-12-10).
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final last = _clickedAt;
    if (last == null ||
        now < last ||
        now - last >= const Duration(milliseconds: 35)) {
      _clickedAt = now;
      // The days to come click deeper (owner 2026-12-10).
      ref
          .read(soundServiceProvider)
          .play(
            centre > (widget.days ?? 0)
                ? AppSound.togetherBarTickFuture
                : AppSound.togetherBarTick,
          );
    }
  }

  Future<void> _goTo(int i) async {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    final to = i.clamp(0, _count - 1) * _extent;
    _moving = true;
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        scroll.jumpTo(to);
      } else {
        await scroll.animateTo(
          to,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      }
    } finally {
      _moving = false;
    }
  }

  /// Brings [i] to the middle and opens its day.
  Future<void> _open(int i) async {
    ref.read(hapticsProvider).selection();
    await _goTo(i);
    if (!mounted) return;
    // Opened from the navigator's context, above this page's dark theme:
    // the calendar's own day sheet, exactly as the calendar shows it
    // (owner 2026-12-08), not dark text on its light sheet.
    await showCalendarDaySheet(
      context: Navigator.of(context).context,
      relationshipId: widget.relationshipId,
      date: _dateOf(i),
    );
  }

  /// The anniversaries on the strip (theirs since, and the next): bar ->
  /// which one.
  Map<int, int> _anniversaries() {
    final since = widget.since;
    final out = <int, int>{};
    for (var n = 1; ; n++) {
      final last = DateTime(since.year + n, since.month + 1, 0).day;
      final day = DateTime(
        since.year + n,
        since.month,
        math.min(since.day, last),
      );
      final i = daysTogetherCount(since, day);
      if (i >= _count) break;
      out[i] = n;
    }
    return out;
  }

  /// The days that have anything on the calendar (plans, reminders,
  /// moments, events, stories), from the months around the middle one (the
  /// calendar's own month reads, shared with the day sheet), as bars.
  Set<int> _busy() {
    final centre = _dateOf(_centre);
    final out = <int>{};
    final first = DateTime(
      widget.since.year,
      widget.since.month,
      widget.since.day,
    );
    for (var m = -1; m <= 1; m++) {
      final start = DateTime(centre.year, centre.month + m, 1);
      final items =
          ref
              .watch(
                togetherRangeProvider((
                  relationshipId: widget.relationshipId,
                  start: start,
                  end: DateTime(start.year, start.month + 1, 0),
                )),
              )
              .valueOrNull ??
          const <TogetherItem>[];
      for (final item in items) {
        if (item.day.isBefore(first)) continue;
        final i = daysTogetherCount(first, item.day);
        if (i < _count) out.add(i);
      }
      // And the month's stories (owner 2026-12-08: the dot is anything on
      // the calendar), from the same counts the calendar and the day sheet
      // read.
      final stories =
          ref
              .watch(
                storyDayCountsProvider(
                  StoryDayRangeKey.month(
                    relationshipId: widget.relationshipId,
                    day: start,
                  ),
                ),
              )
              .valueOrNull ??
          const <StoryDayCount>[];
      for (final story in stories) {
        if (story.itemCount <= 0) continue;
        final day = DateTime(
          story.occurredOn.year,
          story.occurredOn.month,
          story.occurredOn.day,
        );
        if (day.isBefore(first)) continue;
        final i = daysTogetherCount(first, day);
        if (i < _count) out.add(i);
      }
    }
    return out;
  }

  String _label(int i, Map<int, int> anniversaries) {
    final days = widget.days!;
    final loc = AppLocalizations.of(context)!;
    if (i == days) {
      return MyDateFormat.join([
        loc.coupleProfile_stripToday,
        loc.coupleProfile_stripDay(i),
      ]);
    }
    final n = anniversaries[i];
    final what =
        i == 0
            ? loc.coupleProfile_stripFirstDay
            : n != null
            ? loc.coupleProfile_stripAnniversary(ordinal(n), n)
            : i < days
            ? loc.coupleProfile_stripDay(i)
            : i - days == 1
            ? loc.coupleProfile_stripTomorrow
            : loc.coupleProfile_stripInDays(i - days);
    return MyDateFormat.join([MyDateFormat.toDate(_dateOf(i)), what]);
  }

  Widget _bar(int index, Color color) => DecoratedBox(
    key: ValueKey('together-bar-$index'),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
  );

  /// A day's bar on the strip: the middle one taller, growing and settling
  /// as it comes and goes (at once with reduce motion).
  Widget _dayBar(int index, Color color, bool focused) => SizedBox(
    height: _focusHeight,
    width: double.infinity,
    child: Center(
      child: AnimatedContainer(
        duration:
            MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        height: focused ? _focusHeight : _barHeight,
        width: double.infinity,
        child: _bar(index, color),
      ),
    ),
  );

  Widget? _mark(int i, Map<int, int> anniversaries, Set<int> busy) {
    final days = widget.days!;
    // The next anniversary, still to come: the cake.
    if (i == _count - 1 && i > days) {
      return Icon(
        Icons.cake_rounded,
        key: ValueKey('together-cake-$i'),
        size: _markRow,
        color: _green,
      );
    }
    // The day it began, and each anniversary since: a small heart.
    if (i == 0 || anniversaries.containsKey(i)) {
      return Icon(
        Icons.favorite_rounded,
        key: ValueKey('together-heart-$i'),
        size: _markRow,
        color: _heart,
      );
    }
    // Something on the calendar that day. In the middle it grows, so the
    // day you're on stands out (owner 2026-12-10).
    if (busy.contains(i)) {
      final focused = i == _centre;
      return AnimatedContainer(
        key: ValueKey('together-dot-$i'),
        duration:
            MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        width: focused ? _dotFocused : _dot,
        height: focused ? _dotFocused : _dot,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: focused ? 1 : 0.85),
          shape: BoxShape.circle,
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final left = widget.left;
    if (days == null || left == null) {
      return SizedBox(
        height: _barHeight,
        // Stretched: an empty box in a row is otherwise 0 tall.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < togetherBars; i++) ...[
              if (i > 0) const SizedBox(width: _barGap),
              Expanded(child: _bar(i, _off)),
            ],
          ],
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    final anniversaries = _anniversaries();
    final busy = _busy();
    final label = _label(_centre, anniversaries);
    return Semantics(
      label:
          AppLocalizations.of(context)!.coupleProfile_stripSemantics(
            AppLocalizations.of(context)!.coupleProfile_stripDaysTogether(days),
            AppLocalizations.of(
              context,
            )!.coupleProfile_stripDaysToAnniversary(left),
          ),
      value: label,
      increasedValue:
          _centre + 1 < _count ? _label(_centre + 1, anniversaries) : null,
      decreasedValue: _centre > 0 ? _label(_centre - 1, anniversaries) : null,
      onIncrease: _centre + 1 < _count ? () => _goTo(_centre + 1) : null,
      onDecrease: _centre > 0 ? () => _goTo(_centre - 1) : null,
      onTap: () => _open(_centre),
      hint: AppLocalizations.of(context)!.coupleProfile_stripHint,
      excludeSemantics: true,
      child: Column(
        children: [
          // The day in the middle; a tap opens it.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _open(_centre),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  key: const ValueKey('together-strip-label'),
                  maxLines: 1,
                  style: text.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const Icon(
            Icons.arrow_drop_down_rounded,
            size: 22,
            color: Colors.white,
          ),
          SizedBox(
            height: _focusHeight + Spacing.sm + _dotFocused,
            child: LayoutBuilder(
              builder: (context, box) {
                // The bars' width: [togetherBars] of them fill the row.
                final width =
                    (box.maxWidth - (togetherBars - 1) * _barGap) /
                    togetherBars;
                final extent = width + _barGap;
                // Room at both ends, so the first and last bars can come to
                // the middle; bar i is in the middle at extent * i.
                final side = box.maxWidth / 2 - width / 2;
                if (_scroll == null) {
                  _firstShown = math.max(0, days - (side / extent).floor());
                  _scroll = ScrollController(initialScrollOffset: days * extent)
                    ..addListener(_onScroll);
                } else if (_extent != 0 && _extent != extent) {
                  // A new width (turned): keep the same day in the middle.
                  final keep = _centre;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _scroll!.hasClients) {
                      _scroll!.jumpTo(keep * extent);
                    }
                  });
                }
                _extent = extent;
                return AnimatedBuilder(
                  animation: _fill,
                  builder: (context, _) {
                    // The green in view lights bar by bar up to today.
                    final through =
                        _firstShown +
                        ((days - _firstShown + 1) *
                                Curves.easeOut.transform(_fill.value))
                            .ceil();
                    return ListView.builder(
                      key: const ValueKey('together-strip'),
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      physics: _SnapToBar(extent: extent),
                      padding: EdgeInsets.only(
                        left: side,
                        right: side - _barGap,
                      ),
                      itemExtent: extent,
                      itemCount: _count,
                      itemBuilder: (context, i) {
                        final color =
                            i == _centre
                                ? Colors.white
                                : i <= days && i < through
                                ? _green
                                : _off;
                        final mark = _mark(i, anniversaries, busy);
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _open(i),
                          child: Padding(
                            padding: const EdgeInsets.only(right: _barGap),
                            child: Column(
                              children: [
                                _dayBar(i, color, i == _centre),
                                const SizedBox(height: Spacing.sm),
                                SizedBox(
                                  // As tall as the centred dot, so the strip
                                  // doesn't cut it off.
                                  height: _dotFocused,
                                  child: OverflowBox(
                                    maxWidth: _dotFocused,
                                    maxHeight: _dotFocused,
                                    child: mark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Settles a bar in the middle when a slide ends; bounces at the ends.
class _SnapToBar extends ScrollPhysics {
  const _SnapToBar({required this.extent, super.parent});

  final double extent;

  @override
  _SnapToBar applyTo(ScrollPhysics? ancestor) => _SnapToBar(
    extent: extent,
    parent: buildParent(const BouncingScrollPhysics().applyTo(ancestor)),
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Past an end: bounce back, as ever.
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    // Where the fling would come to rest, then the nearest bar to that.
    final rest =
        velocity.abs() < tolerance.velocity
            ? position.pixels
            : FrictionSimulation(0.135, position.pixels, velocity).finalX;
    final target = ((rest / extent).round() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// The right end of the since row: green words and an icon.
class _Trailing extends StatelessWidget {
  const _Trailing({
    super.key,
    required this.text,
    required this.icon,
    this.onTap,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: _green, fontWeight: FontWeight.w600);
    // Long words or large text wrap, never overflow.
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(text, style: style, textAlign: TextAlign.end)),
        const SizedBox(width: Spacing.sm),
        Icon(icon, color: _green, size: 24),
      ],
    );
    if (onTap == null) return Flexible(child: row);
    return Flexible(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(padding: const EdgeInsets.all(4), child: row),
        ),
      ),
    );
  }
}

/// The white sheet: rounded top, a handle, then [child].
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child, required this.bottom, this.minHeight = 0});

  /// How far the sheet comes up over the glow's foot.
  static const double overlap = 28;

  final Widget child;
  final double bottom;

  /// At least this tall: up to the bar, so the dark part can draw back
  /// all the way.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      // Over the glow's foot, as the reference.
      offset: const Offset(0, -overlap),
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        alignment: Alignment.topCenter,
        decoration: const BoxDecoration(
          color: _sheet,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(top: Spacing.md, bottom: bottom + Spacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.form),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// While About us loads: the page's shapes, still, under the app bar.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
    key: const ValueKey('together-since-skeleton'),
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.fromLTRB(
      Spacing.lg,
      MediaQuery.paddingOf(context).top,
      Spacing.lg,
      0,
    ),
    children: const [
      SizedBox(
        height: _heartSize + 96,
        child: Center(
          child: SchimmerSkeleton(
            width: _heartSize,
            height: _heartSize,
            shape: BoxShape.circle,
          ),
        ),
      ),
      Center(child: SchimmerSkeleton(width: 120, height: 20, raduis: 6)),
      SizedBox(height: Spacing.sm),
      Center(child: SchimmerSkeleton(width: 200, height: 52, raduis: 10)),
      SizedBox(height: Spacing.xl + Spacing.md),
      // The strip: its date line and marker, the bars, their marks.
      Center(child: SchimmerSkeleton(width: 200, height: 18, raduis: 6)),
      SizedBox(height: 32),
      SchimmerSkeleton(width: double.infinity, height: 68, raduis: 8),
      SizedBox(height: 20),
      SizedBox(height: Spacing.xl),
      SchimmerSkeleton(width: double.infinity, height: 48, raduis: 8),
    ],
  );
}

/// A line in the middle of the page, with a button when there's something
/// to do about it.
class _Message extends StatelessWidget {
  const _Message(this.text, {this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border_rounded, size: 48, color: _heart),
            const SizedBox(height: Spacing.md),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
            ),
            if (action != null) ...[
              const SizedBox(height: Spacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: _ink,
                ),
                onPressed: onAction,
                child: Text(action!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
