import 'package:flutter/widgets.dart';

/// One write at a time from a session screen, and quiet afterwards until
/// the game has been read again.
///
/// The rules, each paid for in phase 3a:
/// - A write is refused while one is running or one has worked: [busy] is
///   set before the first await, so two taps in one frame write once.
/// - A write that fails says so in place ([failed], [error]) and gives the
///   control back. Nothing the session gate watches is invalidated by the
///   gate: a screen asks for the re-read only once [run] has returned true.
/// - A write that worked keeps every control of the screen quiet until the
///   re-read has come back WITH DATA: [settle], called when the screen is
///   drawn again from above, opens the gate only once [rereading] is false.
///
/// Read the container before the first await and ask for the re-read
/// through it (`gameWriteLanded`), so it is asked for even if the screen
/// has gone by then.
///
/// Two ordering rules:
/// - Ask for the re-read synchronously once [run] has returned true (or as
///   the very last step of the write closure).
/// - Never await after asking for it inside the write closure. If you do,
///   the data can land, and the screen be drawn again from above, before
///   [run] has set [written]: that settle is a no-op, [written] is set
///   after it, and the screen stays quiet until something else happens to
///   redraw it.
///
/// A screen makes its gates through [GameWriteGates], which redraws them
/// through a guarded setState and settles them whenever the screen is
/// rebuilt from above.
class GameWriteGate {
  GameWriteGate({required this.rereading, required this.onChanged});

  /// gameRereading of what the screen above re-reads. A screen that leaves
  /// once its write has worked passes `() => true`: it never opens again.
  final bool Function() rereading;

  /// The State's guarded setState: `if (mounted) setState(() {})`.
  final VoidCallback onChanged;

  Object? _busy;
  bool _failed = false;
  Object? _error;
  bool _written = false;

  /// The control whose write is running, or null.
  Object? get busy => _busy;

  /// The last write failed.
  bool get failed => _failed;

  /// What the last failed write threw; never shown to a player.
  Object? get error => _error;

  /// A write worked; the re-read has not come back with data.
  bool get written => _written;

  /// No control of the screen takes a tap.
  bool get quiet => _busy != null || _written;

  /// Runs [write] for [control], unless the gate is [quiet].
  ///
  /// Refused while quiet. [busy] is set before the first await. A throw
  /// sets [failed] and [error], opens the gate and returns false; success
  /// sets [written]. A [GameWriteDeclined] opens the gate with nothing
  /// failed.
  Future<bool> run(
    Future<void> Function() write, {
    Object control = true,
  }) async {
    if (quiet) return false;
    // Set before the frame, so a second tap in this one is refused too.
    _busy = control;
    _failed = false;
    _error = null;
    onChanged();
    try {
      await write();
    } on GameWriteDeclined {
      _busy = null;
      onChanged();
      return false;
    } catch (error) {
      // Never the exception on screen: what happened, and that the control
      // still works.
      _busy = null;
      _failed = true;
      _error = error;
      onChanged();
      return false;
    }
    _busy = null;
    _written = true;
    onChanged();
    return true;
  }

  /// When the screen is drawn again from above, or the re-read is heard
  /// from anywhere else: opens the gate once [rereading] is false, and
  /// then -- only then -- calls [onChanged], so a call from outside a build
  /// draws the screen open too.
  void settle() {
    if (_written && !rereading()) {
      _written = false;
      onChanged();
    }
  }
}

/// Builds this screen's write gates and keeps them honest: each redraws
/// through a guarded setState, and each is settled whenever the screen is
/// rebuilt from above.
///
/// A screen that overrides didUpdateWidget calls super, as always.
///
/// Read `widget.…` inside the `rereading` closure, never a value captured
/// when the gate was made: a State reused for another session would
/// otherwise look at the old session's read.
///
/// A screen that is its own route and stays on screen is never rebuilt
/// from above: it calls [settleGatesAfterFrame] from the build that drew
/// the re-read's data, or [GameWriteGate.settle] itself from a listener of
/// the read it stands on.
mixin GameWriteGates<T extends StatefulWidget> on State<T> {
  final List<GameWriteGate> _gates = [];

  bool _settleScheduled = false;

  /// For a screen that is its own route and is never drawn again from
  /// above: call from the build that drew the re-read's data. Every gate of
  /// this screen is settled after that frame; called many times in a frame,
  /// it settles once; gone by then, nothing happens.
  ///
  /// After the frame, not now: a gate that opens redraws the screen, and a
  /// build cannot.
  void settleGatesAfterFrame() {
    if (_settleScheduled) return;
    _settleScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settleScheduled = false;
      if (!mounted) return;
      for (final gate in _gates) {
        gate.settle();
      }
    });
  }

  /// A gate for one of this screen's writes. Make each once (a `late final`
  /// field), never in build.
  GameWriteGate writeGate({required bool Function() rereading}) {
    final gate = GameWriteGate(
      rereading: rereading,
      onChanged: () {
        // The screen may have gone before its write came back.
        if (mounted) setState(() {});
      },
    );
    _gates.add(gate);
    return gate;
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drawn again from above: the game may have been read again, and still
    // be this screen.
    for (final gate in _gates) {
      gate.settle();
    }
  }
}

/// Thrown inside a write to say the player backed out (a dialog answered
/// no) and nothing was written. The question is asked inside `run`, so two
/// taps ask once.
class GameWriteDeclined implements Exception {
  const GameWriteDeclined();
}
