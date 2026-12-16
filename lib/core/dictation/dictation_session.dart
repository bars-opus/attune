// Dictation (speech to text in place): the one app-wide session. It feeds
// field taps, platform events and timers into the pure machine
// (dictation_machine.dart) and runs the effects it returns (plan
// docs/superpowers/plans/2026-12-03-dictation.md, Task 6).
//
// One dictating field app-wide; starting another stops the first and keeps
// its words. A chat voice message and dictation never hold the microphone
// together (MicrophoneClaim). Nothing heard is stored, logged or sent: the
// words go only to the field being dictated into.
import 'dart:async';
import 'dart:ui';

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:attune/core/dictation/dictation_locale.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a target holds for the session it is in. Calls from a handle whose
/// session has ended do nothing.
abstract interface class DictationSessionHandle {
  /// The resolved recogniser locale's language (the app's language until
  /// the locale is resolved).
  String get languageCode;

  /// Stop and keep the words heard so far.
  void keepWords(DictationStopReason reason);

  /// The field is going away: stop without touching it.
  void gone();
}

/// A field that can be dictated into (a plain text field or a Quill block).
abstract interface class DictationTarget {
  /// Unique among live targets.
  String get dictationId;
  void dictationBegin(DictationSessionHandle handle);
  void dictationShowPartial(String words);
  DictationInsertion dictationCommit(String words, {required bool interrupted});
  void dictationDiscard();
  Future<void> dictationEnsureFocus();
}

@immutable
class DictationUiState {
  const DictationUiState({
    required this.machine,
    this.message,
    this.messageTargetId,
    this.messageSerial = 0,
  });

  final DictationState machine;

  /// The latest calm message, for the mic of [messageTargetId]. A new
  /// message bumps [messageSerial].
  final DictationMessage? message;
  final String? messageTargetId;
  final int messageSerial;

  DictationUiState _withMachine(DictationState m) => DictationUiState(
    machine: m,
    message: message,
    messageTargetId: messageTargetId,
    messageSerial: messageSerial,
  );

  DictationUiState _withMessage(String targetId, DictationMessage m) =>
      DictationUiState(
        machine: machine,
        message: m,
        messageTargetId: targetId,
        messageSerial: messageSerial + 1,
      );
}

class DictationSessionController extends Notifier<DictationUiState> {
  DictationSessionController({
    @visibleForTesting
    this.allowPlatformFallback = kDictationAllowPlatformFallback,
  });

  /// Decision 4: listen once more with the phone's own recogniser when it
  /// can't recognise this language on the device.
  final bool allowPlatformFallback;

  final ValueNotifier<double> _level = ValueNotifier<double>(0);
  final Map<String, DictationTarget> _targets = {};
  final List<DictationEvent> _queue = [];
  bool _dispatching = false;

  /// Review I1: each listen of a session is an attempt; work that awaited
  /// checks its attempt is still the latest.
  int _attempt = 0;

  /// The latest attempt asked for on-device recognition.
  bool _attemptOnDevice = false;

  /// The latest attempt has heard words.
  bool _attemptHeard = false;

  /// This session has used its one platform retry (review I1/I4) and its
  /// one other-locale retry (review I3).
  bool _retriedOffDevice = false;
  bool _retriedLocale = false;

  /// This session already had its one quiet retry after a passing hiccup.
  bool _retriedHiccup = false;

  StreamSubscription<DictationServiceEvent>? _serviceSub;
  AppLifecycleListener? _lifecycle;
  Timer? _startTimer;
  Timer? _finaliseTimer;

  /// The session whose listen ran last and wasn't cancelled: platform
  /// events are tagged with it (and dropped when there is none).
  int? _listenSession;
  String? _localeId;
  Future<bool> Function()? _explain;
  Future<void>? _pendingCancel;

  /// A field disposed after the app's ProviderScope still tells its handle.
  bool _disposed = false;

  /// The live level (0..1) of the current session.
  ValueListenable<double> get level => _level;

