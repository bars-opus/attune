import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts the writes in a session that worked, each followed by a re-read
/// the player caused.
///
/// The session gate listens: until such a re-read has landed, a failure of
/// it is the gate's error screen, not the last screen kept. (A refresh the
/// player did not cause -- a live event -- that fails still keeps the last
/// screen and what was typed into it.)
final gameWriteLandedProvider = StateProvider.family<int, String>(
  (ref, sessionId) => 0,
);

/// Tells the session gate a write in [sessionId] worked. Call before the
/// re-read is asked for.
///
/// It marks only: it asks for no re-read. For the pair -- mark, then drop
/// the reads -- call [gameWriteLanded].
void markGameWriteLanded(ProviderContainer container, String sessionId) {
  container.read(gameWriteLandedProvider(sessionId).notifier).state++;
}

/// A write in [sessionId] worked: marks it, then drops [reads] so the game
/// is read again, in one synchronous call -- the pair, in its order.
///
/// Through the container read before the write's first await, so the
/// re-read is asked for even if the screen has gone by then.
void gameWriteLanded(
  ProviderContainer container,
  String sessionId,
  Iterable<ProviderOrFamily> reads,
) {
  markGameWriteLanded(container, sessionId);
  for (final read in reads) {
    container.invalidate(read);
  }
}

/// Still being read again after a write: loading, or failed. Only data
/// settles it.
///
/// A re-read that failed has not settled: the screen it was asked from is
/// out of date, and its controls would act on a game that has moved on.
bool gameRereading(AsyncValue<Object?> read) => read.isLoading || read.hasError;

/// What a session screen stands on, read under the rules phase 3a paid for.
///
/// Behaviour only: the gate draws no screen of its own. Each game hands in
/// its loading, sign-in and error screens, and [builder] builds the game
/// from the reads it asks the [GameGate] for.
///
/// - Opened, it drops [reads], so a game opened again in the same app run
///   is read again; until that read is in, the screen is [loading], never
///   the last visit's. It drops them after its first frame, never while
///   the tree is building (another gate watching the same read would be
///   marked to build in the middle of a build), and draws [loading] in
///   that frame without calling [builder]: nothing is watched before it
///   has been dropped.
/// - On each change of the session's live events -- or of [live] when
///   given -- it drops [reads] again; while that is read, the screen
///   stays, and if it fails, the screen stays with whatever was typed into
///   it.
/// - After [markGameWriteLanded], a re-read that fails is [error] with Try
///   again, never the screen the write was made from with its controls
///   given back.
///
/// The first opening of a session reads twice, on purpose: once when the
/// gate opens, and once when the live channel reports that it has
/// subscribed. The second read closes a gap: a move made between the first
/// read and the subscription would otherwise be missed until the next event.
///
/// The gate does not notice a changed [sessionId] or [reads] under the same
/// State: key it by the session (`ValueKey(sessionId)`) wherever one screen
/// could be handed another session.
class GameSessionGate extends ConsumerStatefulWidget {
  const GameSessionGate({
    super.key,
    required this.sessionId,
    required this.reads,
    this.retryAlso = const [],
    this.live,
    required this.signedIn,
    required this.loading,
    required this.signIn,
    required this.error,
    required this.builder,
  });

  /// What a write is marked under (markGameWriteLanded) and, by default,
  /// whose live events drop [reads]: a session's id -- or, for a screen
  /// whose reads are keyed by something else (a journey), that id, with
  /// [live] given.
  final String sessionId;

  /// What tells the gate the game has moved: each change drops [reads].
  /// Null: gameSessionLiveProvider(sessionId).
  final ProviderListenable<AsyncValue<void>>? live;

  /// The cached reads the screen stands on: dropped when the gate opens, on
  /// every live event of the session, and by Try again.
  final List<ProviderOrFamily> reads;

  /// Dropped by Try again as well (the partner's name, the relationship).
  final List<ProviderOrFamily> retryAlso;

  /// False draws [signIn] and nothing else.
  final bool signedIn;

  final WidgetBuilder loading;
  final WidgetBuilder signIn;

  /// [busy] while what failed is being read again.
  final Widget Function(BuildContext context, VoidCallback retry, bool busy)
  error;

  /// The game, built while the gate builds: every [GameGate] call is made
  /// from it, synchronously.
  final Widget Function(BuildContext context, GameGate gate) builder;

  @override
  ConsumerState<GameSessionGate> createState() => _GameSessionGateState();
}

/// What a [GameSessionGate]'s builder reads through.
abstract class GameGate {
  /// [read] under the gate's rule. Loading until it has been read since the
  /// gate opened. Its last data stays through a refresh the player did not
  /// cause, even one that fails. After markGameWriteLanded, a re-read that
  /// fails is the error screen.
  ///
  /// [read] is one of [GameSessionGate.reads], or a provider of a family
  /// listed there (asserted in debug). Its flags are keyed by the
  /// listenable itself: a `.select(...)`, or any object made new each
  /// build, would never settle.
  Widget when<T>(
    ProviderListenable<AsyncValue<T>> read, {
    required Widget Function(T value) data,
  });

