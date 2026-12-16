// The conversations list's realtime channel lives for the whole session
// (the per-chat channel is rebuilt with every chat open). Until 2026-12-15
// only its `subscribed` status was acted on: a channel the realtime client
// left closed, or stuck joining, stayed deaf until the app restarted.

import 'package:attune/features/chat/data/repositories/supabase_chat_repository.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Rig {
  final opened = <int>[];
  final closed = <int>[];
  final status = <int, void Function(RealtimeSubscribeStatus)>{};
  var joins = 0;
  var socketUp = true;

  late final keeper = InboxChannelKeeper<int>(
    open: (generation, onStatus) {
      opened.add(generation);
      status[generation] = onStatus;
      return generation;
    },
    close: closed.add,
    socketUp: () => socketUp,
    onJoined: () => joins++,
  );
}

void main() {
  test('every join is reported, the first and each rejoin', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      async.elapse(const Duration(minutes: 5));

      expect(rig.joins, 2);
      expect(rig.opened, [1], reason: 'a healthy channel is never replaced');
      rig.keeper.stop();
    });
  });

  test('a channel left unjoined with the socket up is replaced', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      // A join the server refused: the client reports the error once and
      // never tries again.
      rig.status[1]!(RealtimeSubscribeStatus.channelError);
      async.elapse(const Duration(seconds: 14));
      expect(rig.opened, [1]);

      async.elapse(const Duration(seconds: 2));
      expect(rig.closed, [1]);
      expect(rig.opened, [1, 2]);

      rig.status[2]!(RealtimeSubscribeStatus.subscribed);
      expect(rig.joins, 2, reason: 'the list refetches what it missed');
      async.elapse(const Duration(minutes: 5));
      expect(rig.opened, [1, 2]);
      rig.keeper.stop();
    });
  });

  test('a channel that rejoined in time is left alone', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      rig.status[1]!(RealtimeSubscribeStatus.channelError);
      async.elapse(const Duration(seconds: 5));
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      async.elapse(const Duration(minutes: 5));

      expect(rig.opened, [1]);
      expect(rig.closed, isEmpty);
      rig.keeper.stop();
    });
  });

  test('nothing is replaced while the socket is down', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      rig.socketUp = false;
      rig.status[1]!(RealtimeSubscribeStatus.channelError);
      async.elapse(const Duration(minutes: 10));
      expect(rig.opened, [1], reason: 'offline: the client reconnects itself');

      rig.socketUp = true;
      async.elapse(const Duration(seconds: 16));
      expect(rig.opened, [1, 2]);
      rig.keeper.stop();
    });
  });

  test('a closed channel is replaced within seconds', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      rig.status[1]!(RealtimeSubscribeStatus.closed);
      async.elapse(const Duration(seconds: 3));

      expect(rig.closed, [1]);
      expect(rig.opened, [1, 2]);
      rig.keeper.stop();
    });
  });

  test('a replacement that does not join either waits longer each time', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.timedOut);
      async.elapse(const Duration(seconds: 16));
      expect(rig.opened, [1, 2]);

      rig.status[2]!(RealtimeSubscribeStatus.timedOut);
      async.elapse(const Duration(seconds: 16));
      expect(rig.opened, [1, 2]);
      async.elapse(const Duration(seconds: 15));
      expect(rig.opened, [1, 2, 3]);
      rig.keeper.stop();
    });
  });

  test('a replaced channel no longer speaks, and stopping ends the watch', () {
    fakeAsync((async) {
      final rig = _Rig()..keeper.start();
      rig.status[1]!(RealtimeSubscribeStatus.closed);
      async.elapse(const Duration(seconds: 3));
      expect(rig.opened, [1, 2]);

      // The old channel's own close, and a late join of it.
      rig.status[1]!(RealtimeSubscribeStatus.closed);
      rig.status[1]!(RealtimeSubscribeStatus.subscribed);
      async.elapse(const Duration(minutes: 1));
      expect(rig.opened, [1, 2]);
      expect(rig.joins, 0);

      rig.status[2]!(RealtimeSubscribeStatus.channelError);
      rig.keeper.stop();
      expect(rig.closed, [1, 2]);
      rig.status[2]!(RealtimeSubscribeStatus.closed);
      async.elapse(const Duration(minutes: 5));
      expect(rig.opened, [1, 2]);
    });
  });
}
