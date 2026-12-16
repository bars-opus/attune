/// Which of the two envelopes: the navy one with the silver seal (truth) or
/// the burgundy one with the gold seal (dare).
enum TruthOrDareKind {
  truth,
  dare;

  /// The name stored and sent for this kind.
  String get wire => name;

  static TruthOrDareKind fromWire(String value) =>
      TruthOrDareKind.values.firstWhere((k) => k.wire == value);
}
