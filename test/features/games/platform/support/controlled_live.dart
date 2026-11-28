import 'dart:async';

import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The live-event stream of a session, driven by the test.
///
/// A session screen listens to it to read the game again when the partner
/// moves. A test hands [override] to the scope instead of an empty stream,
/// so the screen listens to something real, and [fire]s a partner's move
/// when it wants one. Close it in a tear-down.
///
/// Not what the real provider does: gameSessionLiveProvider emits once
/// when its channel subscribes and again on every reconnect, so on a phone
/// a session screen is told to read again just after it opens. This stand-in
/// is silent until [fire], on purpose: a test of "the screen reads the game
/// again when it opens" cannot then pass on the subscribe event instead of
/// the screen's own re-read. A router test should also call [fire] after
/// the frame that asks for the read -- one pump after mounting, since the
/// session gate draws loading in its first frame and asks only after it --
/// to cover the live event that lands just after the opening read. Fired
/// before that frame, the event lands before anything has been read and
/// is spent on nothing.
class ControlledLive {
  final StreamController<void> _events = StreamController<void>.broadcast();

  /// gameSessionLiveProvider, every session id.
  Override get override =>
      gameSessionLiveProvider.overrideWith((_, __) => _events.stream);

  /// A partner's move.
  void fire() => _events.add(null);

  Future<void> close() => _events.close();
}
