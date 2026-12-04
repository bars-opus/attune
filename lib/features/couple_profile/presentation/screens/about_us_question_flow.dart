import 'dart:async';

import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/widgets/app_radio.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/app/theme/app_theme.dart' show ColorSchemeExtension;
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/wheel_picker_sheet.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/about_us_copy.dart';
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The six About us questions (Spec 1 §3.8 AU1-AU6), in the spec's order.
enum AboutUsQuestion { stage, together, married, living, children, anniversary }

/// The questions to ask: AU3 only when Married.
List<AboutUsQuestion> aboutUsSequence(CoupleStage? stage) => [
  AboutUsQuestion.stage,
  AboutUsQuestion.together,
  if (stage == CoupleStage.married) AboutUsQuestion.married,
  AboutUsQuestion.living,
  AboutUsQuestion.children,
  AboutUsQuestion.anniversary,
];

/// AU1-AU6, one question per screen (Spec 1 §3.8): every one skippable
/// ("Skip", bottom left), step dots ("2 of 5"), a "why" line and "More about
/// this" on each; each answer saved as it is given (offline: queued on this
/// phone, §3.14). With [only], just that question (an edit from the About
/// us screen, or Together's "Add your anniversary"), saved, then [onDone].
/// With [questions] (journal onboarding "ask once": the ones still
/// missing, see about_us_missing.dart), just those, in that order, as the
/// first-time flow asks them ("1 of 3" over the subset, Skip, saved on
/// Continue), then [onDone].
/// A read-only profile (paused, inside the ending window) is said, with
/// its end date, and asks nothing.
/// With About us off ([coupleProfileEnabledProvider]) it shows nothing,
/// fetches nothing and closes, wherever it was opened from.
class AboutUsQuestionFlow extends ConsumerStatefulWidget {
  const AboutUsQuestionFlow({
    super.key,
    required this.target,
    required this.onDone,
    this.only,
    this.questions,
    this.partnerName,
    this.now,
    this.exits,
  }) : assert(
         only == null || questions == null,
         'one question or a subset, not both',
       );

  final AboutUsTarget target;
  final VoidCallback onDone;
  final AboutUsQuestion? only;

  /// An ordered subset to ask instead of the full sequence (no AU3 is
  /// added for Married: the subset is what the caller asked for). Empty
  /// asks nothing and closes.
  final List<AboutUsQuestion>? questions;

  /// Today, for "no future dates" and the year lists (tests pin it).
  final DateTime Function()? now;

  /// The partner's first name, for the draft's "More about this".
  final String? partnerName;

  /// Journal onboarding Spec 2: the ways out of whatever asked (the
  /// couples journal setup's "Not now" and "Skip setup"). Null: none.
  final AboutUsFlowExits? exits;

  @override
  ConsumerState<AboutUsQuestionFlow> createState() =>
      _AboutUsQuestionFlowState();
}

/// Journal onboarding Spec 2: how a caller that asks About us's questions
/// lets the person leave. [links] are shown, in order, under Skip on every
/// step but a single question; [onBackAtStart] is back on the first
/// question (null: [AboutUsQuestionFlow.onDone], as before); [busy] and
/// [error] are what the caller's way out is doing or said (a Skip setup on
/// its way, or failed), shown on the step.
@immutable
class AboutUsFlowExits {
  const AboutUsFlowExits({
    this.links = const [],
    this.onBackAtStart,
    this.busy = false,
    this.error,
    this.errorCount = 0,
  });

  final List<(String, VoidCallback)> links;
  final VoidCallback? onBackAtStart;
  final bool busy;
  final String? error;

  /// Raised with each new [error], so the same words are said again.
  final int errorCount;
}

class _AboutUsQuestionFlowState extends ConsumerState<AboutUsQuestionFlow> {
  int _index = 0;
  bool _forward = true;
  bool _busy = false;
  String? _error;
  int _errorCount = 0;

  List<AboutUsQuestion> _sequence(CoupleProfile profile) =>
      widget.only != null
          ? [widget.only!]
          : widget.questions ?? aboutUsSequence(profile.stage);

  void _next(CoupleProfile profile) {
    final sequence = _sequence(profile);
    if (_index + 1 >= sequence.length) {
      widget.onDone();
      return;
    }
    setState(() {
      _forward = true;
      _index++;
      _error = null;
    });
  }

  void _back() {
    if (_index == 0) {
      // One question: what is still being typed is sent before it goes.
      if (widget.only != null) _hooks?.flush();
      // Asked by something else: back leaves to it, never on (Spec 2 I3).
      (widget.exits?.onBackAtStart ?? widget.onDone)();
      return;
    }
    setState(() {
      _forward = false;
      _index--;
      _error = null;
    });
  }

