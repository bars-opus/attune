// Journal onboarding Spec 2 (plan
// docs/superpowers/plans/2026-12-03-journal-onboarding.md): the couples
// journal's setup, shown in place of the journal before its first home
// read (the first home read seeds the starter categories, and starters are
// add-only). At most three screens, each with "Skip setup":
//   1. About us's core questions neither partner has answered (Spec 1's
//      subset flow); none missing, or About us off: no screen 1.
//   2. One question by profile (AboutUsSetupAsk): the wedding date, the
//      next visit, the bills, the anniversary (About us's own question) or
//      date ideas; nothing known: no screen 2.
//   3. "What's on your minds right now?": the six picks ordered by fit,
//      without what screen 2 already made a plan for. None is fine.
// Finish first sends any About us answer still on this phone, then
// complete_planning_setup (the server seeds with About us, then makes the
// plans); a failure says so calmly and offers Try again, and nothing is
// seeded. "Not now" (and back on the first screen) leaves to where the
// person came from and records nothing, so the setup shows again next time;
// "Skip setup" is the lasting choice, for both partners.
import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/wheel_picker_sheet.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/couple_profile/presentation/about_us_journal_setup.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart'
    show AboutUsFlowExits, AboutUsQuestion;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_setup.dart';
import '../../domain/planning_setup_rules.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';

/// Whether the couple [relationshipId]'s journal still needs its setup
/// (get_planning_setup: never seeds), read before the first home read.
final planningSetupProvider = FutureProvider.autoDispose
    .family<PlanningSetupStatus, String>(
      (ref, relationshipId) =>
          ref.watch(planningRepositoryProvider).getSetup(relationshipId),
    );

enum _Screen { aboutUs, question, picks }

/// The setup, in place of the journal. [onFinished] gets the server's
/// answer to Finish (complete) or Skip setup (skip): the journal then
/// opens, its first home read seeding what fits.
class PlanningSetupFlow extends ConsumerStatefulWidget {
  const PlanningSetupFlow({
    super.key,
    required this.relationshipId,
    required this.onFinished,
    this.now,
  });

  final String relationshipId;
  final ValueChanged<PlanningSetupStatus> onFinished;

  /// Today, for the date wheels (tests pin it).
  final DateTime Function()? now;

  @override
  ConsumerState<PlanningSetupFlow> createState() => _PlanningSetupFlowState();
}

class _PlanningSetupFlowState extends ConsumerState<PlanningSetupFlow> {
  _Screen? _screen;
  bool _forward = true;
  final _shown = <_Screen>[];

  /// Fixed when screen 1 opens, so answering one doesn't move the others.
  List<AboutUsQuestion> _missing = const [];

  /// Fixed when screen 2 opens.
  AboutUsSetupAsk _ask = AboutUsSetupAsk.nothing;
  DateTime? _date;
  final _chosen = <String>{};

  /// Fixed when screen 3 opens.
  List<PlanningSetupPick> _order = const [];
  final _picks = <PlanningSetupPick>{};

  bool _busy = false;
  String? _error;
  int _errorCount = 0;

  AboutUsSetupFacts _facts() =>
      ref.read(aboutUsSetupFactsProvider(widget.relationshipId)).valueOrNull ??
      AboutUsSetupFacts.unknown;

  void _go(_Screen screen, {bool forward = true}) {
    setState(() {
      _forward = forward;
      _error = null;
      if (forward) _shown.add(screen);
      _screen = screen;
      final facts = _facts();
      switch (screen) {
        case _Screen.aboutUs:
          break;
        case _Screen.question:
          if (forward) {
            _ask = facts.ask;
            _date = null;
            _chosen.clear();
          }
        case _Screen.picks:
          if (forward) {
            _order = orderedSetupPicks(facts, screen2: _shownAsk);
            _picks.removeWhere((p) => !_order.contains(p));
          }
      }
    });
  }

  /// Screen 2's question, when screen 2 was shown.
  AboutUsSetupAsk get _shownAsk =>
      _shown.contains(_Screen.question) ? _ask : AboutUsSetupAsk.nothing;

