import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'dart:async';

import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/platform/age_signals.dart';
import 'package:attune/core/platform/sim_country.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/ui/motion/step_motion.dart' show kStepContentOffset;
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/age_gate_store.dart';
import 'package:attune/features/auth/sign_up/data/fresh_start_service.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_coordinator.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_draft_store.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/data/sms_code_listener.dart';
import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/domain/default_phone_country.dart';
import 'package:attune/features/auth/sign_up/domain/otp_failure.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/auth/sign_up/presentation/returning_push_ask.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/youre_in_screen.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart'
    show signUpPushAskNeededProvider, signUpPushAskProvider;
import 'package:attune/features/auth/sign_up/presentation/steps/notifications_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/account_check_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/birth_date_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/code_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/consent_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/dormant_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/fresh_start_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/no_account_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/phone_step.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/onboarding/data/onboarding_store.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/path_chooser.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/features/onboarding/presentation/widgets/catch_up_steps.dart'
    show AccountHoldStep;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// The clock the flow reads; tests pin it.
final signUpClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final signUpCoordinatorProvider = Provider.autoDispose<SignUpCoordinator>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final now = ref.watch(signUpClockProvider);
  return SignUpCoordinator(
    drafts: SignUpDraftStore(prefs, now: now),
    sender: ref.watch(codeSenderProvider),
    auth: ref.watch(signUpAuthProvider),
    accounts: ref.watch(accountServiceProvider),
    ageGate: ref.watch(ageGateStoreProvider),
    onboardingStoreFor:
        (userId) => OnboardingStore(
          prefs,
          scope: '${OnboardingStore.userScopePrefix}.$userId',
        ),
    metrics: ref.watch(metricCounterProvider),
    now: now,
    freshStart: ref.watch(freshStartGatewayProvider),
  );
});

/// `/signup` (Spec 1 §3.3, §3.4): A1–A5, N1 and "Welcome back" in one
/// route, stepped with the shared-axis transition. [entry] is how the
/// person came in; a draft on this phone can resume where it stopped.
class SignUpFlow extends ConsumerStatefulWidget {
  const SignUpFlow({super.key, required this.entry, this.backTo, this.path});

  final SignUpEntry entry;

  /// Where the first step's back button goes (`/welcome` by default).
  final String? backTo;

  /// The path chosen on Welcome (owner 2026-11-26), set once A5 has made
  /// the account; a new account's only.
  final AppPath? path;

  @override
  ConsumerState<SignUpFlow> createState() => _SignUpFlowState();

  /// Welcome to A1 moves like one step to the next (owner 2026-11-28).
  static const transitionDuration = kFlowStepForwardDuration;

  /// The route's way in: the screen comes up quickly behind the words,
  /// which cascade in with the first step (SharedAxisStep follows the
  /// route); the back button and Continue fly on from Welcome as heroes.
  /// Covered by another page, its words step aside. With reduce motion it
  /// simply appears.
  static Widget transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final leaving = CurvedAnimation(
      parent: secondaryAnimation,
      curve: const Interval(0, 0.3, curve: Easing.emphasizedAccelerate),
    );
    final sign =
        Directionality.maybeOf(context) == TextDirection.rtl ? -1.0 : 1.0;
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.35, curve: Curves.easeOut),
      ),
      // Covered, the words go but the background stays: `go` leaves
      // nothing under this page, so fading it all would show black
      // (review 2026-11-28).
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: FadeTransition(
          opacity: ReverseAnimation(leaving),
          child: AnimatedBuilder(
            animation: leaving,
            child: child,
            builder:
                (context, child) => Transform.translate(
                  offset: Offset(-sign * kStepContentOffset * leaving.value, 0),
                  child: child,
                ),
          ),
        ),
      ),
    );
  }
}

class _SignUpFlowState extends ConsumerState<SignUpFlow> {
  late final SignUpCoordinator _c = ref.read(signUpCoordinatorProvider);
  late SignUpStepId _step;
  bool _forward = true;

  /// The flow's own work (saving, sending, checking, signing out) is
  /// running: Back waits for it.
  bool _busy = false;

  /// A3's send failure, A5's save failure, DM1's and DM2's failures.
  String? _error;

  /// Raised with each DM1 or DM2 failure, so the same words are read out
  /// again (W6a).
  int _errorCount = 0;

  // A4 (review B4 I-2): what is wrong with the code (read out and red; a
  // wrong code also shakes), apart from a notice about anything else.
  String? _codeError;
  int _codeErrorCount = 0;
  int _shakeCount = 0;
  String? _notice;
  int _noticeCount = 0;

  /// System back on A4, handed to the step so it runs through the step's
  /// own guard ("Wrong number? Change it").
  final _codeBack = ValueNotifier<int>(0);
  bool _accepted = false;

  /// Completed when A4's accepted animation has finished (the boxes become
  /// a check, owner 2026-11-28).
  Completer<void>? _acceptedShown;

  /// The account check (review B5 fix round 2): the first read is running;
  /// how many reads failed.
  bool _accountChecking = false;
  int _accountFails = 0;

