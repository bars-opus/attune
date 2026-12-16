// Dictation (speech to text in place): the platform recogniser through
// `speech_to_text` 7.4.0 (plan docs/superpowers/plans/2026-12-03-dictation.md,
// Task 4 and Decision 1).
//
// Privacy: on-device recognition is asked for on every listen; the plugin's
// debug logging is off; no audio is recorded and no words are kept, logged
// or sent anywhere by this code. (The plugin's iOS code itself os_logs each
// result at debug level whatever debugLogging says; debug-level entries
// aren't persisted by default and can't be turned off from Dart. Review
// minor 4.)
//
// Review I1: the plugin delivers a cancelled listen's late callbacks
// (iOS: notListening, doneNoResult, error_request_cancelled, then a native
// teardown of whatever listens next; Android: notListening, doneNoResult)
// after the cancel has returned. So a cancel of a live listen, and an iOS
// on-device refusal (which carries on listening natively), start a settle:
// every platform event is dropped, and the next listen waits, until the
// cancelled listen has ended and gone quiet (kDictationSettleQuiet), or
// kDictationSettleMax at most.
import 'dart:async';

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_level.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The platform's error string (Android `SpeechRecognizer` codes, which the
/// plugin also uses on iOS) as a kind. Never the string itself.
DictationErrorKind dictationErrorKindOf(String errorMsg) => switch (errorMsg) {
  'error_no_match' || 'error_speech_timeout' => DictationErrorKind.noSpeech,
  'error_network' ||
  'error_network_timeout' ||
  'error_server' ||
  'error_server_disconnected' ||
  'error_too_many_requests' => DictationErrorKind.network,
  // iOS 203: the recogniser had nothing it could use.
  'error_retry' => DictationErrorKind.noSpeech,
  // A passing hiccup: the session retries once before any words, and keeps
  // the words after them. iOS: the audio engine didn't start, or the
  // recogniser's connection dropped (1100, 1101, 1107).
  'error_busy' ||
  'error_client' ||
  'error_listen_failed' ||
  'error_speech_recognizer_already_active' ||
  'error_speech_recognizer_connection_invalidated' ||
  'error_speech_recognizer_connection_interrupted' => DictationErrorKind.busy,
  'error_audio_error' => DictationErrorKind.audio,
  'error_permission' ||
  'error_insufficient_permissions' ||
  // iOS 201: Siri & Dictation is off; 1700: not authorised. Both are
  // turned on in Settings, never "busy".
  'error_speech_recognizer_disabled' ||
  'error_speech_recognizer_request_not_authorized' =>
    DictationErrorKind.permission,
  'error_language_not_supported' ||
  'error_language_unavailable' ||
  // iOS 102: the on-device model for the language isn't downloaded.
  'error_assets_not_installed' => DictationErrorKind.languageUnavailable,
  _ => DictationErrorKind.unknown,
};

class SpeechToTextDictationService implements DictationService {
  SpeechToTextDictationService({SpeechToText? speech, bool? android})
    : _speech = speech ?? SpeechToText(),
      _meter = DictationLevelMeter(
        android: android ?? defaultTargetPlatform == TargetPlatform.android,
      );

  final SpeechToText _speech;
  final DictationLevelMeter _meter;
  final _events = StreamController<DictationServiceEvent>.broadcast();
  Future<bool>? _initialized;
  Future<List<String>>? _localeIds;
  Future<String?>? _systemLocaleId;

  /// Ruling (Task 4): `notListening` alone doesn't end a session. Android
  /// sends it before the final result, which carries the last word; so it
  /// arms this backstop and the session ends on `done`, a final result, or
  /// [kDictationFinaliseWatchdog] later.
  Timer? _notListeningBackstop;

  /// The latest listen attempt. Its timers check it, so nothing from an
  /// earlier attempt reaches a later one.
  int _attempt = 0;

  /// The platform may still be listening for the latest attempt (no end
  /// seen yet): a cancel must settle.
  bool _open = false;

  /// The latest attempt has had its final result.
  bool _finalSeen = false;

  /// The latest attempt has heard words, so its quiet clock is the short
  /// one ([kDictationPauseFor]).
  bool _heard = false;

  /// An end with no final result, waiting [kDictationEndGrace] for the
  /// error that may explain it.
  Timer? _endGrace;

  Completer<void>? _settle;
  bool _settleSawEnd = false;
  Timer? _settleQuiet;
  Timer? _settleMax;

  @override
  Stream<DictationServiceEvent> get events => _events.stream;

  void _emit(DictationServiceEvent e) {
    if (!_events.isClosed) _events.add(e);
  }

  /// Review I2: Android answers a phone with no recogniser with this
  /// PlatformException (iOS answers false). Both mean "this phone can't
  /// dictate", not "busy".
  static const _noRecogniserCodes = {'recognizerNotAvailable'};

  @override
  Future<bool> initialize() {
    return _initialized ??= () async {
      try {
        return await _speech.initialize(
          onError: _onError,
          onStatus: _onStatus,
          debugLogging: false,
          finalTimeout: kDictationFinalTimeout,
        );
      } on PlatformException catch (e) {
        _initialized = null;
        if (_noRecogniserCodes.contains(e.code)) return false;
        throw const DictationStartException(DictationErrorKind.busy);
      } catch (_) {
        // Not cached: a failed platform call may work next time.
        _initialized = null;
        throw const DictationStartException(DictationErrorKind.busy);
      }
    }();
  }

  @override
  Future<List<String>> localeIds() {
    return _localeIds ??= () async {
      try {
        return [for (final l in await _speech.locales()) l.localeId];
      } catch (_) {
        return const <String>[];
      }
    }();
  }

