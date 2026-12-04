// Dictation test support (plan 2026-12-03, Task 4): a recogniser that never
// touches the platform. Shared by later tasks.
import 'dart:async';

import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_service.dart';

class FakeDictationService implements DictationService {
  final _events = StreamController<DictationServiceEvent>.broadcast(sync: true);

  /// What [initialize] answers (false: no recogniser on this phone).
  bool initializeResult = true;
  int initializeCalls = 0;

  /// Thrown by the next [listen] calls, one per call, in order (null: none).
  final List<Object?> listenThrows = [];

  List<String> locales = ['en-US', 'pt-BR', 'pt-PT', 'de-DE'];
  String? systemLocale = 'en-US';

  final List<({String? localeId, bool onDevice})> listenCalls = [];
  int stopCalls = 0;
  int cancelCalls = 0;

  @override
  Stream<DictationServiceEvent> get events => _events.stream;

  void emitStarted() => _events.add(DictationStarted());
  void emitWords(String words, {bool isFinal = false}) =>
      _events.add(DictationWords(words, isFinal: isFinal));
  void emitLevel(double level) => _events.add(DictationLevel(level));
  void emitEnded() => _events.add(DictationEnded());
  void emitFailed(DictationErrorKind kind) =>
      _events.add(DictationFailed(kind));

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    return initializeResult;
  }

  @override
  Future<List<String>> localeIds() async => locales;

  @override
  Future<String?> systemLocaleId() async => systemLocale;

  @override
  Future<void> listen({
    required String? localeId,
    required bool onDevice,
  }) async {
    listenCalls.add((localeId: localeId, onDevice: onDevice));
    if (listenThrows.isNotEmpty) {
      final t = listenThrows.removeAt(0);
      if (t != null) throw t;
    }
  }

  @override
  Future<void> stop() async => stopCalls++;

  @override
  Future<void> cancel() async => cancelCalls++;

  Future<void> close() => _events.close();
}