  /// A resend refused "for {minutes} minutes" waits until then (B5 M-3).
  DateTime? _resendNotBefore;
  int? _guestYear;
  String? _welcomeName;

  /// W6b (§3.3 A2, platform_age_signals): the platform's age signal, read
  /// once when A2 first shows; held in memory, never stored or sent.
  Future<AgeSignal>? _ageSignal;

  /// The longest A2's Continue waits for a signal still out.
  static const _signalWait = Duration(seconds: 30);

  /// The app's background and return (review B5 fix round 5): the
  /// coordinator drops A1/A2 that no code was sent for after more than 5
  /// minutes away, and the flow then starts again with empty fields.
  late final AppLifecycleListener _lifecycle;

  /// Bumped by each such restart: the steps are built afresh (no field
  /// keeps what was typed, nothing fades out), and work begun before it
  /// lands nowhere.
  int _restarts = 0;

  /// W2c: Android reads A4's code from its SMS (no permission) and A4
  /// fills it in ([_autofill]). On from the moment A3's send goes out (or
  /// A4's first frame, for a resumed draft) until the send fails or the
  /// flow leaves A4.
  late final SmsCodeListener _listener;
  bool _listening = false;

  /// A [SmsCodeListener.next] is out; [_listenRound] tells its answer from
  /// one asked for before the listener last stopped.
  bool _awaitingCode = false;
  int _listenRound = 0;
  String? _autofill;

  @override
  void initState() {
    super.initState();
    _listener = ref.read(smsCodeListenerProvider);
    _step = _c.start(widget.entry, path: widget.path);
    if (_c.needsAccountCheck) {
      // Review B5 I-1, I-2: a proven number whose account wasn't read yet
      // opens on the account check while the server is asked; no code.
      _step = SignUpStepId.accountCheck;
      _accountChecking = true;
      unawaited(_checkAccount());
    }
    if (_step == SignUpStepId.code) _listenForCode();
    if (_step == SignUpStepId.birthDate) _readAgeSignalOnce();
    // Review B6 M-2: the anon config may not be known yet when A2 opens
    // (first install, slow network); A2 asks once it arrives on.
    ref.listenManual(ageSignalSettingsProvider, (_, next) {
      if (next.on && _step == SignUpStepId.birthDate) _readAgeSignalOnce();
    });
    _lifecycle = AppLifecycleListener(
      onHide: _c.wentToBackground,
      onShow: _cameBack,
    );
    // A3's default country, read early so it is ready by then.
    ref.read(deviceCountryProvider.future).ignore();
    _c.guestBirthYear().then((year) {
      if (mounted && year != null) setState(() => _guestYear = year);
    });
  }

  @override
  void dispose() {
    _stopListening();
    _lifecycle.dispose();
    _codeBack.dispose();
    super.dispose();
  }

  /// Back from the background, before the screen shows again (it is still
  /// covered while inactive). Only the steps that hold typed A1/A2, or
  /// A5 for an account no code was sent for, start again.
  void _cameBack() {
    final restartAt = _c.cameBack();
    if (restartAt == null || !mounted) return;
    const typed = {
      SignUpStepId.name,
      SignUpStepId.birthDate,
      SignUpStepId.phone,
      // W6a fix round 1 (I-1): DM2's number and A1/A2 are bound to no code
      // once the fresh start dropped it, so they go like any typed step.
      SignUpStepId.freshStart,
      SignUpStepId.consent,
    };
    if (!typed.contains(_step)) return;
    // A send still out from before listens for a number that is gone.
    _stopListening();
    // The WhatsApp question or the country picker over A3 asks about what
    // was typed before: it goes with it (review B8 m-2).
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
    setState(() {
      _restarts++;
      _forward = true;
      _step = restartAt;
      _busy = false;
      _error = null;
      _codeError = null;
      _notice = null;
      _accepted = false;
    });
  }

  AppLocalizations get _loc => AppLocalizations.of(context)!;

  /// A2b was left this run (answered, or "Not now"): it isn't shown again;
  /// Back from A3 goes to A2.
  bool _pushAsked = false;

  /// The account behind the verified number, once it is known to exist.
  VerifiedExisting? _returning;

  /// After A2: A3. The notifications screen comes after the terms now,
  /// once the account is made (owner 2026-12-16), not before the number.
  Future<void> _goAfterBirthDate() async {
    if (mounted && _step == SignUpStepId.birthDate) _go(_c.afterBirthDate);
  }

  /// Where the notifications screen goes on to, set when it is shown after
  /// the terms ("You're in", or the path's own place).
  VoidCallback? _afterPush;

  /// After the terms (the account made): the notifications screen first
  /// when this phone can still be asked and it wasn't answered this run
  /// (owner 2026-12-16), then [onward]. Never on the returning way, which
  /// has its own (returningNotifications).
  Future<void> _pushAskThen(VoidCallback onward) async {
    var asks = false;
    if (!_pushAsked) {
      try {
        asks = await ref.read(signUpPushAskNeededProvider.future);
      } catch (_) {
        asks = false;
      }
    }
    if (!mounted) return;
    if (!asks) return onward();
    _afterPush = onward;
    _busy = false;
    _go(SignUpStepId.notifications);
  }