  Future<void> _submit(AboutUsPatch? patch) async {
    if (_busy) return;
    if (patch == null) {
      final profile =
          ref.read(coupleProfileProvider(widget.target)).valueOrNull;
      if (profile != null) _next(profile);
      return;
    }
    final loc = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await ref.read(coupleProfileProvider(widget.target).notifier).save(patch);
    } on AboutUsRefused catch (refused) {
      error = refusalText(loc, refused.reason);
    } catch (_) {
      error = loc.flow_saveFailed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error != null) _errorCount++;
    });
    if (error != null) {
      SemanticsService.announce(error, Directionality.of(context));
      return;
    }
    final profile = ref.read(coupleProfileProvider(widget.target)).valueOrNull;
    if (profile != null) _next(profile);
  }

  // ---- One question (an edit): each answer saves as it is given (owner
  // 2026-12-03), no Save button. One write at a time; a change made while
  // one is on its way waits, and only the latest waits (last wins).

  /// The notifier and words of the last build, so a write still on its
  /// way (or one sent as the page goes) never reads a ref or a context.
  CoupleProfileNotifier? _saver;
  AppLocalizations? _loc;
  bool _saving = false;
  AboutUsPatch? _queued;

  /// The last patch sent, for "Try again".
  AboutUsPatch? _latest;

  /// The answer went back to what the server had while a write was on its
  /// way: once that write lands, the step is asked again (its own patch,
  /// against the new answers).
  bool _recheckAfter = false;
  _SaveStatus _status = _SaveStatus.idle;
  bool _statusShown = false;
  String? _saveError;
  Timer? _savedTimer;

  /// Raised to put the step's answer back to the saved one (a refusal, or
  /// a Cancel on a sheet that asks first).
  int _revision = 0;

  /// A refusal put the answer back: a later "Try again" that lands shows
  /// the saved answer again.
  bool _rolledBack = false;

  /// True from the moment the page is leaving: nothing is drawn any more,
  /// though what was given is still sent.
  bool _leaving = false;
  _StepHooks? _hooks;

  void _apply(VoidCallback change) {
    if (mounted && !_leaving) {
      setState(change);
    } else {
      change();
    }
  }

  void _autoSave(AboutUsPatch? patch) {
    if (patch == null) {
      if (_saving) {
        // Back to what the server had before the write on its way: that
        // write lands first, then the step is asked again.
        _queued = null;
        _recheckAfter = true;
      } else if (_status == _SaveStatus.failed) {
        _apply(() {
          _status = _SaveStatus.idle;
          _statusShown = false;
          _saveError = null;
        });
      }
      return;
    }
    _recheckAfter = false;
    if (_saving) {
      _queued = patch;
      return;
    }
    unawaited(_drain(patch));
  }

  Future<void> _drain(AboutUsPatch first) async {
    final saver = _saver;
    final loc = _loc;
    if (saver == null || loc == null) return;
    _saving = true;
    _savedTimer?.cancel();
    _apply(() {
      _status = _SaveStatus.saving;
      _statusShown = true;
      _saveError = null;
    });
    var patch = first;
    String? error;
    var refused = false;
    var outcome = AboutUsSaveOutcome.saved;
    while (true) {
      _latest = patch;
      error = null;
      refused = false;
      try {
        outcome = await saver.save(patch);
      } on AboutUsRefused catch (refusal) {
        error = refusalText(loc, refusal.reason);
        refused = true;
      } catch (_) {
        error = loc.flow_saveFailed;
      }
      final next = _queued;
      _queued = null;
      if (next == null) break;
      patch = next;
    }
    _saving = false;
    if (!mounted || _leaving) return;
    if (error != null) {
      final message = error;
      setState(() {
        _status = _SaveStatus.failed;
        _saveError = message;
        _errorCount++;
        // Only a refusal puts the answer back; on a lost connection it
        // stays as given, for "Try again".
        if (refused) {
          _revision++;
          _rolledBack = true;
        }
      });
      _announce(context, message);
    } else if (outcome == AboutUsSaveOutcome.queued) {
      // Kept on this phone: the step's "Saved on this phone" line says so.
      setState(() {
        _status = _SaveStatus.idle;
        _statusShown = false;
      });
    } else {
      setState(() {
        _status = _SaveStatus.saved;
        _statusShown = true;
        if (_rolledBack) {
          _revision++;
          _rolledBack = false;
        }
      });
      _announce(context, loc.aboutUs_saved);
      _savedTimer = Timer(const Duration(seconds: 2), () {
        if (mounted && !_leaving && _status == _SaveStatus.saved) {
          setState(() => _statusShown = false);
        }
      });
    }
    if (_recheckAfter) {
      _recheckAfter = false;
      // After this frame, so the step compares with the answers just saved.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_leaving) _hooks?.recheck();
      });
    }
  }

  void _retry() {
    final patch = _latest;
    if (patch == null || _saving) return;
    unawaited(_drain(patch));
  }

  void _revert() => _apply(() => _revision++);

  @override
  void deactivate() {
    _leaving = true;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _leaving = false;
  }

  @override
  void dispose() {
    _savedTimer?.cancel();
    super.dispose();
  }

  bool _closing = false;

  /// About us is off (couple_profile, effective under flow_couples_v2):
  /// whatever opened this (an entry point, a deep link) reaches no step and
  /// fetches nothing; it closes once, after this frame.
  Widget _off() {
    if (!_closing) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone();
      });
    }
    return const Scaffold(body: SizedBox.shrink());
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(coupleProfileEnabledProvider)) return _off();
    // An empty subset: nothing to ask, nothing fetched; it closes.
    if (widget.questions?.isEmpty ?? false) return _off();
    final loc = AppLocalizations.of(context)!;
    final async = ref.watch(coupleProfileProvider(widget.target));
    final profile = async.valueOrNull;
    if (profile == null) {
      final failed = async.hasError && !async.isLoading;
      // A refusal at load (the space is gone, sealed, archived) can't be
      // retried; anything else is the connection.
      final refused = failed && async.error is AboutUsRefused;
      return FlowFrame(
        title: loc.aboutUs_title,
        onBack: widget.exits?.onBackAtStart ?? widget.onDone,
        body:
            failed
                ? FlowErrorLine(
                  text:
                      refused
                          ? loc.aboutUs_errorReadOnly
                          : loc.aboutUs_loadFailed,
                  liveRegion: true,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                )
                : SchimmerSkeletonLines(semanticsLabel: loc.aboutUs_title),
        actions: [
          if (failed && !refused)
            FlowPrimaryButton(
              label: loc.flow_tryAgain,
              onPressed:
                  () => ref.invalidate(coupleProfileProvider(widget.target)),
            ),
          if (refused)
            FlowSecondaryButton(
              label: loc.flow_close,
              onPressed: widget.onDone,
            ),
        ],
      );
    }
    if (profile.readOnly) return _ReadOnlyFrame(profile, onDone: widget.onDone);
    _saver = ref.read(coupleProfileProvider(widget.target).notifier);
    _loc = loc;
    final sequence = _sequence(profile);
    final index = _index.clamp(0, sequence.length - 1);
    final question = sequence[index];
    final step = _StepContext(
      profile: profile,
      // Inside another flow (the journal setup's exits) its own count would
      // read "3 of 3" with more to come, so none is shown (final review M-4).
      stepText:
          widget.only != null || widget.exits != null
              ? null
              : (index + 1, sequence.length),
      isLast: index == sequence.length - 1,
      single: widget.only != null,
      busy: _busy,
      error: _error,
      errorCount: _errorCount,
      draftPartnerName:
          widget.target.isDraft ? (widget.partnerName ?? '') : null,
      coupleName:
          widget.target.relationshipId == null
              ? null
              : ref
                  .watch(coupleNameProvider(widget.target.relationshipId!))
                  .valueOrNull,
      suggestions:
          widget.target.relationshipId == null
              ? const []
              : ref.watch(
                aboutUsDateSuggestionsProvider(widget.target.relationshipId!),
              ),
      onSubmit: _submit,
      onSkip: () => _next(profile),
      onBack: _back,
      exits: widget.exits,
      autoSave: _autoSave,
      revision: _revision,
      onRevert: _revert,
      bind: (hooks) => _hooks = hooks,
      unbind: (hooks) {
        if (identical(_hooks, hooks)) _hooks = null;
      },
      saveStatus: _status,
      saveStatusShown: _statusShown,
      saveError: _saveError,
      onRetry: _retry,
      today: (widget.now ?? DateTime.now)(),
      // W5 final review M-2 (ruling): only for AU6, only while About us
      // keeps no reminder of its own.
      handMadeReminder:
          question == AboutUsQuestion.anniversary &&
          widget.target.relationshipId != null &&
          profile.anniversaryReminderId == null &&
          (ref
                  .watch(
                    aboutUsHandMadeAnniversaryProvider(
                      widget.target.relationshipId!,
                    ),
                  )
                  .valueOrNull ??
              false),
    );
    return SharedAxisStep(
      stepKey: question,
      forward: _forward,
      child: switch (question) {
        AboutUsQuestion.stage => _StageStep(step: step),
        AboutUsQuestion.together => _TogetherStep(step: step),
        AboutUsQuestion.married => _MarriedStep(step: step),
        AboutUsQuestion.living => _LivingStep(step: step),
        AboutUsQuestion.children => _ChildrenStep(step: step),
        AboutUsQuestion.anniversary => _AnniversaryStep(step: step),
      },
    );
  }
}

/// Paused or inside the ending window (Spec 1 §3.8): read, never written,
/// so no question is asked; said with the day it goes.
class _ReadOnlyFrame extends StatelessWidget {
  const _ReadOnlyFrame(this.profile, {required this.onDone});

  final CoupleProfile profile;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final until = profile.readUntil;
    return FlowFrame(
      title: loc.aboutUs_title,
      onBack: onDone,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    loc.aboutUs_errorReadOnly,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (until != null) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              loc.aboutUs_readOnlyUntil(MyDateFormat.toDate(until)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      actions: [FlowSecondaryButton(label: loc.flow_close, onPressed: onDone)],
    );
  }
}

/// What every step gets from the flow.
class _StepContext {
  const _StepContext({
    required this.profile,
    required this.stepText,
    required this.isLast,
    required this.single,
    required this.busy,
    required this.error,
    required this.errorCount,
    required this.draftPartnerName,
    required this.coupleName,
    required this.suggestions,
    required this.onSubmit,
    required this.onSkip,
    required this.onBack,
    required this.today,
    this.exits,
    this.autoSave = _noAutoSave,
    this.revision = 0,
    this.onRevert = _noop,
    this.bind = _noHooks,
    this.unbind = _noHooks,
    this.saveStatus = _SaveStatus.idle,
    this.saveStatusShown = false,
    this.saveError,
    this.onRetry = _noop,
    this.handMadeReminder = false,
  });

  static void _noAutoSave(AboutUsPatch? _) {}
  static void _noop() {}
  static void _noHooks(_StepHooks _) {}

  /// One question: sends an answer as it is given (null: the same as the
  /// server's, nothing to send). Unused in the first-time flow.
  final void Function(AboutUsPatch? patch) autoSave;

  /// Raised when the answer must go back to the saved one (a refusal, a
  /// Cancel on a sheet that asks first): the step reads the profile again.
  final int revision;

  /// Puts the answer back to the saved one (raises [revision]).
  final VoidCallback onRevert;

  /// A step that waits before sending (typing, the wheel) hands the flow
  /// its hooks, and takes them back when it goes.
  final void Function(_StepHooks hooks) bind;
  final void Function(_StepHooks hooks) unbind;

  /// One question: where its save is, said near the bottom.
  final _SaveStatus saveStatus;
  final bool saveStatusShown;
  final String? saveError;
  final VoidCallback onRetry;

  final CoupleProfile profile;

  /// (step, total) for "2 of 5"; null for a single question.
  final (int, int)? stepText;
  final bool isLast;
  final bool single;
  final bool busy;
  final String? error;
  final int errorCount;

  /// Non-null for a draft: the partner's first name, '' when unknown.
  final String? draftPartnerName;

  /// The couple's chat name (coupleNameProvider), null until they choose
  /// one or for a draft (Batch 5 ruling: AU2's helper names the couple).
  final String? coupleName;
  final List<AboutUsDateSuggestion> suggestions;
  final Future<void> Function(AboutUsPatch? patch) onSubmit;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  /// The caller's ways out (AboutUsQuestionFlow.exits).
  final AboutUsFlowExits? exits;

  /// Today (the flow's clock).
  final DateTime today;

  /// W5 final review M-2 (ruling "M-2 replaced"): the couple already has
  /// a yearly anniversary reminder made by hand, so About us adds none of
  /// its own (sync_anniversary_reminder) and AU6 says so.
  final bool handMadeReminder;
}