  /// The first screen, once About us has answered (or can't).
  void _start(AboutUsSetupFacts facts) {
    _missing = facts.missing;
    if (_missing.isNotEmpty) return _go(_Screen.aboutUs);
    _afterAboutUs();
  }

  void _afterAboutUs() {
    if (_facts().ask == AboutUsSetupAsk.nothing) return _go(_Screen.picks);
    _go(_Screen.question);
  }

  void _back() {
    if (_shown.length < 2) return;
    _shown.removeLast();
    _go(_shown.last, forward: false);
  }

  /// "Not now": back to where the person came from. Nothing is recorded
  /// or seeded, so the setup shows again on the next open. A plain pop:
  /// the PopScope below turns only the system back into a step back.
  void _leave() {
    if (_busy) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  /// Back: the screen before, or, on the first screen, "Not now".
  void _backOrLeave() => _shown.length > 1 ? _back() : _leave();

  /// About us's questions inside the setup get the same ways out.
  AboutUsFlowExits _exits(AppLocalizations loc) => AboutUsFlowExits(
    links: [(loc.flow_notNow, _leave), (loc.planningSetup_skip, _skip)],
    onBackAtStart: _backOrLeave,
    busy: _busy,
    error: _error,
    errorCount: _errorCount,
  );

  Future<void> _send(Future<PlanningSetupStatus> Function() call) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final status = await call();
      if (!mounted) return;
      setState(() => _busy = false);
      widget.onFinished(status);
    } catch (_) {
      if (!mounted) return;
      final message = AppLocalizations.of(context)!.planningSetup_failed;
      setState(() {
        _busy = false;
        _error = message;
        _errorCount++;
      });
      SemanticsService.announce(message, Directionality.of(context));
    }
  }

  void _finish() => _send(() async {
    // The server seeds from its own About us, and starters are add-only:
    // an answer still on this phone goes first, or nothing is set up yet.
    final sent = await ref.read(aboutUsSetupSendOwedProvider)(
      widget.relationshipId,
    );
    if (!sent) throw const _AboutUsStillOwed();
    return ref
        .read(planningRepositoryProvider)
        .completeSetup(
          relationshipId: widget.relationshipId,
          answer: planningSetupAnswer(_shownAsk, date: _date, chosen: _chosen),
          picks: [
            for (final pick in _order)
              if (_picks.contains(pick)) pick,
          ],
          currency: planningDeviceCurrency(),
        );
  });

  void _skip() => _send(
    () => ref.read(planningRepositoryProvider).skipSetup(widget.relationshipId),
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final facts = ref.watch(aboutUsSetupFactsProvider(widget.relationshipId));
    final screen = _screen;
    if (screen == null) {
      if (facts.isLoading && !facts.hasValue) {
        return FlowFrame(
          title: loc.planningSetup_title,
          body: SchimmerSkeletonLines(semanticsLabel: loc.planningSetup_title),
        );
      }
      // About us answered, or couldn't be read (nothing known: screens 1
      // and 2 are skipped).
      final known = facts.valueOrNull ?? AboutUsSetupFacts.unknown;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _screen == null) _start(known);
      });
      return FlowFrame(
        title: loc.planningSetup_title,
        body: SchimmerSkeletonLines(semanticsLabel: loc.planningSetup_title),
      );
    }
    // The system back steps back as the on-screen arrow does; on the first
    // screen it leaves, as "Not now".
    return PopScope(
      canPop: _shown.length < 2,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _back();
      },
      child: SharedAxisStep(
        stepKey: screen,
        forward: _forward,
        child: switch (screen) {
          _Screen.aboutUs => AboutUsSetupQuestions(
            relationshipId: widget.relationshipId,
            questions: _missing,
            onDone: _afterAboutUs,
            exits: _exits(loc),
          ),
          _Screen.question when _ask == AboutUsSetupAsk.anniversary =>
            AboutUsSetupQuestions(
              relationshipId: widget.relationshipId,
              questions: const [AboutUsQuestion.anniversary],
              onDone: () => _go(_Screen.picks),
              exits: _exits(loc),
            ),
          _Screen.question => _question(context, loc),
          _Screen.picks => _picksScreen(context, loc),
        },
      ),
    );
  }

  // ---- screen 2 ----------------------------------------------------------

  Widget _question(BuildContext context, AppLocalizations loc) {
    final theme = Theme.of(context);
    final (title, hint) = switch (_ask) {
      AboutUsSetupAsk.weddingDate => (
        loc.planningSetup_weddingQuestion,
        loc.planningSetup_weddingHint,
      ),
      AboutUsSetupAsk.nextVisit => (
        loc.planningSetup_visitQuestion,
        loc.planningSetup_visitHint,
      ),
      AboutUsSetupAsk.bills => (
        loc.planningSetup_billsQuestion,
        loc.planningSetup_billsHint,
      ),
      _ => (loc.planningSetup_ideasQuestion, loc.planningSetup_ideasHint),
    };
    final dated =
        _ask == AboutUsSetupAsk.weddingDate ||
        _ask == AboutUsSetupAsk.nextVisit;
    final choices = switch (_ask) {
      AboutUsSetupAsk.bills => [
        for (final key in planningSetupBills) (key, _billLabel(loc, key)),
      ],
      AboutUsSetupAsk.dateIdeas => [
        for (final key in planningSetupDateIdeas) (key, _ideaLabel(loc, key)),
      ],
      _ => const <(String, String)>[],
    };
    return _Frame(
      title: title,
      hint: hint,
      onBack: _backOrLeave,
      error: _error,
      errorCount: _errorCount,
      busy: _busy,
      onSkip: _skip,
      skipLabel: loc.planningSetup_skip,
      notNowLabel: loc.flow_notNow,
      onNotNow: _leave,
      primaryLabel: loc.flow_continue,
      onPrimary: dated && _date == null ? null : () => _go(_Screen.picks),
      secondaryLabel: dated ? loc.planningSetup_notSure : null,
      onSecondary:
          dated
              ? () {
                setState(() => _date = null);
                _go(_Screen.picks);
              }
              : null,
      children: [
        if (dated)
          _DateRow(
            label:
                _ask == AboutUsSetupAsk.weddingDate
                    ? loc.planningSetup_weddingRow
                    : loc.planningSetup_visitRow,
            empty: loc.planningSetup_chooseDate,
            title: title,
            date: _date,
            today: (widget.now ?? DateTime.now)(),
            onPicked: (d) => setState(() => _date = d),
          )
        else
          for (final (key, label) in choices)
            AppChoiceCard(
              key: ValueKey('planning-setup-choice-$key'),
              label: label,
              multiple: true,
              selected: _chosen.contains(key),
              labelStyle: theme.textTheme.bodyLarge,
              onTap:
                  () => setState(() {
                    if (!_chosen.remove(key)) _chosen.add(key);
                  }),
            ),
      ],
    );
  }

  // ---- screen 3 ----------------------------------------------------------

  Widget _picksScreen(BuildContext context, AppLocalizations loc) {
    final theme = Theme.of(context);
    return _Frame(
      title: loc.planningSetup_picksQuestion,
      hint: loc.planningSetup_picksHint,
      onBack: _backOrLeave,
      error: _error,
      errorCount: _errorCount,
      busy: _busy,
      onSkip: _skip,
      skipLabel: loc.planningSetup_skip,
      notNowLabel: loc.flow_notNow,
      onNotNow: _leave,
      primaryLabel:
          _error == null ? loc.planningSetup_finish : loc.flow_tryAgain,
      onPrimary: _finish,
      children: [
        for (final pick in _order)
          AppChoiceCard(
            key: ValueKey('planning-setup-pick-${pick.name}'),
            label: _pickLabel(loc, pick),
            multiple: true,
            selected: _picks.contains(pick),
            labelStyle: theme.textTheme.bodyLarge,
            onTap:
                () => setState(() {
                  if (!_picks.remove(pick)) _picks.add(pick);
                }),
          ),
      ],
    );
  }
}