  @override
  DictationUiState build() {
    _claim = ref.read(microphoneClaimProvider);
    _service = ref.read(dictationServiceProvider);
    _serviceSub = _service.events.listen(_onServiceEvent);
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    ref.onDispose(_dispose);
    return const DictationUiState(machine: DictationState.idle);
  }

  void _dispose() {
    _disposed = true;
    _startTimer?.cancel();
    _finaliseTimer?.cancel();
    unawaited(_serviceSub?.cancel());
    _lifecycle?.dispose();
    if (state.machine.phase != DictationPhase.idle) {
      unawaited(_cancelService());
      _claim.release(MicrophoneUse.dictation);
    }
    _level.dispose();
  }

  // Read once in build(): ref can't be read while disposing.
  late MicrophoneClaim _claim;
  late DictationService _service;

  /// The mic was tapped: start here, or stop if this field is listening (a
  /// tap while getting ready is a double tap and does nothing). [explain]
  /// shows the calm first-use explanation; false means "Not now". Completes
  /// when getting ready has finished (or at once when nothing starts).
  Future<void> toggle(
    DictationTarget target, {
    required Future<bool> Function() explain,
  }) {
    _targets[target.dictationId] = target;
    _explain = explain;
    final before = state.machine.session;
    _prepareDone = null;
    _dispatch(StartTapped(target.dictationId));
    if (state.machine.session != before) return _prepareDone ?? Future.value();
    return Future.value();
  }

  Future<void>? _prepareDone;

  /// Stop [target]'s session and keep the words heard so far.
  void keepWords(DictationTarget target, DictationStopReason reason) =>
      _dispatch(KeepWords(target.dictationId, reason));

  /// [target] is going away: stop without touching it.
  void targetGone(DictationTarget target) {
    _dispatch(TargetGone(target.dictationId));
    if (state.machine.targetId != target.dictationId) {
      _targets.remove(target.dictationId);
    }
  }

  // ─── Dispatch ──────────────────────────────────────────────────────────

  void _dispatch(DictationEvent event) {
    _queue.add(event);
    if (_dispatching) return; // a target called back while effects ran
    _dispatching = true;
    try {
      while (_queue.isNotEmpty) {
        _step(_queue.removeAt(0));
      }
    } finally {
      _dispatching = false;
    }
  }

  void _step(DictationEvent event) {
    final before = state.machine;
    final r = DictationMachine.reduce(before, event);
    if (r.effects.isEmpty && r.state == before) return;
    state = state._withMachine(r.state);
    // Review minor 8: no stop haptic when the session is torn down rather
    // than stopped by the person (a field disposed, as in Quick Exit's
    // route replacement; the route left; the app hidden).
    final quiet =
        event is TargetGone ||
        (event is KeepWords &&
            (event.reason == DictationStopReason.routeLeft ||
                event.reason == DictationStopReason.appHidden));
    for (final effect in r.effects) {
      _run(effect, quiet: quiet);
    }
    final after = r.state;
    if (after.phase != DictationPhase.preparing ||
        after.session != before.session) {
      _startTimer?.cancel();
      _startTimer = null;
    }
    if (after.phase != DictationPhase.finalising) {
      _finaliseTimer?.cancel();
      _finaliseTimer = null;
    }
    // A platform error that ended the session without a cancel (no match
    // after words) still leaves the recogniser off.
    if (event is Failed &&
        after.phase == DictationPhase.idle &&
        !r.effects.any((e) => e is CancelListening)) {
      _pendingCancel = _cancelService();
    }
    if (after.phase == DictationPhase.idle) {
      _listenSession = null;
      _level.value = 0;
      _targets.removeWhere((id, _) => id != after.targetId);
    }
  }

