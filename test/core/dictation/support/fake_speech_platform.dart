// Dictation test support (review I1–I4): a SpeechToTextPlatform that
// behaves like speech_to_text 7.4.0's native code, so the real adapter and
// the session can be tested against the plugin's awkward habits. Every
// native → Dart call is posted (a zero or short timer), like a platform
// message; run the tests under fakeAsync.
//
// iOS (SpeechToTextPlugin.swift):
// - initialize answers false when the device locale has no recogniser.
// - locales() lists the preferred language first, even when unsupported.
// - listen answers false while a task is live; an unsupported locale
//   throws noRecognizerError "Failed to create speech recognizer"; an
//   on-device refusal throws onDeviceError and then carries on listening
//   (it posts `listening`).
// - cancel posts `done` at once (swallowed by the Dart side while the last
//   result is partial), then, [iosTrailingDelay] later, the cancelled
//   task's callbacks: notListening, doneNoResult, error_request_cancelled,
//   and stopCurrentListen(), which tears down any listen started since
//   ([killedLive] counts those).
// Android (SpeechToTextPlugin.kt):
// - initialize throws recognizerNotAvailable on a phone with no
//   recogniser.
// - cancel posts notListening and doneNoResult before it answers.
// - an error posts notListening and doneNoResult first, then the error.
// - an on-device listen for a language the on-device recogniser lacks
//   fails with error_language_unavailable soon after `listening`.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

