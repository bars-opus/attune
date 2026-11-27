import 'package:flutter/foundation.dart';

/// Runs [body] with debugPrint kept off the test's output, and returns what
/// it said: a test whose run logs on purpose (a failure the player is never
/// shown) keeps a passing run's output clean, and can assert the log line
/// as the control that the failure happened.
///
/// Restored before it returns, inside the test: the binding checks
/// debugPrint before any tear-down runs.
Future<List<String>> quietly(Future<void> Function() body) async {
  final said = <String>[];
  final was = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) said.add(message);
  };
  try {
    await body();
  } finally {
    debugPrint = was;
  }
  return said;
}