  void _leavePushAsk() {
    _pushAsked = true;
    final onward = _afterPush;
    _afterPush = null;
    onward?.call();
  }

  void _go(SignUpStepId step, {bool forward = true}) {
    setState(() {
      _forward = forward;
      _step = step;
      _error = null;
      _codeError = null;
      _notice = null;
      _accepted = false;
      // A code read while A3's send was out is A4's (review B8 m-1).
      if (step != SignUpStepId.code) _autofill = null;
    });
    step == SignUpStepId.code ? _listenForCode() : _stopListening();
    if (step == SignUpStepId.birthDate) _readAgeSignalOnce();
  }

  /// W6b: asks the platform once, when A2 first shows. A minor or
  /// supervised answer while A2 is still up stops the flow at X1 before
  /// any date is typed; otherwise A2's Continue weighs it (the stricter
  /// wins). Off, unknown or unavailable: the date decides.
  void _readAgeSignalOnce() {
    if (_ageSignal != null) return;
    final settings = ref.read(ageSignalSettingsProvider);
    if (!settings.on) return;
    final read = ref.read(ageSignalReaderProvider);
    final signal = Future<AgeSignal>.sync(
      () => read(settings.storefronts),
    ).catchError((Object _) => AgeSignal.none);
    _ageSignal = signal;
    unawaited(
      signal.then((answer) async {
        if (!mounted || !answer.stopsSignUp) return;
        if (_step != SignUpStepId.birthDate || _busy) return;
        _busy = true;
        await _c.stopForAgeSignal();
        if (!mounted) return;
        ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
        context.go(RouteNames.ageStop);
      }),
    );
  }

  /// The signal for A2's Continue: null when none was asked for; a signal
  /// still out after [_signalWait] counts as unavailable.
  Future<AgeSignal?> _settledAgeSignal() async {
    final signal = _ageSignal;
    if (signal == null) return null;
    return signal.timeout(_signalWait, onTimeout: () => AgeSignal.none);
  }

  /// Listens for A4's SMS, unless a listen is already out.
  void _listenForCode() {
    _listening = true;
    if (_awaitingCode) return;
    _awaitingCode = true;
    final round = _listenRound;
    unawaited(
      _listener.next().then(
        (code) {
          if (round != _listenRound) return;
          _awaitingCode = false;
          if (!mounted || code == null) return;
          setState(() => _autofill = code);
        },
        onError: (Object _) {
          if (round == _listenRound) _awaitingCode = false;
        },
      ),
    );
  }

  void _stopListening() {
    _autofill = null;
    if (!_listening) return;
    _listening = false;
    _awaitingCode = false;
    _listenRound++;
    _listener.stop().ignore();
  }

  void _leave() => context.go(widget.backTo ?? RouteNames.welcome);

  void _back() {
    // A4's Back is the step's own "Wrong number? Change it", through its
    // guard: never while a code is checked or sent, and once however often
    // it is pressed.
    if (_step == SignUpStepId.code) {
      _codeBack.value++;
      return;
    }
    // A1–A3's work lands on the step it started from, so Back waits for it.
    if (_busy) return;
    switch (_step) {
      case SignUpStepId.name:
        // Welcome keeps the path chosen (owner 2026-12-15).
        final path = widget.path;
        widget.backTo == null && path != null
            ? context.go('${RouteNames.welcome}?path=${path.name}')
            : _leave();
      case SignUpStepId.birthDate:
        _go(SignUpStepId.name, forward: false);
      case SignUpStepId.dormant:
        // W6a fix round 1 (ruling I-2): DM1 leaves neutrally, nothing kept
        // and nothing parked; it never says whether an account exists.
        unawaited(_leaveDormant());
      case SignUpStepId.phone:
        // The draft's own way in: a resumed draft opens on a bare /signup.
        _c.draft.entry == SignUpEntry.returning && _c.draft.name == null
            ? _leave()
            : _go(SignUpStepId.birthDate, forward: false);
      case SignUpStepId.guestConsent:
        _go(SignUpStepId.phone, forward: false);
      case SignUpStepId.code:
      case SignUpStepId.consent:
      case SignUpStepId.consentUpdate:
      // After the terms (owner 2026-12-16): the account is made.
      case SignUpStepId.notifications:
      case SignUpStepId.noAccount:
      case SignUpStepId.returningNotifications:
      case SignUpStepId.accountCheck:
      // W6a: DM2 and H1 have no way back to the code that was refused;
      // only their own buttons leave.
      case SignUpStepId.freshStart:
      case SignUpStepId.held:
        // Signed in by now: only the screen's own buttons leave.
        break;
    }
  }

  /// WhatsApp codes are only for numbers with no account yet (final review
  /// I-2): the server sends an existing account's code by SMS whatever is
  /// asked, so the returning way (the draft's own way in) never offers it.
  bool get _offersWhatsApp => _c.draft.entry != SignUpEntry.returning;

  String _sendError(OtpSendFailure failure) => switch (failure.kind) {
    OtpSendFailureKind.rateLimited => _loc.flow_tooManyCodes(
      failure.minutes ?? 1,
    ),
    // Never an option that isn't there.
    OtpSendFailureKind.unavailable =>
      _offersWhatsApp ? _loc.flow_sendFailed : _loc.flow_sendFailedSms,
    OtpSendFailureKind.signInOff => _loc.flow_phoneUnavailable,
  };