class FakeSpeechPlatform extends SpeechToTextPlatform
    with MockPlatformInterfaceMixin {
  FakeSpeechPlatform.ios({
    this.deviceLocale = 'en-US',
    this.preferredLanguage,
    Set<String>? supported,
    Set<String>? onDeviceSupported,
  }) : android = false,
       supported = supported ?? {'en-US', 'en-GB', 'it-IT', 'pt-BR'},
       onDeviceSupported = onDeviceSupported ?? {'en-US', 'en-GB'};

  FakeSpeechPlatform.android({
    this.deviceLocale = 'en-US',
    this.recognizerAvailable = true,
    Set<String>? supported,
    Set<String>? onDeviceSupported,
  }) : android = true,
       preferredLanguage = null,
       supported = supported ?? {'en-US', 'en-GB', 'it-IT', 'pt-BR'},
       onDeviceSupported = onDeviceSupported ?? {'en-US'};

  final bool android;
  String deviceLocale;

  /// iOS: `Locale.preferredLanguages[0]`, listed first by locales().
  final String? preferredLanguage;
  final Set<String> supported;
  final Set<String> onDeviceSupported;
  bool recognizerAvailable = true;

  static const iosTrailingDelay = Duration(milliseconds: 120);
  static const androidLanguageErrorDelay = Duration(milliseconds: 50);

  final listenCalls = <({String? localeId, bool onDevice, int generation})>[];
  int cancelCalls = 0;
  int stopCalls = 0;
  int initializeCalls = 0;
  bool? initializeDebugLogging;

  /// Listens torn down natively by a cancelled task's late callbacks.
  int killedLive = 0;

  /// Listens refused because a native task was still live.
  int refusedListens = 0;

  bool _listening = false;
  bool _task = false;
  bool _stopping = false;
  int _generation = 0;
  String _lastWords = '';

  bool get nativeListening => _listening;

  void _post(void Function() f, [Duration delay = Duration.zero]) =>
      Timer(delay, f);

  void _status(String s) => onStatus?.call(s);

  void _error(String msg) =>
      onError?.call(jsonEncode({'errorMsg': msg, 'permanent': true}));

  void _result(String words, bool isFinal) => onTextRecognition?.call(
    jsonEncode({
      'alternates': [
        {'recognizedWords': words, 'confidence': 0.9},
      ],
      'resultType': isFinal ? 2 : 0,
    }),
  );

  // ─── Calls from Dart ────────────────────────────────────────────────

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> initialize({
    debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async {
    initializeCalls++;
    initializeDebugLogging = debugLogging as bool;
    if (android) {
      if (!recognizerAvailable) {
        throw PlatformException(
          code: 'recognizerNotAvailable',
          message: 'Speech recognition not available on this device',
        );
      }
      return true;
    }
    return supported.contains(deviceLocale);
  }

  @override
  Future<List<dynamic>> locales() async {
    final first = preferredLanguage;
    return [
      if (first != null) '$first:First',
      for (final id in supported)
        if (id != first) '$id:Name',
    ];
  }

  @override
  Future<bool> listen({
    String? localeId,
    partialResults = true,
    onDevice = false,
    int listenMode = 0,
    sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    final wantOnDevice = options?.onDevice ?? (onDevice as bool);
    final locale = localeId ?? deviceLocale;
    final g = ++_generation;
    listenCalls.add((localeId: localeId, onDevice: wantOnDevice, generation: g));
    if (!android) {
      if (_task || _listening) {
        refusedListens++;
        return false;
      }
      if (!supported.contains(locale)) {
        throw PlatformException(
          code: 'noRecognizerError',
          message: 'Failed to create speech recognizer',
        );
      }
      _stopping = false;
      _lastWords = '';
      if (wantOnDevice && !onDeviceSupported.contains(locale)) {
        // Replies with the error, then carries on and starts listening.
        _task = true;
        _listening = true;
        _post(() => _status('listening'));
        throw PlatformException(
          code: 'onDeviceError',
          message: 'on device recognition is not supported on this device',
        );
      }
      _task = true;
      _listening = true;
      _post(() => _status('listening'));
      return true;
    }
    if (!supported.contains(locale)) {
      _post(() => _androidError('error_language_not_supported'));
      return true;
    }
    _lastWords = '';
    _listening = true;
    _post(() => _status('listening'));
    if (wantOnDevice && !onDeviceSupported.contains(locale)) {
      _post(() {
        if (_generation == g && _listening) {
          _androidError('error_language_unavailable');
        }
      }, androidLanguageErrorDelay);
    }
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    if (!_listening) return;
    final words = _lastWords;
    if (android) {
      _listening = false;
      _post(() => _result(words, true));
      _post(() => _status('notListening'));
      _post(() => _status('done'));
      return;
    }
    _stopping = true;
    _post(() => _result(words, true));
    _stopCurrentListen();
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    if (android) {
      if (!_listening) return;
      _listening = false;
      _post(() => _status('notListening'));
      _post(() => _status('doneNoResult'));
      // The answer comes after the statuses.
      await Future<void>.delayed(Duration.zero);
      return;
    }
    if (!_listening) return;
    _stopping = true;
    final cancelled = _generation;
    _stopCurrentListen();
    // The cancelled task's delegate callbacks arrive later.
    _post(() {
      _status('notListening');
      _post(() => _status('doneNoResult'));
      _post(() => _error('error_request_cancelled'));
      if (!_stopping) {
        if (_listening && _generation != cancelled) killedLive++;
        _stopCurrentListen();
      }
    }, iosTrailingDelay);
  }

  void _stopCurrentListen() {
    _post(() => _status('done'));
    _task = false;
    _listening = false;
    _stopping = false;
  }

  void _androidError(String msg) {
    _listening = false;
    _post(() => _status('notListening'));
    _post(() => _status('doneNoResult'));
    _post(() => _error(msg));
  }

  // ─── The person speaking ────────────────────────────────────────────

  /// The recogniser hears [words] (a partial, or the final).
  void speak(String words, {bool isFinal = false}) {
    if (!_listening) return;
    _lastWords = words;
    _post(() => _result(words, isFinal));
    if (isFinal) {
      _listening = false;
      _task = false;
      _post(() => _status(android ? 'notListening' : 'done'));
      if (android) _post(() => _status('done'));
    }
  }
}
