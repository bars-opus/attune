import 'dart:async';

import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/platform/age_signals.dart';
import 'package:attune/features/auth/data/passwordless_auth_service.dart'
    show AccountDormant, AccountUnderReview, HookRefusal;
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/age_gate_store.dart';
import 'package:attune/features/auth/sign_up/data/fresh_start_service.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_draft_store.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/domain/display_name_validator.dart';
import 'package:attune/features/auth/sign_up/domain/otp_failure.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/onboarding/data/onboarding_store.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter/foundation.dart';

/// The steps `/signup` can show (Spec 1 §3.3, §3.4).
enum SignUpStepId {
  name,
  birthDate,

  /// A2b · Notifications (owner 2026-11-28): shown by the flow after the
  /// terms, once the account is made (owner 2026-12-16; was between A2 and
  /// A3), when the OS can still ask; nothing is saved for it.
  notifications,
  phone,
  code,
  consent,

  /// A3's "Continue as guest" (owner 2026-11-28): the terms first, as
  /// at the end of the number's way; agreeing opens Opinions as a guest.
  guestConsent,
  consentUpdate,
  noAccount,

  /// The notifications screen on its own, after signing back in (owner
  /// 2026-11-30): only while notifications are off and can be asked for.
  returningNotifications,

  /// The account of a proven number is read, or couldn't be (offline).
  accountCheck,

  /// DM1 · Welcome (W6a, §3.5): the number's account is dormant.
  dormant,

  /// DM2 · One more code to finish (W6a, §3.5).
  freshStart,

  /// H1 · Account check, from the access-token hook (W6a, §3.15).
  held,
}

/// Where a verified code leads.
sealed class VerifyOutcome {
  const VerifyOutcome();
}

/// A new account: A5 (or N1 when A1/A2 weren't asked, the returning way).
class VerifiedNew extends VerifyOutcome {
  const VerifiedNew(this.next);

  final SignUpStepId next;
}

/// An existing account: the typed name and date are discarded.
class VerifiedExisting extends VerifyOutcome {
  const VerifiedExisting({
    required this.firstName,
    required this.needsConsent,
    required this.userId,
    required this.gateOwed,
    required this.held,
    this.path,
  });

  final String userId;

  /// Something besides the new terms is still missing: the gate asks for it.
  final bool gateOwed;
  final bool held;

  /// The account's own path; in memory only (D20).
  final AppPath? path;

  final String? firstName;

  /// EULA older than v2: A5c first.
  final bool needsConsent;
}

/// The code was accepted but the account couldn't be read: try again.
class VerifiedUnresolved extends VerifyOutcome {
  const VerifiedUnresolved();
}

/// A number with no account, on a phone under X1's block (final review
/// M-1): signed out and the draft gone; X1. The block closes creating an
/// account, never signing in to one, and isn't restarted by this.
class VerifiedBlocked extends VerifyOutcome {
  const VerifiedBlocked();
}

/// W6a (§3.5): the hook refused the code sign-in: the number's account has
/// had no activity for 180 days. DM1; nothing about that account is known
/// here but the challenge, held in memory by the coordinator.
class VerifiedDormant extends VerifyOutcome {
  const VerifiedDormant();
}

/// W6a (§3.15): the hook refused the code sign-in for a held account. H1;
/// the draft is gone, and for an age hold ([age]) the phone is blocked
/// (W3 carry C-2).
class VerifiedHeld extends VerifyOutcome {
  const VerifiedHeld({required this.age});

  final bool age;
}

class VerifyFailed extends VerifyOutcome {
  const VerifyFailed(this.failure);

  final OtpVerifyFailure failure;
}

enum CompleteOutcome {
  /// The account exists.
  done,

  /// Offline: queued as PendingSignUp, the flow carries on (§3.14).
  queued,

  /// `signup:not_eligible`: signed out, draft gone, device blocked. X1.
  notEligible,

  /// `signup:phone_required`.
  phoneRequired,

  /// Anything else the server refused.
  failed,

  /// The session ended while A5 was showing (review B5 M-7): the code and
  /// the account are dropped, A1–A3 kept, and the flow goes back to A3.
  signedOut,
}

/// DM1's "I'm new to Attune" (W6a, §3.5).
enum FreshStartOutcome {
  /// The old account is parked: DM2.
  done,

