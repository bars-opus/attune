import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/state/snakes_provider.dart'
    show snakesGatewayProvider;
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A game's invitation, in either of its faces: to the partner it was sent
/// to (Join the game, Not now), and to the player who sent it (Cancel
/// invitation). No board (decision 29).
///
/// Drawn by the session router on the reading it stands on, and never
/// navigates forward: a write that worked has the game read again, and the
/// router draws what the game now is. Not now and Cancel invitation are sent
/// only for a game still invited (snakesDeclineWhile): one that worked
/// leaves by the game's own route; one that found the game had moved sends
/// nothing, and the game is drawn from that check's own read.
class SnakesInvitationScreen extends ConsumerStatefulWidget {
  const SnakesInvitationScreen({
    super.key,
    required this.reading,
    required this.sent,
    this.partnerName,
  });

  /// The game as last read; its session is not null.
  final SnakesReading reading;

  /// True: the viewer sent it. Decided from the reading by whoever draws
  /// this (snakesStepFor), never from an account id kept on the phone.
  final bool sent;

  /// Null: "your partner".
  final String? partnerName;

  @override
  ConsumerState<SnakesInvitationScreen> createState() =>
      _SnakesInvitationScreenState();
}

/// The control whose write was tapped last.
enum _Write { join, decline }

class _SnakesInvitationScreenState extends ConsumerState<SnakesInvitationScreen>
    with GameWriteGates<SnakesInvitationScreen> {
  String get _sessionId => widget.reading.session!.sessionId;

  bool _rereading() => snakesRereading(
    ProviderScope.containerOf(context, listen: false),
    _sessionId,
  );

  /// Join the game. Once it went through, until the game has been read
  /// again with data, nothing here takes a tap.
  late final GameWriteGate _join = writeGate(rereading: _rereading);

  /// Not now and Cancel invitation: the one guarded decline of either face.
  late final GameWriteGate _decline = writeGate(rereading: _rereading);

  _Write? _last;

  /// The landing page's Join failed just before this opened: its failure
  /// line is shown from the first frame, until a write is tried here. Only
  /// on the received face: the sender has no Join (on one phone shared by
  /// both accounts the flag may be the other account's), so the sent face
  /// neither shows it nor clears it.
  bool _joinFailedBefore = false;

  @override
  void initState() {
    super.initState();
    final joinFailed = snakesJoinFailedProvider(_sessionId);
    if (widget.sent || !ref.read(joinFailed)) return;
    _joinFailedBefore = true;
    _last = _Write.join;
    final container = ProviderScope.containerOf(context, listen: false);
    // Said once: cleared after this frame, never while the tree is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(joinFailed.notifier).state = false;
    });
  }

  /// Any gate of the screen quiet: no handler runs.
  bool get _quiet => _join.quiet || _decline.quiet;

  Future<void> _joinGame() async {
    // Either gate quiet refuses this one too: Join and Not now tapped in one
    // frame write once (the other button is disabled only at the next build).
    if (_quiet) return;
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(snakesGatewayProvider);
    _last = _Write.join;
    _joinFailedBefore = false;
    await _join.run(() async {
      try {
        await gateway.acceptSession(sessionId);
      } on SnakesApiError catch (error) {
        // The game has moved on (joined already, cancelled, lapsed): not a
        // failure. It is read again and shows where it now is.
        if (!snakesRefusalIsNews(error.code)) rethrow;
      }
      // The last step, synchronously: the game is read again.
      snakesWriteLanded(container, sessionId);
    }, control: _Write.join);
  }

  /// Not now, and Cancel invitation: sent only for a game still invited.
  /// Declined, the player is taken back where they came from; the game no
  /// longer an invitation, nothing was sent and it is drawn as it now is.
  Future<void> _declineGame() async {
    // Either gate quiet refuses this one too (see _joinGame).
    if (_quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    _last = _Write.decline;
    _joinFailedBefore = false;
    var moved = false;
    final declined = await _decline.run(() async {
      final now = await snakesDeclineWhile(
        container,
        sessionId,
        status: 'invited',
      );
      if (now == null) return;
      // No longer an invitation (the partner joined, it was cancelled or
      // lapsed): nothing was sent. The last step, synchronously: the screen
      // that is true is drawn from the check's own read, and nothing is
      // said. The standing is dropped with it.
      moved = true;
      snakesWriteLanded(container, sessionId, reply: now);
    }, control: _Write.decline);
    // Failed: said in place, and nothing is read again. Moved: drawn.
    if (!declined || moved) return;
    // Where the couple stands has changed: dropped before leaving.
    container.invalidate(snakesStandingProvider);
    void reread() => snakesWriteLanded(container, sessionId);
    if (!mounted) {
      reread();
      return;
    }
    // Decided now, from the game's own route, with nothing awaited: a sheet
    // opened over the screen while the write ran is closed, never taken
    // for the way back. With nowhere to go back to, the game is read again
    // and shows that it has ended.
    leaveGameByItsRoute(context, reread: reread);
  }

  @override
  Widget build(BuildContext context) {
    return widget.sent ? _sentFace() : _receivedFace();
  }

  bool get _failed =>
      _last == _Write.join
          ? _join.failed || _joinFailedBefore
          : _last == _Write.decline && _decline.failed;

  String get _failureText =>
      _last == _Write.join ? SnakesStrings.joinFailed : GameStrings.notThrough;

  bool get _declining => _decline.busy != null || _decline.written;

  Widget _receivedFace() {
    final quiet = _quiet;
    return SnakesScaffold(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Join is the primary and shows its own ring; Not now's is here.
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GamePrimaryButton(
            label: SnakesStrings.join,
            // In, and the game being read again: it is on its way.
            busy: _join.busy != null || _join.written,
            onTap: quiet ? null : _joinGame,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: SnakesStrings.notNow,
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
      child: GameMessage(
        icon: snakesGame.icon,
        title: SnakesStrings.invitationTitle(widget.partnerName),
        message: SnakesStrings.invitationBody,
      ),
    );
  }

  Widget _sentFace() {
    final quiet = _quiet;
    return SnakesScaffold(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cancel invitation is the quieter button: the ring is here.
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GameSecondaryButton(
            label: SnakesStrings.cancelInvitation,
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
      child: GameMessage(
        icon: Icons.send_rounded,
        title: SnakesStrings.sentTitle(widget.partnerName),
        message: SnakesStrings.sentBody(widget.partnerName),
        below: const GameWaitingMark(),
      ),
    );
  }
}
