import 'dart:async';

import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The live-event stream of a session, driven by the test.
///
/// A session screen listens to it to read the game again when the partner
/// moves. A test hands [override] to the scope instead of an empty stream,
/// so the screen listens to something real, and [fire]s a partner's move
/// when it wants one. Close it in a tear-down.
class ControlledLive {
  final StreamController<void> _events = StreamController<void>.broadcast();

  /// gameSessionLiveProvider, every session id.
  Override get override =>
      gameSessionLiveProvider.overrideWith((_, __) => _events.stream);

  /// A partner's move.
  void fire() => _events.add(null);

  Future<void> close() => _events.close();
}