  /// A read that does not change with the game: loading and error, no rule.
  Widget plain<T>(AsyncValue<T> read, {required Widget Function(T value) data});

  /// Watches [read] for the gate: a change builds the gate again. For what
  /// [plain] is handed, when it is read inside the builder -- the screen
  /// above's own ref would be subscribed outside the screen's own build.
  ///
  /// Where it sits matters. A watch made only inside a [when] data callback
  /// is closed whenever the gate draws loading or the error, so an
  /// auto-disposed read watched there starts over after an error screen
  /// and Try again. Watch such a read in the screen's own build above
  /// `GameSessionGate(`, or with [watch] at the top of the builder, before
  /// [when].
  T watch<T>(ProviderListenable<T> read);

  /// Drops [GameSessionGate.reads] and [GameSessionGate.retryAlso].
  void retry();
}

/// Per read: [settled] once read since the gate opened, [shown] once that
/// brought data since the last write landed.
class _ReadFlags {
  bool settled = false;
  bool shown = false;
}

class _GameSessionGateState extends ConsumerState<GameSessionGate>
    implements GameGate {
  /// Keyed by the read itself: a family's provider for one argument is
  /// equal to itself however often it is made.
  final Map<ProviderListenable<Object?>, _ReadFlags> _flags = {};

  /// The reads have been dropped since the gate opened. Until then the
  /// builder is not called: no read is watched, so none is settled on the
  /// last visit's value, and a cold open asks once.
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    // Every read is kept for the app run, and the live update only reaches
    // a screen that is there: opened again, the game is read again, or the
    // player meets where it stood when they left. After the first frame,
    // never while the tree is building: another gate mounted over the same
    // read would be marked to build in the middle of a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _dropReads();
      setState(() => _asked = true);
    });
  }

  void _dropReads() {
    for (final read in widget.reads) {
      ref.invalidate(read);
    }
  }

  @override
  void retry() {
    // A failed read is kept for the rest of the app run: Try again drops
    // every read the screen stands on, and what they are read through.
    _dropReads();
    for (final read in widget.retryAlso) {
      ref.invalidate(read);
    }
  }

  @override
  T watch<T>(ProviderListenable<T> read) => ref.watch(read);

  @override
  Widget when<T>(
    ProviderListenable<AsyncValue<T>> read, {
    required Widget Function(T value) data,
  }) {
    assert(
      _isARead(read),
      'GameGate.when was handed $read, which is not among the gate\'s reads '
      '(nor a provider of a family among them): it would not be read again '
      'when the gate opens, on a live event, or by Try again.',
    );
    final value = ref.watch(read);
    final flags = _flags.putIfAbsent(read, _ReadFlags.new);
    if (!value.isLoading) {
      flags.settled = true;
      if (!value.hasError) flags.shown = true;
    }
    return value.when(
      // Riverpod keeps the last value while a read is redone: until the
      // gate's first read of it is in, that is the last visit's game.
      skipLoadingOnRefresh: flags.settled,
      skipError: flags.shown,
      loading: () => widget.loading(context),
      error: (_, __) => _error(value),
      data: data,
    );
  }

  /// [read] is listed, or its family is. Anything else (a `.select`, a
  /// listenable made in build) is not a read the gate drops.
  bool _isARead(ProviderListenable<Object?> read) {
    if (read is! ProviderBase<Object?>) return false;
    return widget.reads.contains(read) || widget.reads.contains(read.from);
  }

  @override
  Widget plain<T>(
    AsyncValue<T> read, {
    required Widget Function(T value) data,
  }) {
    return read.when(
      loading: () => widget.loading(context),
      error: (_, __) => _error(read),
      data: data,
    );
  }

  /// Busy while the read that failed is being read again: `when` stays on
  /// the error until it settles, and a second failure would otherwise look
  /// like a button that did nothing.
  Widget _error(AsyncValue<Object?> read) =>
      widget.error(context, retry, read.isLoading);

  @override
  Widget build(BuildContext context) {
    final sessionId = widget.sessionId;
    // Reads the game again whenever the partner acts. Without it, a player
    // waiting on their turn saw nothing until they tapped something --
    // which in a turn-based game is most of the time.
    final live = widget.live;
    if (live == null) {
      ref.listen(gameSessionLiveProvider(sessionId), (_, _) => _dropReads());
      ref.watch(gameSessionLiveProvider(sessionId));
    } else {
      ref.listen(live, (_, _) => _dropReads());
      ref.watch(live);
    }
    // A write of the player's worked and the game is being read again
    // because of it: until that read has landed, a failure of it is the
    // error screen with Try again, not the screen the write was made from
    // with its controls given back (they would act on a game that has moved
    // on). The last screen is kept only over refreshes the player did not
    // cause.
    ref.listen(gameWriteLandedProvider(sessionId), (_, _) {
      for (final flags in _flags.values) {
        flags.shown = false;
      }
    });

    if (!widget.signedIn) return widget.signIn(context);
    if (!_asked) return widget.loading(context);
    return widget.builder(context, this);
  }
}