String _billLabel(AppLocalizations loc, String key) => switch (key) {
  'rent' => loc.planningSetup_billRent,
  'electricity' => loc.planningSetup_billElectricity,
  'water' => loc.planningSetup_billWater,
  'internet' => loc.planningSetup_billInternet,
  'tv' => loc.planningSetup_billTv,
  _ => loc.planningSetup_billOther,
};

String _ideaLabel(AppLocalizations loc, String key) => switch (key) {
  'dinner_out' => loc.planningSetup_ideaDinnerOut,
  'movies' => loc.planningSetup_ideaMovies,
  'cooking' => loc.planningSetup_ideaCooking,
  'walks' => loc.planningSetup_ideaWalks,
  'live_music' => loc.planningSetup_ideaLiveMusic,
  'games_night' => loc.planningSetup_ideaGamesNight,
  _ => loc.planningSetup_ideaNewFood,
};

String _pickLabel(AppLocalizations loc, PlanningSetupPick pick) =>
    switch (pick) {
      PlanningSetupPick.trip => loc.planningSetup_pickTrip,
      PlanningSetupPick.saving => loc.planningSetup_pickSaving,
      PlanningSetupPick.moving => loc.planningSetup_pickMoving,
      PlanningSetupPick.wedding => loc.planningSetup_pickWedding,
      PlanningSetupPick.baby => loc.planningSetup_pickBaby,
      PlanningSetupPick.todos => loc.planningSetup_pickTodos,
    };