  void _run(DictationEffect effect, {bool quiet = false}) {
    switch (effect) {
      case Begin(:final targetId):
        final target = _targets[targetId];
        _localeId = null;
        _level.value = 0;
        target?.dictationBegin(_Handle(this, target, state.machine.session));
      case Prepare(:final session, :final targetId):
        _prepareDone = _prepare(session, targetId);
      case Listen(:final session):
        unawaited(_listen(session));
      case EnsureFocus(:final targetId):
        final target = _targets[targetId];
        if (target != null) unawaited(target.dictationEnsureFocus());
      case ArmStartTimer(:final session):
        _startTimer?.cancel();
        _startTimer = Timer(
          kDictationStartTimeout,
          () => _dispatch(StartTimedOut(session)),
        );
      case ArmFinaliseTimer(:final session):
        _finaliseTimer?.cancel();
        _finaliseTimer = Timer(
          kDictationFinaliseWatchdog,
          () => _dispatch(FinaliseTimedOut(session)),
        );
      case StopListening():
        unawaited(_service.stop());
      case CancelListening():
        _listenSession = null;
        _pendingCancel = _cancelService();
      case ShowPartial(:final targetId, :final words):
        _targets[targetId]?.dictationShowPartial(words);
      case Commit(:final targetId, :final words, :final interrupted):
        final result = _targets[targetId]?.dictationCommit(
          words,
          interrupted: interrupted,
        );
        if (result != null && result.truncated) {
          state = state._withMessage(targetId, DictationMessage.full);
        }
      case Discard(:final targetId):
        _targets[targetId]?.dictationDiscard();
      case Feedback():
        if (!quiet) ref.read(hapticsProvider).light();
      case Message(:final targetId, :final message):
        state = state._withMessage(targetId, message);
      case ReleaseMic():
        _claim.release(MicrophoneUse.dictation);
    }
  }

  Future<void> _cancelService() async {
    try {
      await _service.cancel();
    } catch (_) {
      // Already stopped.
    }
  }

  // ─── Effects that wait ────────────────────────────────────────────────

  bool _preparing(int s) =>
      state.machine.session == s &&
      state.machine.phase == DictationPhase.preparing;

  Future<void> _markUnavailable() async {
    await ref.read(dictationDeviceStoreProvider).markUnavailable();
    ref.invalidate(dictationMicShownProvider);
  }

  /// Permission, the microphone, the recogniser and the locale; answers
  /// with one `Prepared(s, …)` (or `Failed(s, …)` when the platform call
  /// itself fails). Does nothing more once the session has moved on.
  Future<void> _prepare(int s, String targetId) async {
    final explain = _explain;
    final permissions = ref.read(dictationPermissionsProvider);
    void answer(DictationPrepareOutcome o) {
      if (_preparing(s)) _dispatch(Prepared(s, o));
    }

    try {
      var permission = await permissions.status();
      if (!_preparing(s)) return;
      if (permission == DictationPermission.askable) {
        final ok = explain == null ? false : await explain();
        if (!_preparing(s)) return;
        if (!ok) return answer(DictationPrepareOutcome.declined);
        permission = await permissions.request();
        if (!_preparing(s)) return;
      }
      switch (permission) {
        case DictationPermission.granted:
          break;
        case DictationPermission.askable:
          return answer(DictationPrepareOutcome.needsPermission);
        case DictationPermission.blocked:
          return answer(DictationPrepareOutcome.needsSettings);
        case DictationPermission.restricted:
          await _markUnavailable();
          return answer(DictationPrepareOutcome.unavailable);
      }
      final claimed = _claim.tryClaimForDictation(
        () => _yieldToVoiceMessage(s, targetId),
      );
      if (!claimed) return answer(DictationPrepareOutcome.voiceMessageBusy);
      final ok = await _service.initialize();
      if (!_preparing(s)) return;
      if (!ok) {
        await _markUnavailable();
        return answer(DictationPrepareOutcome.unavailable);
      }
      final localeId = await _resolveLocale();
      if (!_preparing(s)) return;
      _localeId = localeId;
      answer(DictationPrepareOutcome.ready);
    } on DictationStartException catch (e) {
      if (_preparing(s)) _dispatch(Failed(s, e.kind));
    } catch (_) {
      if (_preparing(s)) _dispatch(Failed(s, DictationErrorKind.unknown));
    }
  }

