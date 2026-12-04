// One microphone at a time: dictation (lib/core/dictation) and chat voice
// messages (VoiceRecorderService). Dictation plan 2026-12-03, Decision 8:
// speech_to_text's iOS stop deactivates the shared audio session, which
// would cut a voice message that is recording. So dictation is refused
// while a voice message holds the microphone, and a voice message that
// starts makes a running dictation keep its words and stop first.

enum MicrophoneUse { voiceMessage, dictation }

class MicrophoneClaim {
  MicrophoneClaim();

  /// The app's one claim (tests make their own).
  static final MicrophoneClaim instance = MicrophoneClaim();

  MicrophoneUse? _holder;
  Future<void> Function()? _onYield;

  MicrophoneUse? get holder => _holder;

  /// False while a voice message holds the microphone. Otherwise dictation
  /// holds it, and [onYield] is how it is asked to stop (keeping its words)
  /// when a voice message starts.
  bool tryClaimForDictation(Future<void> Function() onYield) {
    if (_holder == MicrophoneUse.voiceMessage) return false;
    _holder = MicrophoneUse.dictation;
    _onYield = onYield;
    return true;
  }

  /// A voice message takes the microphone: a dictation holding it yields
  /// first (awaited), so its recogniser is stopped before recording starts.
  Future<void> claimForVoiceMessage() async {
    final yieldFirst = _holder == MicrophoneUse.dictation ? _onYield : null;
    _holder = MicrophoneUse.voiceMessage;
    _onYield = null;
    if (yieldFirst == null) return;
    try {
      await yieldFirst();
    } catch (_) {
      // The voice message records regardless.
    }
  }

  /// Idempotent; only releases when [use] is the holder.
  void release(MicrophoneUse use) {
    if (_holder != use) return;
    _holder = null;
    _onYield = null;
  }
}