/// Finish found an About us answer still on this phone (review I1).
class _AboutUsStillOwed implements Exception {
  const _AboutUsStillOwed();
}

/// One setup screen in the About us flow's frame (FlowFrame): the question
/// as the title, a hint, the answers, a calm error line, then the main
/// button, "Not sure yet" where it fits, "Not now" and "Skip setup".
class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.hint,
    required this.children,
    required this.onBack,
    required this.error,
    required this.errorCount,
    required this.busy,
    required this.onSkip,
    required this.skipLabel,
    required this.notNowLabel,
    required this.onNotNow,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String hint;
  final List<Widget> children;
  final VoidCallback onBack;
  final String? error;
  final int errorCount;
  final bool busy;
  final VoidCallback onSkip;
  final String skipLabel;
  final String notNowLabel;
  final VoidCallback onNotNow;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FlowFrame(
      title: title,
      hint: hint,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          if (error case final error?) ...[
            const SizedBox(height: Spacing.sm),
            FlowErrorLine(
              key: ValueKey('planning-setup-error-$errorCount'),
              text: error,
              liveRegion: true,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ],
      ),
      actions: [
        FlowPrimaryButton(
          label: primaryLabel,
          busy: busy,
          onPressed: onPrimary,
        ),
        if (secondaryLabel case final label?)
          FlowSecondaryButton(
            label: label,
            onPressed: busy ? () {} : onSecondary,
          ),
        FlowTextLink(
          label: notNowLabel,
          alignment: AlignmentDirectional.centerStart,
          onPressed: busy ? () {} : onNotNow,
        ),
        FlowTextLink(
          label: skipLabel,
          alignment: AlignmentDirectional.centerStart,
          onPressed: busy ? () {} : onSkip,
        ),
      ],
    );
  }
}

/// The app's date row (About us's): a tap opens the date wheel, from today
/// up to ten years on.
class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.empty,
    required this.title,
    required this.date,
    required this.today,
    required this.onPicked,
  });

  final String label;
  final String empty;
  final String title;
  final DateTime? date;
  final DateTime today;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showWheelPickerSheet(
      context,
      title: title,
      mode: WheelPickerMode.date,
      initial: date ?? first,
      minimum: first,
      maximum: DateTime(first.year + 10, first.month, first.day),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    return CardInkWell(
      margin: EdgeInsets.zero,
      enableFeedback: false,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: InfoRowWidget(
          key: const ValueKey('planning-setup-date'),
          title:
              date == null
                  ? label
                  : MyDateFormat.join([label, MyDateFormat.toDate(date)]),
          subtitle: date == null ? empty : '',
          icon: Icons.event_rounded,
          iconColor: Theme.of(context).colorScheme.primary,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.12),
          pinAvatar: false,
          showDivider: false,
          showTrailingArrow: true,
          onTap: () => unawaited(_pick(context)),
        ),
      ),
    );
  }
}