  @override
  Future<String?> systemLocaleId() {
    return _systemLocaleId ??= () async {
      try {
        return (await _speech.systemLocale())?.localeId;
      } catch (_) {
        return null;
      }
    }();
  }

  @override
  Future<void> listen({
    required String? localeId,
    required bool onDevice,
  }) async {
    final settling = _settle;
    if (settling != null) await settling.future;
    final attempt = ++_attempt;
    _clearBackstop();
    _clearEndGrace();
    _finalSeen = false;
    _heard = false;
    _meter.reset();
    _open = true;
    try {
      await _speech.listen(
        onResult: _onResult,
        onSoundLevelChange: _onSoundLevel,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          onDevice: onDevice,
          listenMode: ListenMode.dictation,
          // Review I1: the session cancels on a failure itself; the
          // plugin's own cancel would race the next listen.
          cancelOnError: false,
          autoPunctuation: true,
          enableHapticFeedback: true,
          // A long first pause; shortened once the words come (_onResult).
          pauseFor: kDictationLeadIn,
          listenFor: kDictationListenFor,
          localeId: localeId,
        ),
      );
    } on ListenFailedException catch (e) {
      final message = (e.message ?? '').toLowerCase();
      if (message.contains('on device')) {
        // iOS carries on listening natively after this refusal.
        if (attempt == _attempt) _beginSettle();
        throw const DictationStartException(
          DictationErrorKind.onDeviceUnavailable,
        );
      }
      if (attempt == _attempt) _open = false;
      // iOS noRecognizerError: no recogniser for this locale (review I3).
      if (message.contains('failed to create speech recognizer')) {
        throw const DictationStartException(
          DictationErrorKind.languageUnavailable,
        );
      }
      throw const DictationStartException(DictationErrorKind.busy);
    } catch (_) {
      if (attempt == _attempt) _open = false;
      throw const DictationStartException(DictationErrorKind.busy);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {
      // The session ends through the finalise watchdog.
    }
  }

  @override
  Future<void> cancel() async {
    _clearBackstop();
    _clearEndGrace();
    if (_open) _beginSettle();
    try {
      await _speech.cancel();
    } catch (_) {
      // Nothing to cancel.
    }
  }

  void _clearBackstop() {
    _notListeningBackstop?.cancel();
    _notListeningBackstop = null;
  }

  void _clearEndGrace() {
    _endGrace?.cancel();
    _endGrace = null;
  }

  // ─── Settling after a cancel (review I1) ──────────────────────────────

  void _beginSettle() {
    _clearBackstop();
    _clearEndGrace();
    if (_settle != null) return;
    _settle = Completer<void>();
    _settleSawEnd = false;
    _settleMax = Timer(kDictationSettleMax, _endSettle);
  }

  /// A platform event while settling: dropped. Once the cancelled listen
  /// has ended, the settle ends after [kDictationSettleQuiet] of quiet.
  void _settleEvent({bool end = false}) {
    if (end) _settleSawEnd = true;
    if (!_settleSawEnd) return;
    _settleQuiet?.cancel();
    _settleQuiet = Timer(kDictationSettleQuiet, _endSettle);
  }

  void _endSettle() {
    _settleQuiet?.cancel();
    _settleQuiet = null;
    _settleMax?.cancel();
    _settleMax = null;
    _open = false;
    final settle = _settle;
    _settle = null;
    settle?.complete();
  }

  // ─── Platform callbacks ───────────────────────────────────────────────

  void _onResult(SpeechRecognitionResult result) {
    if (_settle != null) return _settleEvent();
    if (!_heard && result.recognizedWords.trim().isNotEmpty) {
      _heard = true;
      try {
        _speech.changePauseFor(kDictationPauseFor);
      } catch (_) {
        // Already stopped: nothing left to shorten.
      }
    }
    if (result.finalResult) {
      _finalSeen = true;
      _clearBackstop();
    }
    _emit(DictationWords(result.recognizedWords, isFinal: result.finalResult));
  }

  void _onSoundLevel(double raw) {
    if (_settle != null) return;
    _emit(DictationLevel(_meter.next(raw)));
  }

  void _onError(SpeechRecognitionError error) {
    if (_settle != null) return _settleEvent();
    // A cancel's own echo, never a failure (review I1).
    if (error.errorMsg == 'error_request_cancelled') return;
    _clearBackstop();
    _clearEndGrace();
    _emit(DictationFailed(dictationErrorKindOf(error.errorMsg)));
  }

  void _onStatus(String status) {
    if (_settle != null) {
      return _settleEvent(end: status == SpeechToText.doneStatus);
    }
    switch (status) {
      case SpeechToText.listeningStatus:
        _clearBackstop();
        _emit(DictationStarted());
      case SpeechToText.doneStatus:
      case 'doneNoResult':
        _clearBackstop();
        _open = false;
        _ended();
      case SpeechToText.notListeningStatus:
        final attempt = _attempt;
        _notListeningBackstop ??= Timer(kDictationFinaliseWatchdog, () {
          _notListeningBackstop = null;
          if (attempt != _attempt) return;
          _open = false;
          _emit(DictationEnded());
        });
    }
  }

  /// The platform ended the listen. With the final result in, that's the
  /// end; without one, an error may follow that explains it (review I4).
  void _ended() {
    if (_finalSeen) {
      _clearEndGrace();
      return _emit(DictationEnded());
    }
    if (_endGrace != null) return;
    final attempt = _attempt;
    _endGrace = Timer(kDictationEndGrace, () {
      _endGrace = null;
      if (attempt == _attempt) _emit(DictationEnded());
    });
  }
}