  /// The challenge can't be used any more: A3, the number open again.
  expired,

  /// Too many tries from this network.
  tryLater,

  /// Offline or the server: DM1 again, with "Try again".
  failed,

  /// This phone is under X1's block (creating an account is closed):
  /// X1, and start-fresh-account is never called (no park).
  blocked,
}

/// No fresh starts (tests that never reach DM1).
class _NoFreshStart implements FreshStartGateway {
  const _NoFreshStart();

  @override
  Future<FreshStartResult> start(String nonce) async =>
      FreshStartResult.unavailable;
}

/// The sign-up's decisions, apart from any widget (Spec 1 §3.3, §3.4,
/// §3.6, §5.5). Every step writes the draft, so closing the app resumes.
class SignUpCoordinator {
  SignUpCoordinator({
    required SignUpDraftStore drafts,
    required CodeSender sender,
    required SignUpAuth auth,
    required AccountService accounts,
    required AgeGateStore ageGate,
    required OnboardingStore Function(String userId) onboardingStoreFor,
    required MetricCounter metrics,
    required DateTime Function() now,
    Duration timeout = callTimeout,
    FreshStartGateway freshStart = const _NoFreshStart(),
  }) : _drafts = drafts,
       _freshStart = freshStart,
       _sender = sender,
       _auth = auth,
       _accounts = accounts,
       _ageGate = ageGate,
       _onboardingStoreFor = onboardingStoreFor,
       _metrics = metrics,
       _now = now,
       _timeout = timeout;

  /// The longest a send or a check may take before A3/A4 say it couldn't
  /// run (review B4 M-1): a backstop above the Auth calls' own 30 s, so a
  /// call that never answers can't hold the person on a busy step.
  static const callTimeout = Duration(seconds: 45);

  /// How long the app may be in the background before A1/A2 that no code
  /// was sent for are dropped (review B5 fix round 5).
  static const unboundAwayLimit = Duration(minutes: 5);

  final SignUpDraftStore _drafts;
  final CodeSender _sender;
  final SignUpAuth _auth;
  final AccountService _accounts;
  final AgeGateStore _ageGate;
  final OnboardingStore Function(String userId) _onboardingStoreFor;
  final MetricCounter _metrics;
  final DateTime Function() _now;
  final Duration _timeout;
  final FreshStartGateway _freshStart;

  /// DM1's challenge (W6a): in memory only, never written to the phone,
  /// gone with the flow.
  String? _dormantNonce;

  late SignUpDraft _draft;

  SignUpDraft get draft => _draft;

  /// The number A3 opens with: the draft's, or the one "Wrong number?
  /// Change it" took off it, so a typo is fixed rather than retyped.
  String? get phoneForA3 => _draft.phoneE164 ?? _setAside?.phoneE164;

  /// The draft names a verified account the server hasn't been asked about
  /// yet (review B5 I-1, I-2): the flow opens on the account check and
  /// asks ([resolveVerified]) before anything else.
  bool get needsAccountCheck =>
      _draft.verifiedUserId != null && !_draft.accountChecked;

  /// The draft is gone for good (an existing account, review B5 M-1; the
  /// account made; the under-18 stop): nothing writes it again.
  bool _discarded = false;

  /// A1/A2 that "Change it" took off the draft, with the number they were
  /// given for (review B5 I-8). Nothing shows them; they come back only
  /// when A3 sends that same number again, and any other number ends
  /// them. Held by this flow only, never written to the phone. The
  /// Welcome path goes with them (fix round M-5).
  ({String phoneE164, String? name, DateTime? birthDate, AppPath? path})?
  _setAside;

  /// When the app went to the background, while it is there (fix round 5).
  DateTime? _awaySince;

  /// Bumped when unbound A1/A2 are dropped, so a send still in flight from
  /// before can't put the draft it started from back (fix round 5).
  int _epoch = 0;

  /// A check timed out; the session it started from tells whether it
  /// signed in after all (review B5 M-6).
  bool _checkLost = false;
  String? _sessionBeforeLostCheck;