  /// [send], with anything it didn't expect read as "couldn't send".
  Future<OtpSendFailure?> _sending(
    Future<OtpSendFailure?> Function() send,
  ) async {
    try {
      return await send();
    } catch (_) {
      return const OtpSendFailure(OtpSendFailureKind.unavailable);
    }
  }

  Future<void> _send(String e164, String iso, {String channel = 'sms'}) async {
    final restarts = _restarts;
    // Listening before the request goes out (review B8 m-1): the SMS can
    // land before the send has returned, and it is A4's code then.
    _listenForCode();
    setState(() {
      _busy = true;
      _error = null;
      _autofill = null;
    });
    final failure = await _sending(
      () => _c.sendCode(phoneE164: e164, countryIso: iso, channel: channel),
    );
    // A restart stopped the listener already (and a new send may be
    // listening by now).
    if (!mounted || restarts != _restarts) return;
    setState(() => _busy = false);
    if (failure != null) {
      _stopListening();
      setState(() => _error = _sendError(failure));
      return;
    }
    _resendNotBefore = null;
    _go(SignUpStepId.code);
  }

  Future<void> _resend({String channel = 'sms'}) async {
    // Listening again for the new SMS when the last one was read, or the
    // listener gave up (the SMS Retriever waits 5 minutes).
    if (_step == SignUpStepId.code) _listenForCode();
    setState(() => _busy = true);
    final failure = await _sending(() => _c.sendCode(channel: channel));
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (failure != null) {
        // Not about the code: a notice, the boxes untouched.
        _notice = _sendError(failure);
        _noticeCount++;
        final minutes = failure.minutes;
        if (failure.kind == OtpSendFailureKind.rateLimited && minutes != null) {
          _resendNotBefore = ref
              .read(signUpClockProvider)()
              .add(Duration(minutes: minutes));
        }
      } else {
        _notice = null;
        _codeError = null;
        _resendNotBefore = null;
      }
    });
  }

  /// A3's "Read Opinions first" (owner 2026-11-26): A2 already found an
  /// adult, so the guest pass G1 gives is granted with that year (as G1
  /// does), and Opinions opens as a guest.
  ///
  /// What is kept: the guest pass, and A2's birth year (the pass's own
  /// keystore entry), which pre-fills A2 next time. What is not: the name,
  /// the full date of birth and the Welcome path. No code was sent, so they
  /// were in memory only and go with this screen (review B5 fix round 5).
  /// Signing up later from the guest tab starts at Welcome again.
  ///
  /// A pass that can't be saved keeps the person on A3 with the save error.
  Future<void> _readOpinions(DateTime birthDate) async {
    if (_busy) return;
    _busy = true;
    final routing = ref.read(routingNotifierProvider);
    try {
      await ref.read(ageGateStoreProvider).passGuestGate(birthDate.year);
    } catch (error) {
      debugPrint('[sign-up] guest pass not saved: ${error.runtimeType}');
      _busy = false;
      if (mounted) setState(() => _error = _loc.flow_saveFailed);
      return;
    }
    _busy = false;
    routing.setGuestAgeOk(true);
    if (mounted) context.go(RouteNames.home);
  }

  Future<void> _changeNumber() async {
    await _c.changeNumber();
    if (mounted) _go(SignUpStepId.phone, forward: false);
  }

  Future<void> _verify(String code) async {
    setState(() {
      _busy = true;
      _codeError = null;
    });
    VerifyOutcome outcome;
    try {
      outcome = await _c.verify(code);
    } catch (_) {
      outcome = const VerifyFailed(OtpVerifyFailure.unavailable);
    }
    if (!mounted) return;
    await _afterVerify(outcome);
  }

  /// The hold's "Try again"; the step stays busy until it has finished.
  Future<void> _retryResolve() => _checkAccount();

  /// Which account the verified number is (A4's "Try again", and the
  /// check a signed-in or unchecked draft opens with).
  Future<void> _checkAccount() async {
    VerifyOutcome outcome;
    try {
      outcome = await _c.resolveVerified();
    } catch (_) {
      outcome = const VerifiedUnresolved();
    }
    if (mounted) await _afterVerify(outcome, announce: false);
  }

  /// [announce]: read out "Code accepted" and hold on the check, after a
  /// code typed just now; a check that only reads the account goes on.
  Future<void> _afterVerify(
    VerifyOutcome outcome, {
    bool announce = true,
  }) async {
    if (outcome is VerifiedBlocked) {
      // Final review M-1: no account to sign in to, and creating one is
      // closed on this phone: X1, at once (never animated).
      ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
      context.go(RouteNames.ageStop);
      return;
    }
    if (outcome is VerifiedDormant) {
      // W6a (§3.5): a recycled number. DM1, never animated.
      setState(() => _busy = false);
      _go(SignUpStepId.dormant);
      return;
    }
    if (outcome is VerifiedHeld) {
      // W6a (§3.15; W3 carry C-2): H1 first. An age hold blocks this phone
      // too, as the gate's H1 does (the coordinator wrote the block first).
      setState(() => _busy = false);
      _go(SignUpStepId.held);
      if (outcome.age) {
        // The block closes /signup but the returning way (M-1), so H1 takes
        // that way in before the router hears of the block: the same route,
        // so the same page and this state (nothing rebuilt), and H1 never
        // turns into X1. (Not replace(): go_router 10.2 loses the path of a
        // replaced location on its next refresh.)
        if (widget.entry != SignUpEntry.returning) {
          final backTo = widget.backTo;
          final returning = Uri(
            path: RouteNames.signUp,
            queryParameters: {
              'entry': SignUpEntry.returning.wire,
              if (backTo != null) 'back': backTo,
            },
          );
          GoRouter.of(context).go(returning.toString());
        }
        ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
      }
      return;
    }
    if (outcome is VerifiedUnresolved ||
        (outcome is VerifyFailed && _step == SignUpStepId.accountCheck)) {
      // The number is proven (the code is spent); only the account is
      // unread: the hold, in its own words, never A4 (fix round 2).
      setState(() {
        _busy = false;
        _accountChecking = false;
        _accountFails++;
      });
      if (_step != SignUpStepId.accountCheck) _go(SignUpStepId.accountCheck);
      return;
    }
    if (outcome is VerifyFailed) {
      final failure = outcome.failure;
      // The haptic and the shake are for a wrong code only (§3.3 A4).
      if (failure == OtpVerifyFailure.wrongCode) HapticFeedback.mediumImpact();
      setState(() {
        _busy = false;
        switch (failure) {
          case OtpVerifyFailure.wrongCode:
            _codeError = _loc.flow_codeWrong;
            _codeErrorCount++;
            _shakeCount++;
          case OtpVerifyFailure.expired:
            _codeError = _loc.flow_codeExpired;
            _codeErrorCount++;
          case OtpVerifyFailure.rateLimited:
            // Auth gives no minutes for this one (review B5 M-3).
            _notice = _loc.flow_tooManyTries;
            _noticeCount++;
          case OtpVerifyFailure.unavailable:
            _notice = _loc.flow_codeCheckFailed;
            _noticeCount++;
        }
      });
      return;
    }
    // Accepted: the boxes gather into a check (owner 2026-11-28), then the
    // flow moves on.
    final shown = _acceptedShown = Completer<void>();
    setState(() {
      _busy = false;
      _accepted = true;
      _codeError = null;
      _notice = null;
    });
    if (announce) {
      SemanticsService.announce(
        _loc.flow_codeAccepted,
        Directionality.of(context),
      );
      // When the check has drawn in; never longer than 3 s whatever happens
      // to the screen.
      try {
        await shown.future.timeout(const Duration(seconds: 3));
      } on TimeoutException {
        // Moved on regardless.
      }
      if (!mounted) return;
    }
    switch (outcome) {
      case VerifiedNew(:final next):
        _go(next);
      case VerifiedExisting(:final firstName, :final needsConsent):
        _welcomeName = firstName;
        _returning = outcome;
        needsConsent ? _go(SignUpStepId.consentUpdate) : await _welcomeBack();
      default:
        break;
    }
  }

  /// DM1's "I'm new to Attune" (W6a, §3.5).
  Future<void> _startFresh() async {
    // Back waits for it: the park may already be running.
    _busy = true;
    FreshStartOutcome outcome;
    try {
      outcome = await _c.startFresh();
    } catch (_) {
      outcome = FreshStartOutcome.failed;
    } finally {
      _busy = false;
    }
    if (!mounted) return;
    switch (outcome) {
      case FreshStartOutcome.done:
        _go(SignUpStepId.freshStart);
      case FreshStartOutcome.expired:
        // The challenge is spent or too old: the number again, for a new
        // code (which challenges again if the account is still dormant).
        _go(SignUpStepId.phone, forward: false);
        setState(() => _error = _loc.flow_dormantExpired);
      case FreshStartOutcome.tryLater:
        setState(() {
          _error = _loc.flow_dormantTryLater;
          _errorCount++;
        });
      case FreshStartOutcome.failed:
        setState(() {
          _error = _loc.flow_dormantFailed;
          _errorCount++;
        });
      case FreshStartOutcome.blocked:
        // Fix round 1: creating an account is closed on this phone, so
        // nothing was parked: X1, at once (never animated).
        ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
        context.go(RouteNames.ageStop);
    }
  }

  /// DM1's system back (fix round 1, ruling I-2): the challenge and the
  /// draft go, then the way in's back (Welcome by default).
  Future<void> _leaveDormant() async {
    _busy = true;
    try {
      await _c.leaveDormant();
    } catch (_) {
      // Nothing on the phone is worth keeping DM1 for.
    }
    _busy = false;
    // Fix round M-4: the way in's own back (the intro for "I already have
    // an account"), else Welcome.
    if (mounted) _leave();
  }

  /// DM2's "Send code": a new code to the same number, then A4.
  Future<void> _sendFreshCode() async {
    _listenForCode();
    final failure = await _sending(() => _c.sendCode());
    if (!mounted) return;
    if (failure != null) {
      _stopListening();
      setState(() {
        // DM2 offers SMS only (fix round 1): never "or try WhatsApp".
        _error =
            failure.kind == OtpSendFailureKind.unavailable
                ? _loc.flow_sendFailedSms
                : _sendError(failure);
        _errorCount++;
      });
      return;
    }
    _resendNotBefore = null;
    _go(SignUpStepId.code);
  }

  /// Signed back in: straight on, no in-between screen; "Welcome back" is a
  /// snackbar on the home (owner 2026-12-02).
  Future<void> _welcomeBack() async {
    final account = _returning;
    // Not twice in one run: A2b was already answered (a number typed in
    // sign-up that turned out to have an account). Never for a held account.
    final mayAsk = account != null && !account.held && !_pushAsked;
    if (mayAsk && account.gateOwed) {
      // The gate asks once nothing is missing (an under-18 date stops first).
      ref.read(returningPushAskProvider.notifier).state = account.userId;
    }
    final asking =
        mayAsk && !account.gateOwed
            ? readPushAskNeeded(ref)
            : Future.value(false);
    final asks = await asking;
    if (!mounted) return;
    asks ? _go(SignUpStepId.returningNotifications) : _homeWelcomed();
  }

  /// Home, with "Welcome back" as the app's success snackbar. The app's
  /// messenger carries it over to the home's own screen.
  void _homeWelcomed() {
    final name = _welcomeName;
    final words =
        name == null || name.isEmpty
            ? _loc.flow_welcomeBackNoName
            : _loc.flow_welcomeBack(name);
    context.go(RouteNames.home);
    context.showSuccessSnackbar(words);
  }

  Future<void> _agree() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    if (_step == SignUpStepId.consentUpdate) {
      try {
        await _c.acceptUpdatedTerms();
      } catch (_) {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = _loc.flow_saveFailed;
          });
        }
        return;
      }
      if (mounted) await _welcomeBack();
      return;
    }
    // Read before A5: completing drops the draft.
    final path = _c.draft.path;
    final name = _c.draft.name;
    final invited = _c.draft.entry == SignUpEntry.invite;
    final userId = _c.draft.verifiedUserId;
    CompleteOutcome outcome;
    try {
      outcome = await _c.complete();
    } catch (_) {
      outcome = CompleteOutcome.failed;
    }
    if (!mounted) return;
    switch (outcome) {
      case CompleteOutcome.done:
      case CompleteOutcome.queued:
        final next = await _setChosenPath(
          userId: userId,
          path: path,
          accountMade: outcome == CompleteOutcome.done,
        );
        // "You're in" first, then on to [next] (owner 2026-11-28). An
        // invite joins a partner: the partner's tools. Only once the
        // account exists: one only queued offline goes straight on (review
        // M5), so the welcome never promises what a later refusal undoes.
        if (!mounted) return;
        await _pushAskThen(() {
          if (!mounted) return;
          if (outcome == CompleteOutcome.queued) {
            context.go(next);
          } else {
            context.go(
              YoureInScreen.location(
                next: next,
                path: path ?? (invited ? AppPath.relationship : null),
              ),
              // The name off the location (checklist 1.11).
              extra: name,
            );
          }
        });
      case CompleteOutcome.notEligible:
        ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
        context.go('${RouteNames.ageStop}?from=server');
      case CompleteOutcome.phoneRequired:
        setState(() {
          _busy = false;
          _error = _loc.flow_signupPhoneRequired;
        });
      case CompleteOutcome.signedOut:
        // Review B5 M-7: the session ended; A3 for a new code.
        _go(SignUpStepId.phone, forward: false);
        setState(() {
          _busy = false;
          _error = _loc.flow_codeExpired;
        });
      case CompleteOutcome.failed:
        setState(() {
          _busy = false;
          _error = _loc.flow_saveFailed;
        });
    }
  }

  /// The path chosen on Welcome, set as A6 sets it once the account exists
  /// (owner 2026-11-26), so the gate never asks again. Returns where to go:
  /// R1 after Relationship (as the gate does), home otherwise; with a
  /// partner's invite stored, where the gate takes it instead (fix round
  /// I-1): RI-3 under flow_couples_v2, else home, never R1.
  ///
  /// Queued for the replay only when it couldn't reach the server (the
  /// account only queued, offline, `path:needs_signup`), and never Dating
  /// (D20). A refusal is not queued (fix round M-1): its replay would be
  /// refused too, so home, where the gate asks A6. The account is made
  /// already, so nothing here can undo it: any failure goes home.
  Future<String> _setChosenPath({
    required String? userId,
    required AppPath? path,
    required bool accountMade,
  }) async {
    if (userId == null || path == null) return RouteNames.home;
    try {
      var unreached = true;
      if (accountMade && mounted) {
        final chosen = await choosePath(
          context,
          ref,
          userId: userId,
          path: path,
        );
        if (chosen == PathChoiceOutcome.done) {
          return path == AppPath.relationship
              ? _afterRelationship(userId)
              : RouteNames.home;
        }
        unreached =
            chosen == PathChoiceOutcome.offline ||
            chosen == PathChoiceOutcome.needsSignUp;
      }
      if (unreached && path != AppPath.dating) {
        await _c.queuePath(userId, path);
        // The snapshot reads the queued path: no A6 for it.
        ref.read(homeStateProvider(userId).notifier).reloadLocal();
      }
    } catch (error) {
      debugPrint('[sign-up] path not set: ${error.runtimeType}');
    }
    return RouteNames.home;
  }

  /// R1 after a Relationship choice, unless a partner's invite is stored:
  /// then RI-3 (`/join-invite`) under flow_couples_v2, else home, as the
  /// gate does (onboarding_gate_v2.dart `_next`).
  String _afterRelationship(String userId) {
    final store = OnboardingStore(
      ref.read(sharedPreferencesProvider),
      scope: '${OnboardingStore.userScopePrefix}.$userId',
    );
    if (store.pendingInviteCode == null) return RouteNames.invitePartner;
    return ref.read(flowCouplesV2Provider)
        ? RouteNames.joinInvite
        : RouteNames.home;
  }

  Future<void> _notNow() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _c.notNow();
    } catch (_) {
      // Still signed in: say so, and leave both buttons usable again.
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _loc.flow_saveFailed;
        });
      }
      return;
    }
    // Fix round M-4: the way in's own back, else Welcome.
    if (mounted) _leave();
  }

  Future<void> _useDifferentNumber() async {
    setState(() => _error = null);
    try {
      await _c.useDifferentNumber();
    } catch (_) {
      // Still signed in: say so on N1 (review B5 M-5).
      if (mounted) setState(() => _error = _loc.flow_saveFailed);
      return;
    }
    if (mounted) _go(SignUpStepId.phone, forward: false);
  }

  /// A3's "Read Opinions first" (fix round M-2): a new account with A2
  /// passed and no account proven yet (a signed-in A3 is bounced back by
  /// the router's resume), on a phone that isn't a guest already (it would
  /// lead back to where they came from) and isn't under X1's block.
  bool _offersReadOpinions(SignUpDraft draft) {
    if (draft.entry != SignUpEntry.newAccount) return false;
    if (draft.birthDate == null || draft.verifiedUserId != null) return false;
    final routing = ref.read(routingNotifierProvider);
    if (routing.guestAgeOk || routing.underAgeBlocked) return false;
    return !ref.read(ageGateStoreProvider).guestOk;
  }

  PhoneCountry? _initialCountry(DeviceCountries? device) {
    final saved = _c.draft.countryIso;
    return defaultPhoneCountry(
      simIso: saved ?? device?.sim,
      regionIso: device?.region,
    );
  }

  String _initialNational() {
    final e164 = _c.phoneForA3;
    if (e164 == null) return '';
    try {
      return PhoneNumber.parse(e164).nsn;
    } catch (_) {
      return '';
    }
  }

  /// A new account's place in the flow, Welcome being the first of six
  /// (owner 2026-11-28); other ways in, and the other screens, show none.
  Widget _withProgress(Widget step) {
    if (_c.draft.entry != SignUpEntry.newAccount) return step;
    final asks = ref.watch(signUpPushAskNeededProvider).valueOrNull ?? false;
    final at = flowProgressStep(_step, asksNotifications: asks);
    if (at == null) return step;
    return FlowProgress(
      step: at,
      total: flowProgressTotal(asksNotifications: asks),
      child: step,
    );
  }

  Widget _stepWidget() {
    final draft = _c.draft;
    switch (_step) {
      case SignUpStepId.name:
        return NameStep(
          initialName: draft.name,
          path: draft.path,
          onBack: _back,
          onSubmit: (name) async {
            _busy = true;
            try {
              await _c.saveName(name);
            } finally {
              _busy = false;
            }
            if (mounted) _go(SignUpStepId.birthDate);
          },
        );
      case SignUpStepId.birthDate:
        return BirthDateStep(
          // The phone's own region, not the app's language-only locale:
          // Ghana writes the day first (Review Focus 1, review B3 I-1).
          order: birthDateOrderFor(
            WidgetsBinding.instance.platformDispatcher.locale,
          ),
          todayUtc: _c.todayUtc,
          initialDate: draft.birthDate,
          initialYear: _guestYear,
          // A1's name opens A2's title (owner 2026-11-28).
          name: draft.name,
          path: draft.path,
          onBack: _back,
          onSubmit: (date) async {
            _busy = true;
            final bool adult;
            try {
              adult = await _c.saveBirthDate(
                date,
                signal: await _settledAgeSignal(),
              );
            } finally {
              _busy = false;
            }
            if (!mounted) return;
            if (!adult) {
              ref.read(routingNotifierProvider).setUnderAgeBlocked(true);
              context.go(RouteNames.ageStop);
              return;
            }
            await _goAfterBirthDate();
          },
        );
      case SignUpStepId.notifications:
        // After the terms (owner 2026-12-16): signed in, so no Back.
        return NotificationsStep(
          path: draft.path,
          onAsk: () async {
            await ref.read(signUpPushAskProvider).askBeforeSignIn();
            // Asked: a later sign-up in this run reads the phone afresh.
            ref.invalidate(signUpPushAskNeededProvider);
            if (mounted && _step == SignUpStepId.notifications) {
              _leavePushAsk();
            }
          },
          onNotNow: _leavePushAsk,
        );
      case SignUpStepId.phone:
        final birthDate = draft.birthDate;
        final device = ref.watch(deviceCountryProvider);
        if (device.isLoading) {
          // The SIM answers within a second; the country picker must not
          // open before it has.
          return FlowFrame(
            title: _loc.flow_phoneTitle,
            hint: _loc.flow_phoneHint,
            onBack: _back,
            body: const SizedBox.shrink(),
          );
        }
        return PhoneStep(
          initialCountry: _initialCountry(device.valueOrNull),
          initialNational: _initialNational(),
          busy: _busy,
          sendError: _error,
          onBack: _back,
          onSend: _send,
          onSendWhatsApp:
              _offersWhatsApp
                  ? (e164, iso) => _send(e164, iso, channel: 'whatsapp')
                  : null,
          // A new account past A2's adult check only, before any account is
          // proven, on a phone without the guest pass (or the block).
          // The terms first (owner 2026-11-28), then Opinions.
          onReadOpinions:
              _offersReadOpinions(draft) && birthDate != null
                  ? () => _go(SignUpStepId.guestConsent)
                  : null,
        );
      case SignUpStepId.code:
        final now = ref.read(signUpClockProvider);
        return CodeStep(
          phoneE164: draft.phoneE164 ?? '',
          lastSentAt: draft.lastSentAt,
          sendCount: draft.sendCount,
          now: now,
          busy: _busy,
          accepted: _accepted,
          onAcceptedShown: () {
            final shown = _acceptedShown;
            if (shown != null && !shown.isCompleted) shown.complete();
          },
          errorText: _codeError,
          errorCount: _codeErrorCount,
          shakeCount: _shakeCount,
          noticeText: _notice,
          noticeCount: _noticeCount,
          resendNotBefore: _resendNotBefore,
          systemBack: _codeBack,
          onCode: _verify,
          onResend: _resend,
          onChangeNumber: _changeNumber,
          lastChannel: draft.channel,
          onTryWhatsApp:
              _offersWhatsApp ? () => _resend(channel: 'whatsapp') : null,
          // W2 never offers a call: voice is off on the server (batch 7
          // M-4), until it can tell an answering machine from a person.
          autofillCode: _autofill,
        );
      case SignUpStepId.guestConsent:
        final guestYear = draft.birthDate;
        return ConsentStep(
          busy: _busy,
          errorText: _error,
          onAgree: () async {
            if (guestYear != null) await _readOpinions(guestYear);
          },
          // Not yet: back to the number.
          onNotNow: () => _go(SignUpStepId.phone, forward: false),
        );
      case SignUpStepId.consent:
      case SignUpStepId.consentUpdate:
        return ConsentStep(
          updatedTerms: _step == SignUpStepId.consentUpdate,
          busy: _busy,
          errorText: _error,
          onAgree: _agree,
          onNotNow: _notNow,
        );
      case SignUpStepId.noAccount:
        return NoAccountStep(
          errorText: _error,
          onCreate: () => _go(SignUpStepId.name),
          onOtherNumber: _useDifferentNumber,
        );
      case SignUpStepId.returningNotifications:
        return NotificationsStep(
          path: _returning?.path,
          onAsk: () async {
            await ref.read(signUpPushAskProvider).askBeforeSignIn();
            ref.invalidate(signUpPushAskNeededProvider);
            if (mounted) _homeWelcomed();
          },
          onNotNow: _homeWelcomed,
        );
      case SignUpStepId.dormant:
        return DormantStep(
          onNew: _startFresh,
          errorText: _error,
          errorCount: _errorCount,
        );
      case SignUpStepId.freshStart:
        return FreshStartStep(
          phoneE164: draft.phoneE164 ?? '',
          onSend: _sendFreshCode,
          errorText: _error,
          errorCount: _errorCount,
        );
      case SignUpStepId.held:
        // Nobody is signed in (the hook issued no token): "Sign out" leaves.
        return AccountHoldStep(onSignOut: _leave);
      case SignUpStepId.accountCheck:
        return AccountCheckStep(
          checking: _accountChecking,
          failCount: _accountFails,
          errorText: _error,
          onRetry: _retryResolve,
          onNotNow: _notNow,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Consent, the under-18 stop and the account screens are never
    // animated (§2.2): they replace the previous step at once.
    final still =
        _step == SignUpStepId.consent ||
        _step == SignUpStepId.guestConsent ||
        _step == SignUpStepId.consentUpdate ||
        _step == SignUpStepId.dormant ||
        _step == SignUpStepId.freshStart ||
        _step == SignUpStepId.held;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: KeyedSubtree(
        key: ValueKey(_restarts),
        child:
            still
                ? KeyedSubtree(
                  key: ValueKey(_step),
                  child: _withProgress(_stepWidget()),
                )
                : SharedAxisStep(
                  stepKey: _step,
                  forward: _forward,
                  // The back button and Continue hold, the words move
                  // (owner 2026-11-28).
                  choreographed: true,
                  child: _withProgress(_stepWidget()),
                ),
      ),
    );
  }
}
