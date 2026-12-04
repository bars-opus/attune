// Dictation (speech to text in place): the soft live level the mic's ring
// follows (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 4).
// Pure.

/// Maps the platform's sound level to 0..1 and smooths it: quick to rise,
/// slow to fall, so the ring breathes with the voice instead of flickering.
/// Android reports rmsdB (about -2..10); iOS reports dB (about -50..0).
class DictationLevelMeter {
  DictationLevelMeter({required bool android})
    : _lo = android ? -2.0 : -50.0,
      _hi = android ? 10.0 : 0.0;

  final double _lo;
  final double _hi;
  double _value = 0;

  static const _rise = 0.6;
  static const _fall = 0.15;

  /// The next smoothed level for the raw platform value [raw].
  double next(double raw) {
    final x = raw.isFinite ? ((raw - _lo) / (_hi - _lo)).clamp(0.0, 1.0) : 0.0;
    final k = x > _value ? _rise : _fall;
    _value = (_value + k * (x - _value)).clamp(0.0, 1.0);
    return _value;
  }

  void reset() => _value = 0;
}