  /// The recogniser locale for the app's language, never one this phone
  /// was found to have no recogniser for (review I3).
  Future<String?> _resolveLocale() async {
    final ids = await _service.localeIds();
    final system = await _service.systemLocaleId();
    return resolveDictationLocale(
      appLanguage: ref.read(dictationLanguageCodeProvider),
      deviceLocale: PlatformDispatcher.instance.locale,
      available: ids,
      systemLocaleId: system,
      exclude: ref
          .read(dictationDeviceStoreProvider)
          .lacking(DictationLocaleGap.recogniser),
    );
  }

  /// A voice message is starting: keep this session's words, then wait for
  /// the recogniser to be cancelled before recording begins.
  Future<void> _yieldToVoiceMessage(int s, String targetId) async {
    if (state.machine.session == s && state.machine.targetId == targetId) {
      _dispatch(KeepWords(targetId, DictationStopReason.voiceMessage));
    }
    await (_pendingCancel ?? Future<void>.value());
  }

  bool _listenLive(int s) =>
      _listenSession == s &&
      state.machine.session == s &&
      state.machine.phase != DictationPhase.idle;

  bool _sessionLive(int s) =>
      state.machine.session == s && state.machine.phase != DictationPhase.idle;

  /// On-device first, unless this locale is known to lack it. When the
  /// phone can't (iOS `onDeviceError`, or Android 12+'s on-device
  /// recogniser lacking the language: review I4), the fallback policy
  /// decides: one listen with the phone's own recogniser, remembered for
  /// the locale across launches (review I1); or a calm offline message.
  Future<void> _listen(int s) {
    _retriedOffDevice = false;
    _retriedLocale = false;
    _retriedHiccup = false;
    return _listenAttempt(s);
  }

  Future<void> _listenAttempt(int s) async {
    final a = ++_attempt;
    final localeId = _localeId;
    final onDevice =
        !(allowPlatformFallback &&
            ref
                .read(dictationDeviceStoreProvider)
                .lacking(DictationLocaleGap.onDevice)
                .contains(localeId ?? ''));
    _listenSession = s;
    _attemptOnDevice = onDevice;
    _attemptHeard = false;
    bool live() => a == _attempt && _listenLive(s);
    try {
      await _service.listen(localeId: localeId, onDevice: onDevice);
    } on DictationStartException catch (e) {
      if (!live()) return;
      if (e.kind == DictationErrorKind.onDeviceUnavailable &&
          _canRetryOffDevice) {
        return _retryOffDevice(s);
      }
      if (e.kind == DictationErrorKind.languageUnavailable &&
          !_retriedLocale &&
          localeId != null) {
        return _retryOtherLocale(s, localeId);
      }
      if (_isHiccup(e.kind) && !_retriedHiccup) return _retryHiccup(s);
      _dispatch(Failed(s, e.kind));
    } catch (_) {
      if (!live()) return;
      if (!_retriedHiccup) return _retryHiccup(s);
      _dispatch(Failed(s, DictationErrorKind.busy));
    }
  }

  /// A passing failure, not a fact about the phone or the words: the audio
  /// engine not starting, iOS dropping the recogniser's connection.
  static bool _isHiccup(DictationErrorKind kind) =>
      kind == DictationErrorKind.busy ||
      kind == DictationErrorKind.audio ||
      kind == DictationErrorKind.unknown;

  /// One quiet listen again before any words, instead of "busy" (owner
  /// 2026-12-12: it said busy when nothing was). The failed listen is
  /// cancelled first and its late events dropped.
  Future<void> _retryHiccup(int s) async {
    _retriedHiccup = true;
    final a = ++_attempt;
    _listenSession = null;
    await _cancelService();
    if (a != _attempt || !_sessionLive(s)) return;
    await _listenAttempt(s);
  }

  bool get _canRetryOffDevice =>
      allowPlatformFallback && _attemptOnDevice && !_retriedOffDevice;

  /// One listen with the phone's own recogniser. The refused listen is
  /// cancelled first and its events dropped (the adapter waits for its
  /// late callbacks before listening again).
  Future<void> _retryOffDevice(int s) async {
    _retriedOffDevice = true;
    final a = ++_attempt;
    _listenSession = null;
    await ref
        .read(dictationDeviceStoreProvider)
        .markLacking(_localeId, DictationLocaleGap.onDevice);
    await _cancelService();
    if (a != _attempt || !_sessionLive(s)) return;
    await _listenAttempt(s);
  }