  DateTime get todayUtc {
    final now = _now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// The app went to the background (review B5 fix round 5).
  void wentToBackground() => _awaySince ??= _now();

  /// The app is back. After more than [unboundAwayLimit] away, A1/A2 that
  /// no code was sent for are dropped, from the draft and from "Change
  /// it"'s set-aside alike (they were never on the phone), whoever is
  /// holding it now. Returns where the flow starts again, empty: A1, or
  /// A3 (N1 for an adopted account) on the returning way; null when
  /// nothing changed (a short absence, or a code sent: A4 reads the SMS).
  SignUpStepId? cameBack() {
    final since = _awaySince;
    _awaySince = null;
    if (since == null || _discarded || _draft.lastSentAt != null) return null;
    final away = _now().difference(since);
    // A clock set back while away counts as long: the safe side.
    if (!away.isNegative && away <= unboundAwayLimit) return null;
    _epoch++;
    _setAside = null;
    // The Welcome path goes with A1/A2 (fix round M-5): A6 asks it later.
    _draft = _draft.keepable ?? SignUpDraft.start(_draft.entry, now: _now());
    unawaited(_save());
    if (_draft.verifiedUserId != null) return _afterNoAccount;
    return _draft.entry == SignUpEntry.returning
        ? SignUpStepId.phone
        : SignUpStepId.name;
  }

  /// Loads or starts the draft and says where the flow opens. [path]: the
  /// one just chosen on Welcome (owner 2026-11-26). It is kept only on a
  /// new account's draft: without one, a draft resumed as a new account
  /// keeps its own; the returning way and invites never carry one.
  SignUpStepId start(SignUpEntry entry, {AppPath? path}) {
    final step = _open(entry);
    final chosen =
        _draft.entry == SignUpEntry.newAccount ? path ?? _draft.path : null;
    if (chosen != _draft.path) {
      _draft = _draft.withPath(chosen);
      unawaited(_save());
    }
    return step;
  }

  SignUpStepId _open(SignUpEntry entry) {
    final existing = _drafts.read();
    final userId = _auth.currentUserId;
    if (existing != null &&
        userId != null &&
        existing.verifiedUserId == userId) {
      _draft = existing;
      // Review B5 I-2: a check that failed before the app closed is asked
      // again; only a "no account" answer resumes at A5 (or N1). Under X1's
      // block it is asked again too, and ends at X1 (final review M-1).
      if (!existing.accountChecked) return SignUpStepId.code;
      if (!_ageGate.isBlocked) return _afterNoAccount;
      _draft = existing.copyWith(accountChecked: false);
      return SignUpStepId.code;
    }
    if (existing != null && userId == null && existing.awaitingCode) {
      _draft = existing;
      return SignUpStepId.code;
    }
    if (existing != null && userId == null && existing.verifiedUserId != null) {
      // Ruling C4, as amended by fix round 5: verified for an account that
      // isn't signed in now (signed out, or W1's purge ended the session),
      // so its code and account can't finish. A3 opens on its number with
      // A1/A2 set aside for it (only that number brings them back, I-8);
      // nothing of them is shown, nor left on the phone.
      _draft = existing.copyWith(entry: entry);
      _setNumberOpen();
      unawaited(_save());
      return SignUpStepId.phone;
    }
    // Ruling C4: a draft verified for an account that isn't the session's
    // drops the code and that account; the adoption below decides what of
    // A1/A2 stays.
    final base =
        existing != null &&
                existing.verifiedUserId != null &&
                existing.verifiedUserId != userId
            ? existing.withoutCode()
            : existing;
    final fresh = base ?? SignUpDraft.start(entry, now: _now());
    if (existing == null) {
      _metrics.bump(ClientMetricKey.signupStarted);
    }
    if (userId != null) {
      // Review B5 I-1: already signed in (sign-in is by code only, so the
      // number is proven) and the draft doesn't name this account. No
      // second code: the account is adopted and checked first. Saved, so
      // the router holds /home and /onboarding until it is. A1–A2 stay
      // only when they were typed for this very number (review B5 I-6).
      // The draft takes the session's number (none when it isn't known),
      // through the one number setter (review B5 I-8).
      final sessionPhone = _auth.currentPhone;
      final ownNumber = sessionPhone != null && fresh.phoneE164 == sessionPhone;
      _draft = (ownNumber ? fresh.withoutCode() : fresh.withoutNameAndDate())
          .withNumber(sessionPhone)
          .copyWith(entry: entry, verifiedUserId: userId);
      unawaited(_save());
      return SignUpStepId.code;
    }
    // Review B5 I-6: the returning way never shows A1/A2 before A4, so a
    // name and date left by an earlier attempt (no code on its way, not
    // this session's) are not carried to A5; N1 leads to A1 and A2.
    _draft = (entry == SignUpEntry.returning
            ? fresh.withoutNameAndDate()
            : fresh)
        .copyWith(entry: entry);
    unawaited(_save());
    return entry == SignUpEntry.returning
        ? SignUpStepId.phone
        : SignUpStepId.name;
  }

  /// A verified number with no account: A5 once A1/A2 are done, else A1;
  /// N1 when the person came the returning way (§3.4).
  SignUpStepId get _afterNoAccount =>
      _hasNameAndDate
          ? SignUpStepId.consent
          : _draft.entry == SignUpEntry.returning
          ? SignUpStepId.noAccount
          : SignUpStepId.name;

  bool get _hasNameAndDate => _draft.name != null && _draft.birthDate != null;

  /// After A2: A5 when the code was already verified (N1's "Create an
  /// account"), otherwise A3.
  SignUpStepId get afterBirthDate =>
      _draft.verifiedUserId != null ? SignUpStepId.consent : SignUpStepId.phone;

  Future<void> saveName(String name) async {
    _draft = _draft.copyWith(name: name);
    _metrics.bump(ClientMetricKey.signupStepName);
    await _save();
  }

  /// G1's year, for A2's pre-fill.
  Future<int?> guestBirthYear() => _ageGate.guestBirthYear();

  /// False: under 18 on today's UTC date, or the platform's age signal
  /// ([signal], W6b) says minor or supervised (the stricter wins). Nothing
  /// was sent anywhere; the draft is deleted and the phone blocked for 30
  /// days (§3.6).
  Future<bool> saveBirthDate(DateTime birthDate, {AgeSignal? signal}) async {
    if (ageOn(birthDate, todayUtc) < 18 || (signal?.stopsSignUp ?? false)) {
      // Play Age Signals' terms (no analytics use): only a stop the typed
      // date made is counted, never one the signal made.
      if (ageOn(birthDate, todayUtc) < 18) {
        _metrics.bump(ClientMetricKey.signupAgeStop);
      }
      await _stopUnderAge();
      return false;
    }
    _draft = _draft.copyWith(birthDate: birthDate);
    _metrics.bump(ClientMetricKey.signupStepDob);
    await _save();
    return true;
  }

  /// W6b (§3.3 A2): the platform says minor or supervised before any date
  /// was typed: X1, exactly as an under-18 date stops it, but never counted
  /// (Play Age Signals' terms: no analytics use of the signal).
  Future<void> stopForAgeSignal() async {
    await _stopUnderAge();
  }

  /// A3's send, or A4's resend when [phoneE164] is null. Null on success.
  Future<OtpSendFailure?> sendCode({
    String? phoneE164,
    String? countryIso,
    String channel = 'sms',
  }) async {
    final epoch = _epoch;
    var draft = _draft;
    if (phoneE164 != null && phoneE164 != draft.phoneE164) {
      // Review B5 I-8, the root rule: another number takes nothing given
      // for the one before (withNumber), so A1/A2 are asked again after
      // the code. Only those "Change it" set aside for this very number
      // come back with it, and only when nothing was typed since: A1 or A2
      // typed after the number was opened may be someone else's, so both
      // are asked again after the code (batch 5 re-review 4 m-1).
      draft = draft.withoutCode().withNumber(phoneE164, countryIso: countryIso);
      final setAside = _setAside;
      if (setAside != null && setAside.phoneE164 == phoneE164) {
        draft =
            draft.name == null && draft.birthDate == null
                ? draft
                    .copyWith(
                      name: setAside.name,
                      birthDate: setAside.birthDate,
                    )
                    .withPath(setAside.path)
                : draft.withoutNameAndDate();
      }
    }
    final phone = draft.phoneE164;
    if (phone == null) {
      return const OtpSendFailure(OtpSendFailureKind.unavailable);
    }
    try {
      await _sender
          .send(
            phoneE164: phone,
            channel: channel,
            deviceNonce: draft.deviceNonce,
          )
          .timeout(_timeout);
    } catch (error) {
      return classifyOtpSendError(error);
    }
    // Fix round 5: A1/A2 were dropped while this send was out (a long
    // background); the draft it started from is not put back.
    if (epoch != _epoch) {
      return const OtpSendFailure(OtpSendFailureKind.unavailable);
    }
    if (draft.sendCount == 0) _metrics.bump(ClientMetricKey.signupStepPhone);
    draft = draft.copyWith(
      channel: channel,
      lastSentAt: _now(),
      sendCount: draft.sendCount + 1,
    );
    _draft = draft;
    _setAside = null;
    _checkLost = false;
    await _save();
    return null;
  }

  /// A4: verifies, then asks the server which account this number is.
  Future<VerifyOutcome> verify(String code) async {
    final phone = _draft.phoneE164;
    if (phone == null) return const VerifyFailed(OtpVerifyFailure.unavailable);
    String? userId;
    // Review B5 M-6: the check that timed out signed in after all, and its
    // code is spent: use that session.
    final current = _auth.currentUserId;
    if (_checkLost && current != null && current != _sessionBeforeLostCheck) {
      userId = current;
    } else {
      final before = current;
      try {
        userId = await _auth
            .verify(phoneE164: phone, code: code)
            .timeout(_timeout);
      } catch (error) {
        final after = _auth.currentUserId;
        if (error is TimeoutException && after != null && after != before) {
          userId = after;
        } else {
          if (error is TimeoutException) {
            _checkLost = true;
            _sessionBeforeLostCheck = before;
          }
          // W6a: the hook's refusals come back as a 403, which would read
          // as a wrong code; they are DM1 and H1, before anything else.
          final refusal = HookRefusal.of(error);
          if (refusal != null) return _refused(refusal);
          return VerifyFailed(
            classifyOtpVerifyError(
              error,
              lastSentAt: _draft.lastSentAt,
              now: _now(),
            ),
          );
        }
      }
    }
    _checkLost = false;
    if (userId == null) {
      return const VerifyFailed(OtpVerifyFailure.unavailable);
    }
    _draft = _draft.copyWith(verifiedUserId: userId);
    await _save();
    return resolveVerified();
  }

  /// W6a: DM1 keeps the challenge for "I'm new to Attune"; H1 drops the
  /// draft (nobody signs in with it) and, for an age hold, blocks this
  /// phone first, in X1's order (W3 carry C-2, ruling N-2): block, delete
  /// the draft, then end any session left on the phone. Each step is
  /// best-effort and never skips the next, and H1 shows whatever fails.
  /// The keystore copy of the block waits at most [heldBlockBound] (the
  /// prefs copy, written first, already holds it), as the gate's H1 does.
  Future<VerifyOutcome> _refused(HookRefusal refusal) async {
    switch (refusal) {
      case AccountDormant(:final nonce):
        _dormantNonce = nonce;
        return const VerifiedDormant();
      case AccountUnderReview(:final age):
        _discarded = true;
        if (age) {
          await _ageGate.block().timeout(heldBlockBound, onTimeout: () {});
        }
        try {
          await _drafts.clear();
        } catch (error) {
          debugPrint('[sign-up] draft not deleted at H1: ${error.runtimeType}');
        }
        if (_auth.currentUserId != null) {
          try {
            await _auth.signOut();
          } catch (error) {
            debugPrint('[sign-up] sign-out failed at H1: ${error.runtimeType}');
          }
        }
        return VerifiedHeld(age: age);
    }
  }

  /// The longest the sign-in H1 waits on the keystore (as the gate, 1 s).
  static const heldBlockBound = Duration(seconds: 1);

  /// DM1's neutral exit (system back; fix round 1, ruling I-2): the
  /// challenge and the draft go, from the phone too; nothing is parked.
  Future<void> leaveDormant() async {
    _dormantNonce = null;
    _setAside = null;
    _discarded = true;
    try {
      await _drafts.clear();
    } catch (error) {
      debugPrint('[sign-up] draft not deleted at DM1: ${error.runtimeType}');
    }
  }

  /// DM1's "I'm new to Attune" (§3.5): start-fresh-account parks the old
  /// account; then DM2 sends a new code to the same number, which makes a
  /// new account. A1/A2 already typed stay for it, and the way in becomes
  /// a new account (no N1 after DM1).
  Future<FreshStartOutcome> startFresh() async {
    // Fix round 1 (ruling): a blocked phone can't create the new account,
    // so the old one is never parked for it: X1, no call.
    if (_ageGate.isBlocked) {
      _dormantNonce = null;
      await _stopUnderAge(blockInForce: true);
      return FreshStartOutcome.blocked;
    }
    final nonce = _dormantNonce;
    if (nonce == null) return FreshStartOutcome.expired;
    FreshStartResult result;
    try {
      result = await _freshStart.start(nonce).timeout(_timeout);
    } catch (_) {
      result = FreshStartResult.unavailable;
    }
    switch (result) {
      case FreshStartResult.done:
        _dormantNonce = null;
        _draft = _draft.withoutCode().copyWith(entry: SignUpEntry.newAccount);
        await _save();
        return FreshStartOutcome.done;
      case FreshStartResult.invalid:
        _dormantNonce = null;
        _setNumberOpen();
        await _save();
        return FreshStartOutcome.expired;
      case FreshStartResult.tryLater:
        return FreshStartOutcome.tryLater;
      case FreshStartResult.unavailable:
        return FreshStartOutcome.failed;
    }
  }

  /// The account behind the verified number (also the hold's "Try
  /// again"). Only for the account the draft was verified or adopted for
  /// (fix round 4): a session the draft never named is not asked about,
  /// so the draft's A1/A2 are never bound to it here.
  Future<VerifyOutcome> resolveVerified() async {
    final userId = _draft.verifiedUserId;
    if (userId == null) return const VerifyFailed(OtpVerifyFailure.unavailable);
    final HomeState state;
    try {
      state = await _accounts.homeState();
    } catch (_) {
      return const VerifiedUnresolved();
    }
    // Owner 2026-12-15: a row left by a sign-up that never finished (no
    // date of birth yet) is not an account to welcome back. The name and
    // date just typed for this number finish it, as for a new one, so the
    // gate never asks them a second time. complete_sign_up keeps a real
    // stored name and writes the date once.
    final halfMade =
        state.hasAccount &&
        !state.hold &&
        state.needs.contains(HomeNeed.birthDate) &&
        _draft.entry != SignUpEntry.returning &&
        _draft.name != null &&
        _draft.birthDate != null;
    if (!state.hasAccount || halfMade) {
      // Final review M-1: under X1's block a number with no account creates
      // none (no N1, no A1/A2): X1, as at A2, with the block as it is.
      if (_ageGate.isBlocked) {
        await _stopUnderAge(blockInForce: true);
        return const VerifiedBlocked();
      }
      // Review B5 I-2: only this answer lets a reopen resume at A5 or N1.
      _draft = _draft.copyWith(verifiedUserId: userId, accountChecked: true);
      await _save();
      return VerifiedNew(_afterNoAccount);
    }
    // An existing account: what was typed here is discarded (§3.3 A4).
    _discarded = true;
    await _drafts.clear();
    // Ruling C8: the stored name as the server reads it (W1's
    // normalize_display_name), never a legacy row's raw characters.
    final clean = normalizeDisplayName(
      await _accounts.storedDisplayName(userId) ?? '',
    );
    final firstName = _firstName(clean);
    // A phone number stored as a name is never kept as the name either.
    if (clean.isNotEmpty && firstName != null) {
      await _onboardingStoreFor(userId).rememberDisplayName(clean);
    }
    return VerifiedExisting(
      firstName: firstName,
      needsConsent: state.needs.contains(HomeNeed.consent),
      userId: userId,
      gateOwed: state.needs.any((need) => need != HomeNeed.consent),
      held: state.hold,
      path: state.path,
    );
  }

  /// A5: the account, or the call queued when offline.
  Future<CompleteOutcome> complete() async {
    final userId = _auth.currentUserId;
    final name = _draft.name;
    final birthDate = _draft.birthDate;
    if (userId == null || _draft.verifiedUserId != userId) {
      // Review B5 M-7 (as C4): back to A3 for a new code. Also when the
      // session isn't the account this draft was verified for (fix round
      // 3): A5 completes only for that one. A3 opens on the number, and
      // A1/A2 are set aside for it as by "Change it" (I-8).
      await _openNumber();
      return CompleteOutcome.signedOut;
    }
    if (name == null || birthDate == null) {
      return CompleteOutcome.failed;
    }
    var outcome = CompleteOutcome.done;
    try {
      await _accounts.completeSignUp(displayName: name, birthDate: birthDate);
    } on SignUpRefused catch (refused) {
      switch (refused.reason) {
        case SignUpRefusal.notEligible:
          await _stopUnderAge();
          return CompleteOutcome.notEligible;
        case SignUpRefusal.phoneRequired:
          return CompleteOutcome.phoneRequired;
        case SignUpRefusal.invalid:
          return CompleteOutcome.failed;
      }
    } on AccountOffline {
      await _onboardingStoreFor(userId).savePendingSignUp(
        PendingSignUp(displayName: name, birthDate: birthDate),
      );
      outcome = CompleteOutcome.queued;
    }
    await _onboardingStoreFor(userId).rememberDisplayName(name);
    await _ageGate.clearGuestBirthYear();
    _discarded = true;
    await _drafts.clear();
    return outcome;
  }

  /// The path chosen on Welcome, kept for the replay when the account or
  /// set_my_path couldn't be reached (§3.14, as A6 queues it). Never
  /// Dating (D20): the gate asks A6 for it after sign-up instead.
  Future<void> queuePath(String userId, AppPath path) async {
    if (path == AppPath.dating) return;
    await _onboardingStoreFor(userId).savePendingPath(path);
  }

  /// A5c: EULA v2 for an existing account. Throws AccountOffline.
  Future<void> acceptUpdatedTerms() => _accounts.acceptUpdatedTerms();

  /// A5's "Not now" (and the hold's): signed out, nothing written. P-18
  /// as amended by fix round 5: nothing is kept, since no code is left
  /// sent for the number; A1–A3 go, from the phone too.
  Future<void> notNow() async {
    await _auth.signOut();
    // A5c's existing account: the typed draft was discarded; keep it so.
    if (_discarded) return;
    _setAside = null;
    _draft = _draft.withoutNameAndDate().withNumber(null);
    await _save();
  }

  /// N1's "Use a different number": signed out, back to A3. The number
  /// is forgotten, and A1/A2 with it (I-8).
  Future<void> useDifferentNumber() async {
    await _auth.signOut();
    _setAside = null;
    _draft = _draft.withoutCode(keepPhone: false);
    await _save();
  }

  /// A4's "Wrong number? Change it": back to A3, the ladder restarts.
  Future<void> changeNumber() => _openNumber();

  /// Back to A3 from a later step with the number open again ("Change
  /// it", or A5's session gone), review B5 I-8. A1/A2 come off the draft,
  /// on the phone too, so Back to A1/A2 or a reopened flow never shows
  /// them to whoever holds the phone now; only the same number brings
  /// them back ([sendCode]).
  Future<void> _openNumber() async {
    _setNumberOpen();
    await _save();
  }

  void _setNumberOpen() {
    final phone = _draft.phoneE164;
    _setAside =
        phone == null
            ? null
            : (
              phoneE164: phone,
              name: _draft.name,
              birthDate: _draft.birthDate,
              path: _draft.path,
            );
    _draft = _draft.withoutNameAndDate().withNumber(null);
  }

  /// X1 (§3.6), at A2 and on the server's refusal alike, in the order
  /// that can't lose the block (review B5 I-3, I-4): block, delete the
  /// draft, then end a verified session. Each step is best-effort and
  /// never skips the next, and X1 shows whatever fails. [blockInForce]
  /// (final review M-1): the block is already on, and is kept as it is.
  Future<void> _stopUnderAge({bool blockInForce = false}) async {
    _discarded = true;
    if (!blockInForce) await _ageGate.block();
    try {
      await _drafts.clear();
    } catch (error) {
      debugPrint('[sign-up] draft not deleted at X1: ${error.runtimeType}');
    }
    if (_auth.currentUserId != null) {
      try {
        await _auth.signOut();
      } catch (error) {
        debugPrint('[sign-up] sign-out failed at X1: ${error.runtimeType}');
      }
    }
  }

  /// Writes what may be kept of the draft ([SignUpDraft.keepable]); never
  /// once it is gone for good.
  Future<void> _save() async {
    if (_discarded) return;
    await _drafts.write(_draft);
  }

  /// A first name, never a phone number stored as a name.
  static String? _firstName(String? stored) => firstNameOf(stored);
}