/// Where a single question's save is (owner 2026-12-03: no Save button).
enum _SaveStatus { idle, saving, saved, failed }

/// What the flow can ask of a single question's step: send what is still
/// waiting (typing, the wheel) at once, and look again after a write.
class _StepHooks {
  const _StepHooks({required this.flush, required this.recheck});

  final VoidCallback flush;
  final VoidCallback recheck;
}

/// The single question's save, where the button was: "Saving…", then
/// "Saved" with a check that fades after a moment (shown and hidden at once
/// with reduce motion); on a failure, the error in words and "Try again".
class _SaveStatusLine extends StatelessWidget {
  const _SaveStatusLine({required this.step});

  final _StepContext step;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final error = step.saveError;
    if (step.saveStatus == _SaveStatus.failed && error != null) {
      return Column(
        key: const ValueKey('about-us-save-failed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowErrorLine(
            key: ValueKey('about-us-error-${step.errorCount}-$error'),
            text: error,
            liveRegion: true,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          FlowTextLink(
            label: loc.flow_tryAgain,
            alignment: AlignmentDirectional.centerStart,
            onPressed: step.onRetry,
          ),
        ],
      );
    }
    final saved = step.saveStatus == _SaveStatus.saved;
    final shown =
        step.saveStatusShown &&
        (saved || step.saveStatus == _SaveStatus.saving);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: ExcludeSemantics(
        // Said once per save by the flow (SemanticsService.announce).
        child: AnimatedOpacity(
          key: const ValueKey('about-us-save-status'),
          opacity: shown ? 1 : 0,
          duration:
              reduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (saved) ...[
                Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: Spacing.xs),
              ],
              Flexible(
                child: Text(
                  saved ? loc.aboutUs_saved : loc.aboutUs_saving,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rule a step checked itself, shown under its answers and read out.
void _announce(BuildContext context, String message) =>
    SemanticsService.announce(message, Directionality.of(context));

/// One question's screen: the question as the title, the step dots, the
/// answers, the "why" line, "More about this", the error; Continue (Done on
/// the last) and Skip at the bottom left, or, for a single question, where
/// its save is (each answer saves as it is given).
class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.step,
    required this.title,
    required this.children,
    required this.onContinue,
    this.hint,
    this.why,
    this.localError,
  });

  final _StepContext step;
  final String title;
  final String? hint;
  final String? why;
  final List<Widget> children;

  /// Null while nothing can be saved yet.
  final VoidCallback? onContinue;

  /// A rule this screen checked itself (a future date, a missing year).
  final String? localError;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // One question: a failed save is said where the button was, with
    // "Try again"; the steps' own rules stay under the answers.
    final error = localError ?? (step.single ? null : step.error);
    // What the caller's way out said (a Skip setup that failed), when this
    // step has nothing of its own to say.
    final exits = step.single ? null : step.exits;
    final exitError = error == null ? exits?.error : null;
    final busy = step.busy || (exits?.busy ?? false);
    final counter = step.stepText;
    return FlowFrame(
      title: title,
      hint: hint,
      onBack: step.onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (counter != null) ...[
            Semantics(
              label: loc.aboutUs_stepSemantics(counter.$1, counter.$2),
              child: ExcludeSemantics(
                child: Text(
                  loc.aboutUs_step(counter.$1, counter.$2),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
          ],
          // §3.14: an answer given offline is kept on this phone; say so
          // until it is shared.
          if (step.profile.pendingSync) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: Spacing.xs),
                Expanded(
                  child: Text(
                    loc.aboutUs_pendingSync,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
          ],
          // Why it's asked, above the answers as the other steps' lines
          // (owner 2026-12-02).
          if (why != null) ...[
            Text(
              why!,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: Spacing.md),
          ],
          ...children,
          if (error != null) ...[
            const SizedBox(height: Spacing.sm),
            FlowErrorLine(
              key: ValueKey('about-us-error-${step.errorCount}-$error'),
              text: error,
              liveRegion: true,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
          if (exitError != null) ...[
            const SizedBox(height: Spacing.sm),
            FlowErrorLine(
              key: ValueKey('about-us-exit-error-${exits!.errorCount}'),
              text: exitError,
              // The caller announced it already.
              liveRegion: false,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
          // What "More about this" opened, now on the page in the app's info
          // box (owner 2026-12-02), its words in onSurface (§2.3).
          const SizedBox(height: Spacing.md),
          SemanticContainerWidget(
            title: '',
            content: '',
            icon: Icons.info_outline_rounded,
            backgroundColor: theme.colorScheme.info.withValues(alpha: 0.1),
            borderColor: theme.colorScheme.info,
            iconColor: theme.colorScheme.info,
            textTheme: theme.textTheme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.aboutUs_moreAboutBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (step.draftPartnerName case final name?) ...[
                  const SizedBox(height: Spacing.xs),
                  Text(
                    name.isEmpty
                        ? loc.aboutUs_moreAboutDraftUnnamed
                        : loc.aboutUs_moreAboutDraft(name),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        // One question saves each answer as it is given (owner 2026-12-03):
        // no button, only where the save is.
        if (step.single)
          _SaveStatusLine(step: step)
        else
          FlowPrimaryButton(
            label: step.isLast ? loc.aboutUs_done : loc.flow_continue,
            busy: busy,
            onPressed: onContinue,
          ),
        if (!step.single)
          FlowTextLink(
            label: loc.aboutUs_skip,
            alignment: AlignmentDirectional.centerStart,
            onPressed: busy ? () {} : step.onSkip,
          ),
        for (final (label, onPressed)
            in exits?.links ?? const <(String, VoidCallback)>[])
          FlowTextLink(
            label: label,
            alignment: AlignmentDirectional.centerStart,
            onPressed: busy ? () {} : onPressed,
          ),
      ],
    );
  }
}

/// A labelled dropdown, full width, that grows with the text size.
class _PartDropdown<T> extends StatelessWidget {
  const _PartDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<(T?, String)> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final (item, text) in items)
            DropdownMenuItem<T>(value: item, child: Text(text)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

List<(int?, String)> _months({String? none}) => [
  if (none != null) (null, none),
  for (var m = 1; m <= 12; m++) (m, MyDateFormat.toMonth(DateTime(2000, m))),
];

List<(int?, String)> _days({String? none}) => [
  if (none != null) (null, none),
  for (var d = 1; d <= 31; d++) (d, '$d'),
];

/// Years from the latest the server takes down to 1900 (review M-1). The
/// server takes dates up to its UTC today + 1 (the earliest time zone's
/// today, P-3), so on 31 December a partner in UTC+14 can store next
/// year; [chosen] (the stored or picked year) is always listed, so a
/// dropdown never holds a value it doesn't list (an assert in debug, a
/// blank in release).
List<(int?, String)> _years(DateTime today, [int? chosen]) {
  var top = today.toUtc().add(const Duration(days: 1)).year;
  if (today.year > top) top = today.year;
  if (chosen != null && chosen > top) top = chosen;
  return [
    for (var y = top; y >= 1900; y--) (y, MyDateFormat.toYear(DateTime(y))),
  ];
}

/// The index of the ceremony the anniversary follows, or null.
int? _onCeremony(CoupleProfile profile) => switch (profile.anniversarySource) {
  AnniversarySource.ceremony1 when profile.ceremonies.isNotEmpty => 0,
  AnniversarySource.ceremony2 when profile.ceremonies.length > 1 => 1,
  _ => null,
};

/// The owner's ruling ("never a silent stop") and review I-1: an answer
/// that would stop the anniversary reminder (leaving Married, removing the
/// ceremony it is on, or that ceremony's day) asks first. The keys to add
/// to the answer's one write: "The day you got together" (with the full
/// date when AU2 hasn't one), "Turn it off"; null for Cancel (nothing is
/// sent).
Future<Map<String, Object?>?> _confirmReminderStop(
  BuildContext context,
  _StepContext step,
) => showModalBottomSheet<Map<String, Object?>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder:
      (_) => _ReminderStopSheet(
        since: step.profile.togetherSince,
        today: step.today,
      ),
);

class _ReminderStopSheet extends StatefulWidget {
  const _ReminderStopSheet({required this.since, required this.today});

  final TogetherSince? since;
  final DateTime today;

  @override
  State<_ReminderStopSheet> createState() => _ReminderStopSheetState();
}

class _ReminderStopSheetState extends State<_ReminderStopSheet> {
  /// True once "The day you got together" needs the date's missing parts.
  bool _asking = false;
  int? _year;
  int? _month;
  int? _day;
  String? _error;

  static const _together = {'anniversary_source': 'together_since'};

  void _chooseTogether() {
    final since = widget.since;
    if (since != null && since.hasDay) {
      Navigator.of(context).pop(_together);
      return;
    }
    setState(() {
      _asking = true;
      _year = since?.date.year;
      _month =
          since?.precision == DatePrecision.month ? since!.date.month : null;
    });
  }

  void _fail(String message) {
    setState(() => _error = message);
    _announce(context, message);
  }

  void _save() {
    final loc = AppLocalizations.of(context)!;
    final year = _year;
    if (year == null) {
      _fail(loc.aboutUs_errorNeedsYear);
      return;
    }
    final month = _month;
    final day = _day;
    final date =
        month == null || day == null ? null : civilDate(year, month, day);
    if (date == null) {
      _fail(loc.aboutUs_errorNoSuchDate);
      return;
    }
    if (isFutureCivilDate(date, widget.today)) {
      _fail(loc.aboutUs_errorFuture);
      return;
    }
    Navigator.of(context).pop({
      ...AboutUsPatch.togetherSince(
        TogetherSince(date, DatePrecision.day),
      ).values,
      ..._together,
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final since = widget.since;
    final askYear = since == null;
    final askMonth = since == null || since.precision == DatePrecision.year;
    return AllowLargeText(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  loc.aboutUs_reminderStopTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                loc.aboutUs_reminderStopBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              if (!_asking) ...[
                FlowPrimaryButton(
                  label: loc.aboutUs_anniversaryTogether,
                  onPressed: _chooseTogether,
                ),
                const SizedBox(height: Spacing.sm),
                FlowSecondaryButton(
                  label: loc.aboutUs_reminderStopOff,
                  onPressed:
                      () => Navigator.of(
                        context,
                      ).pop({'anniversary_source': 'off'}),
                ),
              ] else ...[
                Semantics(
                  header: true,
                  child: Text(
                    loc.aboutUs_anniversaryWhatDay,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                if (askYear)
                  _PartDropdown<int>(
                    key: const ValueKey('about-us-stop-year'),
                    label: loc.aboutUs_yearLabel,
                    value: _year,
                    items: _years(widget.today, _year),
                    onChanged: (y) => setState(() => _year = y),
                  ),
                if (askMonth)
                  _PartDropdown<int>(
                    key: const ValueKey('about-us-stop-month'),
                    label: loc.aboutUs_monthLabel,
                    value: _month,
                    items: _months(),
                    onChanged: (m) => setState(() => _month = m),
                  ),
                _PartDropdown<int>(
                  key: const ValueKey('about-us-stop-day'),
                  label: loc.aboutUs_dayLabel,
                  value: _day,
                  items: _days(),
                  onChanged: (d) => setState(() => _day = d),
                ),
                if (_error != null) ...[
                  FlowErrorLine(
                    key: ValueKey('about-us-stop-error-$_error'),
                    text: _error!,
                    liveRegion: true,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                ],
                FlowPrimaryButton(label: loc.aboutUs_save, onPressed: _save),
              ],
              const SizedBox(height: Spacing.sm),
              FlowTextLink(
                label: loc.flow_cancel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- AU1

/// AU1's "In your own words", held to what the server keeps: at most
/// [stageWordsMax] code points as its `char_length` counts them (an emoji
/// family is five), not the characters the eye sees, which is what
/// LengthLimitingTextInputFormatter counts (batch-3 carry, M-5). Typing at
/// the limit does nothing; a paste is cut to what fits, whole characters
/// only, never half an emoji.
class _StageWordsFormatter extends TextInputFormatter {
  const _StageWordsFormatter();

  static String _fit(String start, Iterable<String> chars, String end) {
    var kept = '';
    for (final char in chars) {
      if (!stageWordsFit('$start$kept$char$end')) break;
      kept += char;
    }
    return kept;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Mid-composition (an IME) the text isn't final yet.
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    if (stageWordsFit(newValue.text)) return newValue;
    final old = oldValue.text;
    final at = oldValue.selection.isCollapsed ? oldValue.selection.end : -1;
    if (at >= 0 &&
        at <= old.length &&
        stageWordsFit(old) &&
        newValue.text.length > old.length &&
        newValue.text.startsWith(old.substring(0, at)) &&
        newValue.text.endsWith(old.substring(at))) {
      // An insertion at the cursor: keep what fits of what was inserted.
      final start = old.substring(0, at);
      final end = old.substring(at);
      final inserted = newValue.text.substring(
        at,
        newValue.text.length - end.length,
      );
      final kept = _fit(start, inserted.characters, end);
      return TextEditingValue(
        text: '$start$kept$end',
        selection: TextSelection.collapsed(offset: at + kept.length),
      );
    }
    final kept = _fit('', newValue.text.characters, '');
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}

class _StageStep extends ConsumerStatefulWidget {
  const _StageStep({required this.step});

  final _StepContext step;

  @override
  ConsumerState<_StageStep> createState() => _StageStepState();
}

class _StageStepState extends ConsumerState<_StageStep> {
  late CoupleStage? _stage = widget.step.profile.stage;
  late final _words = TextEditingController(
    text: widget.step.profile.stageWords ?? '',
  );
  late final _wordsFocus = FocusNode()..addListener(_onWordsFocus);
  String? _localError;

  /// One question: "In your own words" saves a moment after typing stops,
  /// at once when the field is left, and as the page goes.
  Timer? _typing;

  /// One question: the answer to "leaving Married" asks first, given at
  /// the tap, kept for the words that follow it.
  Map<String, Object?>? _stopExtra;

  late final _hooks = _StepHooks(
    flush: _flush,
    recheck: () => _commit(auto: true),
  );

  @override
  void initState() {
    super.initState();
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _StageStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.revision != widget.step.revision) {
      // Back to the saved answer (a refusal, a Cancel).
      _typing?.cancel();
      _stage = widget.step.profile.stage;
      _words.text = widget.step.profile.stageWords ?? '';
      _localError = null;
      _stopExtra = null;
    }
  }

  @override
  void dispose() {
    // Never lose what was typed: the page going sends it.
    if (_typing?.isActive ?? false) {
      _typing!.cancel();
      final patch = _quietPatch();
      if (patch != null) widget.step.autoSave(patch);
    }
    if (widget.step.single) widget.step.unbind(_hooks);
    _wordsFocus.dispose();
    _words.dispose();
    super.dispose();
  }

  void _onWordsFocus() {
    if (!_wordsFocus.hasFocus && (_typing?.isActive ?? false)) {
      _commit(auto: true);
    }
  }

  /// Sends what is still being typed, at once, asking and saying nothing
  /// (the page is going).
  void _flush() {
    if (!(_typing?.isActive ?? false)) return;
    _typing!.cancel();
    final patch = _quietPatch();
    if (patch != null) widget.step.autoSave(patch);
  }

  void _typed() {
    if (!widget.step.single) return;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 800), () {
      if (mounted) _commit(auto: true);
    });
  }

  bool _leavingMarried(CoupleProfile before) =>
      before.stage == CoupleStage.married &&
      _stage != CoupleStage.married &&
      _onCeremony(before) != null;

  /// "Something else" with no words yet: nothing to save.
  bool get _wordsMissing =>
      _stage == CoupleStage.other && normalizeStageWords(_words.text) == null;

  /// What would be sent now without asking or saying anything; null when
  /// there is nothing (yet).
  AboutUsPatch? _quietPatch() {
    if (_stage == null || _wordsMissing) return null;
    if (_stage == CoupleStage.other && !stageWordsFit(_words.text)) {
      return null;
    }
    final patch = _patch();
    if (patch == null) return null;
    if (_leavingMarried(widget.step.profile)) {
      final extra = _stopExtra;
      return extra == null ? null : AboutUsPatch({...patch.values, ...extra});
    }
    return patch;
  }

  AboutUsPatch? _patch() {
    final words =
        _stage == CoupleStage.other ? normalizeStageWords(_words.text) : null;
    final before = widget.step.profile;
    if (_stage == before.stage &&
        words == normalizeStageWords(before.stageWords)) {
      return null;
    }
    return AboutUsPatch.stage(_stage, words: words);
  }

  /// Continue in the first-time flow; with [auto], one question's answer
  /// as it is given: an answer not finished yet ("Something else" with no
  /// words) sends nothing, and a Cancel puts the saved answer back.
  Future<void> _commit({bool auto = false}) async {
    _typing?.cancel();
    final loc = AppLocalizations.of(context)!;
    // The server counts code points (char_length): never send what it
    // would refuse.
    if (_stage == CoupleStage.other && !stageWordsFit(_words.text)) {
      setState(() => _localError = loc.aboutUs_errorWordsTooLong);
      _announce(context, loc.aboutUs_errorWordsTooLong);
      return;
    }
    setState(() => _localError = null);
    final patch = _patch();
    final before = widget.step.profile;
    // Ruling "leaving Married": the ceremonies go with Married, and an
    // anniversary on one would stop with them. Never silently: ask first.
    if (patch != null && _leavingMarried(before)) {
      var extra = auto ? _stopExtra : null;
      if (extra == null) {
        extra = await _confirmReminderStop(context, widget.step);
        if (!mounted) return;
        if (extra == null) {
          if (auto) widget.step.onRevert();
          return;
        }
        if (auto) _stopExtra = extra;
      }
      if (auto && _wordsMissing) return;
      final merged = AboutUsPatch({...patch.values, ...extra});
      auto ? widget.step.autoSave(merged) : widget.step.onSubmit(merged);
      return;
    }
    if (auto) {
      if (!_wordsMissing) widget.step.autoSave(patch);
      return;
    }
    widget.step.onSubmit(patch);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // Kept loaded while the question shows: read only on a tap, Quiet for
    // a while would still be loading, and loading counts as quiet.
    final quiet = ref.watch(isQuietProvider);
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_stageQuestion,
      localError: _localError,
      onContinue: _stage == null ? null : _commit,
      children: [
        // A warm line for the answer chosen, above the answers (owner
        // 2026-12-02); none while celebrations are paused.
        if (_stage case final stage? when !quiet) ...[
          _AnswerLine(
            key: ValueKey('about-us-stage-cheer-$stage'),
            text: switch (stage) {
              CoupleStage.dating => loc.aboutUs_stageCheerDating,
              CoupleStage.engaged => loc.aboutUs_stageCheerEngaged,
              CoupleStage.married => loc.aboutUs_stageCheerMarried,
              CoupleStage.other => loc.aboutUs_stageCheerOther,
            },
          ),
          const SizedBox(height: Spacing.md),
        ],
        // One card, an icon to each answer, a line between (owner
        // 2026-12-02).
        _ChoicesCard(
          children: [
            for (final (i, (stage, helper, icon)) in [
              (CoupleStage.dating, null, Icons.favorite_border_rounded),
              (
                CoupleStage.engaged,
                loc.aboutUs_stageEngagedHelper,
                Icons.diamond_outlined,
              ),
              (
                CoupleStage.married,
                loc.aboutUs_stageMarriedHelper,
                // Infinity (owner 2026-12-02).
                Icons.all_inclusive_rounded,
              ),
              (CoupleStage.other, null, Icons.edit_note_rounded),
            ].indexed)
              _ChoiceRow(
                label: stageText(loc, stage),
                helper: helper,
                icon: icon,
                color: _stageColor(stage),
                selected: _stage == stage,
                last: i == 3,
                onTap: () {
                  final changed = _stage != stage;
                  setState(() {
                    _stage = stage;
                    _localError = null;
                    if (stage == CoupleStage.married) _stopExtra = null;
                  });
                  // Engaged or married: petals for a milestone (owner
                  // 2026-12-02; not dating), never during Quiet for a while.
                  if (changed &&
                      (stage == CoupleStage.engaged ||
                          stage == CoupleStage.married) &&
                      !quiet) {
                    showPetalBloom(context, origin: const Offset(0.5, 0.3));
                  }
                  // One question: a choice saves at once.
                  if (widget.step.single) _commit(auto: true);
                },
              ),
            // "Something else": its words, in the card under it (owner
            // 2026-12-02).
            if (_stage == CoupleStage.other) ...[
              const SizedBox(height: Spacing.sm),
              FlowTextField(
                controller: _words,
                focusNode: _wordsFocus,
                label: loc.aboutUs_stageWordsLabel,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: const [_StageWordsFormatter()],
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_localError != null) setState(() => _localError = null);
                  _typed();
                },
                onSubmitted: (_) {
                  if (_typing?.isActive ?? false) _commit(auto: true);
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Each relationship stage's colour (owner 2026-12-02): its icon, and its
/// line above the answers.
Color _stageColor(CoupleStage stage) => switch (stage) {
  CoupleStage.dating => Colors.pink,
  CoupleStage.engaged => Colors.amber.shade800,
  CoupleStage.married => Colors.deepPurple,
  CoupleStage.other => Colors.teal,
};

/// A warm line for the answer chosen, above the answers (owner 2026-12-02):
/// the page's own text colour, to the left; it fades from one answer's line
/// to the next (at once with reduce motion) and is read out.
class _AnswerLine extends StatelessWidget {
  const _AnswerLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration:
        reduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
    layoutBuilder:
        (current, previous) => Stack(
          alignment: AlignmentDirectional.topStart,
          children: [...previous, if (current != null) current],
        ),
    child: Semantics(
      key: ValueKey(text),
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );
}

/// About us's answers in one card (owner 2026-12-02), as Settings groups
/// its rows.
class _ChoicesCard extends StatelessWidget {
  const _ChoicesCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CardInkWell(
    margin: EdgeInsets.zero,
    enableFeedback: false,
    // Settings' groups' height (owner 2026-12-02).
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.lg,
    ),
    child: Column(children: children),
  );
}

/// One answer in a [_ChoicesCard]: the app's row with its icon, the helper
/// under it, a radio at the end, a line under all but the last. One node a
/// screen reader selects (fix round 1, review I-1).
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
    this.helper,
    this.last = false,
  });

  final String label;
  final String? helper;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    void tap() {
      if (!selected) selectionHaptic();
      onTap();
    }

    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: [label, if (helper != null) helper].join('. '),
      onTap: tap,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: InfoRowWidget(
            title: label,
            subtitle: helper ?? '',
            icon: icon,
            iconColor: color,
            // The icon alone, no circle (owner 2026-12-02).
            showAvatar: false,
            pinAvatar: false,
            showDivider: !last,
            trailing: AppRadio(
              selected: selected,
              duration:
                  reduceMotionOf(context) ? Duration.zero : kSelectionDuration,
            ),
            onTap: tap,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- AU2

class _TogetherStep extends ConsumerStatefulWidget {
  const _TogetherStep({required this.step});

  final _StepContext step;

  @override
  ConsumerState<_TogetherStep> createState() => _TogetherStepState();
}

class _TogetherStepState extends ConsumerState<_TogetherStep> {
  int? _year;
  int? _month;
  int? _day;
  bool _withDay = false;
  bool _yearOnly = false;
  String? _localError;

  /// One question: the wheel saves a moment after it settles (it reports
  /// every turn), at once when it is put away, and as the page goes.
  Timer? _settle;

  late final _hooks = _StepHooks(
    flush: _flush,
    recheck: () => _commit(auto: true),
  );

  @override
  void initState() {
    super.initState();
    final since = widget.step.profile.togetherSince;
    if (since != null) _fill(since);
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _TogetherStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Back to the saved answer (a refusal).
    if (oldWidget.step.revision != widget.step.revision) _resetToSaved();
  }

  void _resetToSaved() {
    _settle?.cancel();
    _year = _month = _day = null;
    _withDay = false;
    _yearOnly = false;
    _localError = null;
    final since = widget.step.profile.togetherSince;
    if (since != null) _fill(since);
  }

  @override
  void dispose() {
    // A date turned to and not yet saved goes as the page goes.
    _flush();
    if (widget.step.single) widget.step.unbind(_hooks);
    super.dispose();
  }

  /// Sends a date still settling, at once, saying nothing (the page is
  /// going).
  void _flush() {
    if (!(_settle?.isActive ?? false)) return;
    _settle!.cancel();
    final patch = _quietPatch();
    if (patch != null) widget.step.autoSave(patch);
  }

  /// The date to send now without saying anything; null when it can't go
  /// (or is the saved one).
  AboutUsPatch? _quietPatch() {
    final since = _shown;
    if (since == null || since == widget.step.profile.togetherSince) {
      return null;
    }
    if (isFutureCivilDate(since.date, widget.step.today)) return null;
    if (widget.step.profile.anniversarySource ==
            AnniversarySource.togetherSince &&
        !since.hasDay) {
      return null;
    }
    return AboutUsPatch.togetherSince(since);
  }

  void _fill(TogetherSince since) {
    _year = since.date.year;
    _yearOnly = since.precision == DatePrecision.year;
    _month = _yearOnly ? null : since.date.month;
    _withDay = since.precision == DatePrecision.day;
    _day = _withDay ? since.date.day : null;
  }

  void _fail(String message) {
    setState(() => _localError = message);
    _announce(context, message);
  }

  /// The date as chosen so far, at the precision chosen; null before any.
  TogetherSince? get _shown {
    final year = _year;
    if (year == null) return null;
    if (_yearOnly || _month == null) {
      return TogetherSince(DateTime(year), DatePrecision.year);
    }
    if (_withDay && _day != null) {
      final date = civilDate(year, _month!, _day!);
      if (date != null) return TogetherSince(date, DatePrecision.day);
    }
    return TogetherSince(DateTime(year, _month!), DatePrecision.month);
  }

  /// The full-date wheel, up to today (owner 2026-12-02: always the day; a
  /// guess close to a moment they remember is fine). Live: the row follows.
  Future<void> _pick(BuildContext context) async {
    // Up to today, or a day on in UTC (a date that is already today
    // somewhere is never refused, as the year list allowed).
    final today = widget.step.today;
    final ahead = today.toUtc().add(const Duration(days: 1));
    final local = DateTime(today.year, today.month, today.day);
    final utc = DateTime(ahead.year, ahead.month, ahead.day);
    var max = utc.isAfter(local) ? utc : local;
    // M-1: a saved date past that (a phone clock behind) stays on the wheel.
    final saved = _shown?.date;
    if (saved != null && saved.isAfter(max)) max = saved;
    final before = _shown?.date;
    // The first report is the date the wheel opens on, not a turn.
    var reports = 0;
    await showWheelPickerSheet(
      context,
      mode: WheelPickerMode.date,
      initial: DateTime(_year ?? max.year, _month ?? max.month, _day ?? 1),
      minimum: DateTime(1900),
      maximum: max,
      onChanged: (d) {
        if (!mounted) return;
        reports++;
        setState(() {
          _localError = null;
          _yearOnly = false;
          _withDay = true;
          _year = d.year;
          _month = d.month;
          _day = d.day;
        });
        if (widget.step.single && reports > 1) {
          _settle?.cancel();
          _settle = Timer(const Duration(milliseconds: 600), () {
            if (mounted) _commit(auto: true);
          });
        }
      },
    );
    if (!mounted) return;
    if (widget.step.single && reports <= 1) {
      // One question, put away unturned: nothing was chosen, so the row
      // shows the saved answer again (it is what is kept).
      setState(_resetToSaved);
      return;
    }
    final after = _shown?.date;
    if (after != null && after != before) _celebrate();
    // Put away: the date is chosen, so it goes now.
    if (_settle?.isActive ?? false) _commit(auto: true);
  }

  /// A soft bloom once a date is chosen (owner 2026-12-02), never during
  /// Quiet for a while or with reduce motion. Chat feel doesn't decide it
  /// (owner: its calm default would hide it from most people).
  void _celebrate() {
    if (ref.read(isQuietProvider)) return;
    showPetalBloom(context);
  }

  /// Continue in the first-time flow; with [auto], one question's date as
  /// it is chosen (nothing chosen yet sends nothing).
  void _commit({bool auto = false}) {
    _settle?.cancel();
    final loc = AppLocalizations.of(context)!;
    void emit(AboutUsPatch? patch) =>
        auto ? widget.step.autoSave(patch) : widget.step.onSubmit(patch);
    final year = _year;
    if (year == null) {
      if (!auto) _fail(loc.aboutUs_errorNeedsYear);
      return;
    }
    final TogetherSince since;
    if (_yearOnly || _month == null) {
      since = TogetherSince(DateTime(year), DatePrecision.year);
    } else if (_withDay && _day != null) {
      // Batch-3 carry: a real day only (no 30 February rolling over).
      final date = civilDate(year, _month!, _day!);
      if (date == null) {
        _fail(loc.aboutUs_errorNoSuchDate);
        return;
      }
      since = TogetherSince(date, DatePrecision.day);
    } else {
      since = TogetherSince(DateTime(year, _month!), DatePrecision.month);
    }
    if (since == widget.step.profile.togetherSince) {
      setState(() => _localError = null);
      emit(null);
      return;
    }
    if (isFutureCivilDate(since.date, widget.step.today)) {
      _fail(loc.aboutUs_errorFuture);
      return;
    }
    // The anniversary follows this date and needs its day: the server
    // would refuse the write (anniversary_needs_day), so ask for it here.
    if (widget.step.profile.anniversarySource ==
            AnniversarySource.togetherSince &&
        !since.hasDay) {
      _fail(loc.aboutUs_errorAnniversaryNeedsDay);
      return;
    }
    setState(() => _localError = null);
    emit(AboutUsPatch.togetherSince(since));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_sinceQuestion,
      // One simple line at the top (owner 2026-12-02).
      hint: loc.aboutUs_sinceWhy,
      localError: _localError,
      onContinue: _year == null ? null : _commit,
      children: [
        if (widget.step.suggestions.isNotEmpty) ...[
          Semantics(
            container: true,
            label: loc.aboutUs_sinceSuggestions,
            explicitChildNodes: true,
            child: Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                for (final suggestion in widget.step.suggestions)
                  ActionChip(
                    label: Text(suggestion.label),
                    onPressed: () {
                      setState(() => _fill(suggestion.since));
                      if (widget.step.single) _commit(auto: true);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
        ],
        // The full date on a wheel (owner 2026-12-02): the app's row, a tap
        // opens it, and the row follows the wheel as it turns.
        CardInkWell(
          margin: EdgeInsets.zero,
          enableFeedback: false,
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.sm,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: InfoRowWidget(
              key: const ValueKey('about-us-since-pick'),
              title:
                  _shown == null
                      ? loc.aboutUs_rowSince
                      : MyDateFormat.join([
                        loc.aboutUs_rowSince,
                        sinceText(_shown!),
                      ]),
              subtitle: _shown == null ? loc.aboutUs_sinceChoose : '',
              icon: Icons.favorite_border_rounded,
              iconColor: Colors.pink,
              backgroundColor: Colors.pink.withValues(alpha: 0.12),
              pinAvatar: false,
              showDivider: false,
              showTrailingArrow: true,
              onTap: () => _pick(context),
            ),
          ),
        ),
        // How long, large, under the date (owner 2026-12-02); it follows
        // the wheel as it turns.
        if (_shown case final since?) ...[
          const SizedBox(height: Spacing.lg),
          Semantics(
            liveRegion: true,
            child: Text(
              timeTogetherText(loc, since.date, widget.step.today),
              key: const ValueKey('about-us-since-span'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // A warm line for how long (owner 2026-12-02); none while
          // celebrations are paused.
          if (!ref.watch(isQuietProvider)) ...[
            const SizedBox(height: Spacing.xs),
            Text(
              timeTogetherCheer(loc, since.date, widget.step.today),
              key: const ValueKey('about-us-since-cheer'),
              textAlign: TextAlign.center,
              // A size down (owner 2026-12-02).
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          // How long until the next anniversary (owner 2026-12-02).
          const SizedBox(height: Spacing.sm),
          Text(
            anniversaryCountdownText(loc, since.date, widget.step.today),
            key: const ValueKey('about-us-since-countdown'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: Spacing.md),
        ],
        const SizedBox(height: Spacing.sm),
      ],
    );
  }
}

// ---------------------------------------------------------------- AU3

class _CeremonyDraft {
  _CeremonyDraft([Ceremony? from])
    : year = from?.year,
      month = from?.month,
      day = from?.day,
      label = from?.label;

  int? year;
  int? month;
  int? day;
  CeremonyLabel? label;
}

class _MarriedStep extends StatefulWidget {
  const _MarriedStep({required this.step});

  final _StepContext step;

  @override
  State<_MarriedStep> createState() => _MarriedStepState();
}

class _MarriedStepState extends State<_MarriedStep> {
  late final List<_CeremonyDraft> _drafts = _saved();
  String? _localError;

  List<_CeremonyDraft> _saved() => [
    for (final c in widget.step.profile.ceremonies) _CeremonyDraft(c),
    if (widget.step.profile.ceremonies.isEmpty) _CeremonyDraft(),
  ];

  late final _hooks = _StepHooks(
    flush: () {},
    recheck: () => _commit(auto: true),
  );

  @override
  void initState() {
    super.initState();
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _MarriedStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.revision != widget.step.revision) {
      // Back to the saved answer (a refusal, a Cancel).
      _drafts
        ..clear()
        ..addAll(_saved());
      _localError = null;
    }
  }

  @override
  void dispose() {
    if (widget.step.single) widget.step.unbind(_hooks);
    super.dispose();
  }

  /// A change; one question saves it at once.
  void _change(VoidCallback change) {
    setState(change);
    if (widget.step.single) _commit(auto: true);
  }

  void _fail(String message) {
    setState(() => _localError = message);
    _announce(context, message);
  }

  /// Continue in the first-time flow; with [auto], one question's answer
  /// as it is given: a ceremony with no year yet sends nothing, and a
  /// Cancel puts the saved answer back.
  Future<void> _commit({bool auto = false}) async {
    final loc = AppLocalizations.of(context)!;
    final today = widget.step.today;
    void emit(AboutUsPatch? patch) =>
        auto ? widget.step.autoSave(patch) : widget.step.onSubmit(patch);
    final ceremonies = <Ceremony>[];
    final dates = <DateTime>[];
    for (final d in _drafts) {
      if (d.year == null) {
        if (!auto) _fail(loc.aboutUs_errorNeedsYear);
        return;
      }
      final day = d.month == null ? null : d.day;
      // Batch-3 carry: a real day only (no 30 February rolling over).
      final date =
          d.month == null
              ? DateTime(d.year!)
              : day == null
              ? DateTime(d.year!, d.month!)
              : civilDate(d.year!, d.month!, day);
      if (date == null) {
        _fail(loc.aboutUs_errorNoSuchDate);
        return;
      }
      dates.add(date);
      ceremonies.add(
        Ceremony(year: d.year!, month: d.month, day: day, label: d.label),
      );
    }
    final before = widget.step.profile.ceremonies;
    final same =
        before.length == ceremonies.length &&
        [
          for (var i = 0; i < before.length; i++) before[i] == ceremonies[i],
        ].every((x) => x);
    if (same) {
      setState(() => _localError = null);
      emit(null);
      return;
    }
    if (dates.any((date) => isFutureCivilDate(date, today))) {
      _fail(loc.aboutUs_errorFuture);
      return;
    }
    setState(() => _localError = null);
    final patch = AboutUsPatch.ceremonies(ceremonies);
    // Review I-1 and batch-1 Minor 1: the anniversary is on a ceremony
    // that goes ("Remove this ceremony") or loses its full date. The
    // server would stop the reminder (or refuse the write): never
    // silently, ask first.
    final on = _onCeremony(widget.step.profile);
    if (on != null &&
        (on >= ceremonies.length || ceremonies[on].fullDate == null)) {
      final extra = await _confirmReminderStop(context, widget.step);
      if (!mounted) return;
      if (extra == null) {
        if (auto) widget.step.onRevert();
        return;
      }
      emit(AboutUsPatch({...patch.values, ...extra}));
      return;
    }
    emit(patch);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final today = widget.step.today;
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_marryQuestion,
      localError: _localError,
      onContinue: _drafts.every((d) => d.year != null) ? _commit : null,
      children: [
        for (var i = 0; i < _drafts.length; i++) ...[
          if (_drafts.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: Semantics(
                header: true,
                child: Text(
                  loc.aboutUs_ceremonyN(i + 1),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          _PartDropdown<int>(
            key: ValueKey('about-us-ceremony-$i-year'),
            label: loc.aboutUs_yearLabel,
            value: _drafts[i].year,
            items: _years(today, _drafts[i].year),
            onChanged: (y) => _change(() => _drafts[i].year = y),
          ),
          _PartDropdown<int>(
            key: ValueKey('about-us-ceremony-$i-month'),
            label: loc.aboutUs_monthOptional,
            value: _drafts[i].month,
            items: _months(none: loc.aboutUs_notSure),
            onChanged:
                (m) => _change(() {
                  _drafts[i].month = m;
                  if (m == null) _drafts[i].day = null;
                }),
          ),
          if (_drafts[i].month != null)
            _PartDropdown<int>(
              key: ValueKey('about-us-ceremony-$i-day'),
              label: loc.aboutUs_dayOptional,
              value: _drafts[i].day,
              items: _days(none: loc.aboutUs_notSure),
              onChanged: (d) => _change(() => _drafts[i].day = d),
            ),
          Semantics(
            container: true,
            label: loc.aboutUs_ceremonyLabelGroup,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Text(
                    loc.aboutUs_ceremonyLabelGroup,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final label in CeremonyLabel.values)
                      ChoiceChip(
                        label: Text(ceremonyLabelText(loc, label)),
                        selected: _drafts[i].label == label,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected:
                            withSelectionHaptic((on) => _change(
                              () => _drafts[i].label = on ? label : null,
                            )),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (i == 1)
            FlowTextLink(
              label: loc.aboutUs_removeCeremony,
              alignment: AlignmentDirectional.centerStart,
              onPressed: () => _change(() => _drafts.removeAt(1)),
            ),
          const SizedBox(height: Spacing.md),
        ],
        if (_drafts.length < 2)
          FlowTextLink(
            label: loc.aboutUs_addCeremony,
            alignment: AlignmentDirectional.centerStart,
            onPressed: () => setState(() => _drafts.add(_CeremonyDraft())),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- AU4

class _LivingStep extends ConsumerStatefulWidget {
  const _LivingStep({required this.step});

  final _StepContext step;

  @override
  ConsumerState<_LivingStep> createState() => _LivingStepState();
}

class _LivingStepState extends ConsumerState<_LivingStep> {
  late Living? _living = widget.step.profile.living;

  AboutUsPatch? _patch() =>
      _living == widget.step.profile.living
          ? null
          : AboutUsPatch.living(_living);

  late final _hooks = _StepHooks(
    flush: () {},
    recheck: () => widget.step.autoSave(_patch()),
  );

  @override
  void initState() {
    super.initState();
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _LivingStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Back to the saved answer (a refusal).
    if (oldWidget.step.revision != widget.step.revision) {
      _living = widget.step.profile.living;
    }
  }

  @override
  void dispose() {
    if (widget.step.single) widget.step.unbind(_hooks);
    super.dispose();
  }

  // Each answer's icon (owner 2026-12-02).
  static IconData _icon(Living living) => switch (living) {
    Living.together => Icons.home_outlined,
    Living.apartNearby => Icons.near_me_outlined,
    Living.longDistance => Icons.flight_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final quiet = ref.watch(isQuietProvider);
    final chosen = _living;
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_livingQuestion,
      onContinue:
          _living == null ? null : () => widget.step.onSubmit(_patch()),
      // As "Your relationship" (owner 2026-12-02): a line for the answer,
      // then the answers in one card.
      children: [
        // Before an answer, why it's asked; then the answer's own line
        // (owner 2026-12-02), not while celebrations are paused.
        _AnswerLine(
          key: const ValueKey('about-us-living-line'),
          text:
              chosen == null || quiet
                  ? loc.aboutUs_livingWhy
                  : switch (chosen) {
                    Living.together => loc.aboutUs_livingCheerTogether,
                    Living.apartNearby => loc.aboutUs_livingCheerNearby,
                    Living.longDistance => loc.aboutUs_livingCheerFar,
                  },
        ),
        const SizedBox(height: Spacing.md),
        _ChoicesCard(
          children: [
            for (final (i, living) in Living.values.indexed)
              _ChoiceRow(
                label: livingText(loc, living),
                icon: _icon(living),
                // Grey, the app's green once chosen, both softened (owner
                // 2026-12-02).
                color: (_living == living
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant)
                    .withValues(alpha: 0.6),
                selected: _living == living,
                last: i == Living.values.length - 1,
                onTap: () {
                  setState(() => _living = living);
                  // One question: a choice saves at once.
                  if (widget.step.single) widget.step.autoSave(_patch());
                },
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- AU5

class _ChildrenStep extends StatefulWidget {
  const _ChildrenStep({required this.step});

  final _StepContext step;

  @override
  State<_ChildrenStep> createState() => _ChildrenStepState();
}

class _ChildrenStepState extends State<_ChildrenStep> {
  late Children? _children = widget.step.profile.children;

  late final _hooks = _StepHooks(
    flush: () {},
    recheck: () => widget.step.autoSave(_patch()),
  );

  @override
  void initState() {
    super.initState();
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _ChildrenStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Back to the saved answer (a refusal).
    if (oldWidget.step.revision != widget.step.revision) {
      _children = widget.step.profile.children;
    }
  }

  @override
  void dispose() {
    if (widget.step.single) widget.step.unbind(_hooks);
    super.dispose();
  }

  // No ages asked (owner 2026-12-02: nothing used them); a save clears any
  // kept from before.
  AboutUsPatch? _patch() {
    final before = widget.step.profile;
    if (_children == before.children && before.childAgeBands.isEmpty) {
      return null;
    }
    return AboutUsPatch.children(_children);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_childrenQuestion,
      why: loc.aboutUs_childrenWhy,
      onContinue:
          _children == null ? null : () => widget.step.onSubmit(_patch()),
      children: [
        for (final children in Children.values)
          AppChoiceCard(
            // As Welcome's path cards (owner 2026-12-02).
            large: true,
            centered: true,
            // Normal weight (owner 2026-12-02).
            labelStyle: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.normal,
            ),
            label: childrenChoiceText(loc, children),
            selected: _children == children,
            onTap: () {
              setState(() => _children = children);
              // One question: a choice saves at once.
              if (widget.step.single) widget.step.autoSave(_patch());
            },
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- AU6

class _AnniversaryStep extends StatefulWidget {
  const _AnniversaryStep({required this.step});

  final _StepContext step;

  @override
  State<_AnniversaryStep> createState() => _AnniversaryStepState();
}

class _AnniversaryStepState extends State<_AnniversaryStep> {
  late AnniversarySource? _source = _savedSource();
  int? _year;
  int? _month;
  int? _day;
  String? _localError;

  /// The switch (owner 2026-12-02): off saves "no reminder"; on shows the
  /// dates, the day you got together picked first.
  late bool _on = _source != null && _source != AnniversarySource.off;

  CoupleProfile get _profile => widget.step.profile;

  AnniversarySource? _savedSource() =>
      widget.step.profile.anniversarySource == AnniversarySource.off &&
              widget.step.profile.changes[AboutUsField.anniversary] == null
          ? null
          : widget.step.profile.anniversarySource;

  late final _hooks = _StepHooks(
    flush: () {},
    recheck: () => _commit(auto: true),
  );

  void _toggle(bool on) {
    selectionHaptic();
    setState(() => _on = on);
    if (!on) {
      _select(AnniversarySource.off);
    } else if (_source == null || _source == AnniversarySource.off) {
      _select(AnniversarySource.togetherSince);
    }
    _changed();
  }

  /// One question: a choice saves at once (a date still missing a part
  /// waits for it).
  void _changed() {
    if (widget.step.single) _commit(auto: true);
  }

  @override
  void initState() {
    super.initState();
    final missing = _missing;
    _year = missing?.year;
    _month = missing?.month;
    if (widget.step.single) widget.step.bind(_hooks);
  }

  @override
  void didUpdateWidget(covariant _AnniversaryStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.revision != widget.step.revision) {
      // Back to the saved answer (a refusal).
      _source = _savedSource();
      _on = _source != null && _source != AnniversarySource.off;
      final missing = _missing;
      _year = missing?.year;
      _month = missing?.month;
      _day = null;
      _localError = null;
    }
  }

  @override
  void dispose() {
    if (widget.step.single) widget.step.unbind(_hooks);
    super.dispose();
  }

  /// What the chosen source's date still lacks for a reminder (AU6 "What
  /// day was it?"): the year and month it already has, null for a part to
  /// ask; null when nothing is needed. Preflight F-3: "The day you got
  /// together" with AU2 unanswered asks the whole date, so Together's "Add
  /// your anniversary" never dead-ends on an empty About us.
  ({int? year, int? month})? get _missing {
    switch (_source) {
      case AnniversarySource.togetherSince:
        final since = _profile.togetherSince;
        if (since == null) return (year: null, month: null);
        if (since.hasDay) return null;
        return (
          year: since.date.year,
          month:
              since.precision == DatePrecision.month ? since.date.month : null,
        );
      case AnniversarySource.ceremony1 || AnniversarySource.ceremony2:
        final i = _source == AnniversarySource.ceremony1 ? 0 : 1;
        if (_profile.ceremonies.length <= i) return null;
        final c = _profile.ceremonies[i];
        if (c.fullDate != null) return null;
        return (year: c.year, month: c.month);
      default:
        return null;
    }
  }

  void _select(AnniversarySource source) => setState(() {
    _source = source;
    _localError = null;
    final missing = _missing;
    _year = missing?.year;
    _month = missing?.month;
    _day = null;
  });

  void _fail(String message) {
    setState(() => _localError = message);
    _announce(context, message);
  }

  /// Continue in the first-time flow; with [auto], one question's answer
  /// as it is given: a date still missing a part sends nothing and says
  /// nothing until every part is chosen.
  void _commit({bool auto = false}) {
    final loc = AppLocalizations.of(context)!;
    void emit(AboutUsPatch? patch) =>
        auto ? widget.step.autoSave(patch) : widget.step.onSubmit(patch);
    // Off, never answered, is a "no" too.
    final source = _on ? _source : AnniversarySource.off;
    if (source == null) return;
    final missing = _missing;
    if (missing == null) {
      if (auto && _localError != null) setState(() => _localError = null);
      emit(
        source == _profile.anniversarySource &&
                _profile.changes[AboutUsField.anniversary] != null
            ? null
            : AboutUsPatch.anniversary(source),
      );
      return;
    }
    final year = _year;
    if (year == null) {
      if (!auto) _fail(loc.aboutUs_errorNeedsYear);
      return;
    }
    final month = _month;
    final day = _day;
    if (auto && (month == null || day == null)) return;
    // Batch-3 carry: a real day only (no 30 February rolling over).
    final date =
        month == null || day == null ? null : civilDate(year, month, day);
    if (date == null) {
      _fail(loc.aboutUs_errorNoSuchDate);
      return;
    }
    if (isFutureCivilDate(date, widget.step.today)) {
      _fail(loc.aboutUs_errorFuture);
      return;
    }
    setState(() => _localError = null);
    if (source == AnniversarySource.togetherSince) {
      emit(
        AboutUsPatch.anniversary(
          source,
          completedSince: TogetherSince(date, DatePrecision.day),
        ),
      );
      return;
    }
    final i = source == AnniversarySource.ceremony1 ? 0 : 1;
    final ceremonies = [..._profile.ceremonies];
    final c = ceremonies[i];
    ceremonies[i] = Ceremony(
      year: c.year,
      month: date.month,
      day: date.day,
      label: c.label,
    );
    emit(AboutUsPatch.anniversary(source, completedCeremonies: ceremonies));
  }

  // A date to be reminded of: grey, the app's green once chosen, both
  // softened, as "How you live" (owner 2026-12-02).
  Widget _dateRow(
    BuildContext context, {
    required String label,
    required IconData icon,
    required AnniversarySource source,
    required bool last,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _source == source;
    return _ChoiceRow(
      label: label,
      icon: icon,
      color: (selected ? scheme.primary : scheme.onSurfaceVariant).withValues(
        alpha: 0.6,
      ),
      selected: selected,
      last: last,
      onTap: () {
        _select(source);
        _changed();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final missing = _missing;
    return _StepFrame(
      step: widget.step,
      title: loc.aboutUs_anniversaryQuestion,
      hint:
          widget.step.handMadeReminder
              ? loc.aboutUs_anniversaryHandMade
              : null,
      localError: _localError,
      onContinue: _on && _source == null ? null : _commit,
      children: [
        // The switch, then the dates under it, in one card (owner
        // 2026-12-02).
        _ChoicesCard(
          children: [
            MergeSemantics(
              child: InfoRowWidget(
                title: loc.aboutUs_anniversarySwitch,
                subtitle: '',
                icon: Icons.cake_outlined,
                // The icon alone, lined up with the dates' (owner
                // 2026-12-02).
                iconColor: Theme.of(context).colorScheme.primary.withValues(
                  alpha: 0.6,
                ),
                showAvatar: false,
                pinAvatar: false,
                showDivider: _on,
                isToggleItem: true,
                toggleValue: _on,
                onToggleChanged: _toggle,
              ),
            ),
            if (_on) ...[
              // Preflight F-3: always offered (with AU2 unanswered it asks
              // the whole date below).
              _dateRow(
                context,
                label: loc.aboutUs_anniversaryTogether,
                icon: Icons.favorite_border_rounded,
                source: AnniversarySource.togetherSince,
                last: _profile.ceremonies.isEmpty,
              ),
              for (var i = 0; i < _profile.ceremonies.length && i < 2; i++)
                _dateRow(
                  context,
                  label: ceremonyAnniversaryText(loc, _profile.ceremonies[i]),
                  icon: Icons.celebration_outlined,
                  source:
                      i == 0
                          ? AnniversarySource.ceremony1
                          : AnniversarySource.ceremony2,
                  last: i == _profile.ceremonies.length - 1 || i == 1,
                ),
            ],
          ],
        ),
        if (_on && missing != null) ...[
          const SizedBox(height: Spacing.md),
          Semantics(
            header: true,
            child: Text(
              loc.aboutUs_anniversaryWhatDay,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          if (missing.year == null)
            _PartDropdown<int>(
              key: const ValueKey('about-us-anniversary-year'),
              label: loc.aboutUs_yearLabel,
              value: _year,
              items: _years(widget.step.today, _year),
              onChanged: (y) {
                setState(() => _year = y);
                _changed();
              },
            ),
          // P-19: the month only when it isn't known.
          if (missing.month == null)
            _PartDropdown<int>(
              key: const ValueKey('about-us-anniversary-month'),
              label: loc.aboutUs_monthLabel,
              value: _month,
              items: _months(),
              onChanged: (m) {
                setState(() => _month = m);
                _changed();
              },
            ),
          _PartDropdown<int>(
            key: const ValueKey('about-us-anniversary-day'),
            label: loc.aboutUs_dayLabel,
            value: _day,
            items: _days(),
            onChanged: (d) {
              setState(() => _day = d);
              _changed();
            },
          ),
        ],
      ],
    );
  }
}