  /// iOS lists the preferred language first even when Apple has no
  /// recogniser for it: remember that, and try the next candidate once.
  Future<void> _retryOtherLocale(int s, String failed) async {
    _retriedLocale = true;
    final a = ++_attempt;
    _listenSession = null;
    await ref
        .read(dictationDeviceStoreProvider)
        .markLacking(failed, DictationLocaleGap.recogniser);
    String? next;
    try {
      next = await _resolveLocale();
    } catch (_) {
      next = null;
    }
    if (a != _attempt || !_sessionLive(s)) return;
    if (next == null || next == failed) {
      _listenSession = s;
      return _dispatch(Failed(s, DictationErrorKind.languageUnavailable));
    }
    _localeId = next;
    await _listenAttempt(s);
  }

  // ─── Platform and lifecycle ───────────────────────────────────────────

  void _onServiceEvent(DictationServiceEvent e) {
    final s = _listenSession;
    if (s == null) return;
    switch (e) {
      case DictationStarted():
        _dispatch(Listening(s));
      case DictationWords(:final words, :final isFinal):
        if (words.isNotEmpty) _attemptHeard = true;
        _dispatch(isFinal ? Final(s, words) : Partial(s, words));
      case DictationLevel(:final level):
        if (state.machine.session == s &&
            state.machine.phase != DictationPhase.idle) {
          _level.value = level;
        }
      case DictationEnded():
        _dispatch(Done(s));
      case DictationFailed(:final kind):
        // Review I4: Android 12+'s on-device recogniser lacks the
        // language. Before any words, that's the same disclosed fallback.
        if (kind == DictationErrorKind.languageUnavailable &&
            _canRetryOffDevice &&
            !_attemptHeard &&
            _sessionLive(s)) {
          unawaited(_retryOffDevice(s));
          return;
        }
        if (_isHiccup(kind) &&
            !_retriedHiccup &&
            !_attemptHeard &&
            _sessionLive(s)) {
          unawaited(_retryHiccup(s));
          return;
        }
        _dispatch(Failed(s, kind));
    }
  }

  /// Leaving the app keeps the words. `inactive` alone is ignored: the
  /// first-use system alert makes the app inactive and must not cut the
  /// session (chat_text_field.dart precedent).
  void _onLifecycle(AppLifecycleState s) {
    if (s != AppLifecycleState.hidden && s != AppLifecycleState.paused) {
      return;
    }
    final targetId = state.machine.targetId;
    if (targetId != null) {
      _dispatch(KeepWords(targetId, DictationStopReason.appHidden));
    }
  }

  void _handleKeep(_Handle h, DictationStopReason reason) {
    if (_disposed || state.machine.session != h.session) return;
    _dispatch(KeepWords(h.target.dictationId, reason));
  }

  void _handleGone(_Handle h) {
    if (_disposed || state.machine.session != h.session) return;
    targetGone(h.target);
  }

  String _languageCode() {
    final id = _localeId;
    if (id == null) return ref.read(dictationLanguageCodeProvider);
    return id.split(RegExp('[-_]')).first.toLowerCase();
  }
}

class _Handle implements DictationSessionHandle {
  _Handle(this.controller, this.target, this.session);

  final DictationSessionController controller;
  final DictationTarget target;
  final int session;

  @override
  String get languageCode => controller._languageCode();

  @override
  void keepWords(DictationStopReason reason) =>
      controller._handleKeep(this, reason);

  @override
  void gone() => controller._handleGone(this);
}

final dictationSessionProvider =
    NotifierProvider<DictationSessionController, DictationUiState>(
      DictationSessionController.new,
    );

/// Whether fields show a mic: the flag is on, this phone hasn't been found
/// unable to dictate, and it is a phone (iOS or Android).
final dictationMicShownProvider = Provider<bool>((ref) {
  final on = ref.watch(dictationEnabledProvider).valueOrNull ?? false;
  if (!on) return false;
  if (ref.watch(dictationDeviceStoreProvider).unavailable) return false;
  return defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
});
