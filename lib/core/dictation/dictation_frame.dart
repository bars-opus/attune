// Dictation (plan 2026-12-03, Tasks 7 and 10): a field that tells the
// app-wide session something from inside a frame (its dispose, a site's
// build) must wait until the frame is over: the session is a Riverpod
// provider, and Riverpod refuses changes while the widget tree builds or
// tears down.
import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Runs [fn] now, or right after the current frame when called while the
/// widget tree is building, laying out or being torn down.
void runOutsideDictationFrame(void Function() fn) {
  if (SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    scheduleMicrotask(fn);
  } else {
    fn();
  }
}

/// True while the widget tree is building, laying out or being torn down.
bool get insideDictationFrame =>
    SchedulerBinding.instance.schedulerPhase ==
    SchedulerPhase.persistentCallbacks;
