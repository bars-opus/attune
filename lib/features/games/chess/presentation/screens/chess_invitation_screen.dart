import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/state/chess_provider.dart'
    show chessGatewayProvider;
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A chess invitation, in either of its faces: to the partner it was sent
/// to (Join, Not now), and to the player who sent it (Cancel invitation).
/// As SnakesInvitationScreen, on the shared [GameInviteScreen], with the
/// facts that matter before a first move: who plays White, no clock, and
/// that the board shows where each piece can go.
///
/// Drawn by the session router on the reading it stands on, and never
/// navigates forward: a write that worked has the game read again, and the
/// router draws what the game now is. Join goes through chess's own accept
/// (`chess_accept_session`). Not now and Cancel invitation are sent only
/// for a game still invited (chessEndWhile): one that worked leaves by the
/// game's own route; one that found the game had moved ends nothing, and
/// the game is drawn as that read found it.
class ChessInvitationScreen extends ConsumerStatefulWidget {
  const ChessInvitationScreen({
    super.key,
    required this.reading,
    required this.sent,
    this.partnerName,
  });

  /// The game as last read; its session is not null.
  final ChessReading reading;

  /// True: the viewer sent it. Decided from the reading by whoever draws
  /// this (chessStepFor), never from an account id kept on the phone.
  final bool sent;

  /// Null: "your partner".
  final String? partnerName;

  @override
  ConsumerState<ChessInvitationScreen> createState() =>
      _ChessInvitationScreenState();
}

/// The control whose write was tapped last.
enum _Write { join, decline }

class _ChessInvitationScreenState extends ConsumerState<ChessInvitationScreen>
    with GameWriteGates<ChessInvitationScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  String get _sessionId => widget.reading.session!.sessionId;

  bool _rereading() => chessRereading(
    ProviderScope.containerOf(context, listen: false),
    _sessionId,
  );

  /// Join. Once it went through, until the game has been read again with
  /// data, nothing here takes a tap.
  late final GameWriteGate _join = writeGate(rereading: _rereading);

  /// Not now and Cancel invitation: the one guarded decline of either face.
  late final GameWriteGate _decline = writeGate(rereading: _rereading);

  _Write? _last;

  /// The landing page's Join failed just before this opened: its failure
  /// line is shown from the first frame, until a write is tried here. Only
  /// on the received face (see SnakesInvitationScreen).
  bool _joinFailedBefore = false;

  @override
  void initState() {
    super.initState();
    final joinFailed = chessJoinFailedProvider(_sessionId);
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
    // frame write once.
    if (_quiet) return;
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(chessGatewayProvider);
    _last = _Write.join;
    _joinFailedBefore = false;
    await _join.run(() async {
      try {
        // chess_accept_session: White to move once it is in.
        await gateway.acceptSession(sessionId);
      } on ChessApiError catch (error) {
        // The game has moved on (joined already, cancelled, lapsed): not a
        // failure. It is read again and shows where it now is.
        if (!chessRefusalIsNews(error.code) &&
            error.code != 'NOT_FOUND' &&
            error.code != 'FORBIDDEN') {
          rethrow;
        }
      }
      // The last step, synchronously: the game is read again.
      chessWriteLanded(container, sessionId);
    }, control: _Write.join);
  }

  /// Not now, and Cancel invitation: sent only for a game still invited.
  Future<void> _declineGame() async {
    if (_quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    _last = _Write.decline;
    _joinFailedBefore = false;
    var moved = false;
    final declined = await _decline.run(() async {
      // Landed: marked and read again. News (the partner joined, it was
      // cancelled or lapsed): the game as just read is handed to the read,
      // and returned; nothing was ended and nothing is said.
      final now = await chessEndWhile(container, sessionId, status: 'invited');
      if (now != null) moved = true;
    }, control: _Write.decline);
    // Failed: said in place, and nothing is read again. Moved: drawn.
    if (!declined || moved || !mounted) return;
    // Decided now, from the game's own route, with nothing awaited. With
    // nowhere to go back to, the game was already read again by
    // chessEndWhile and shows that it has ended.
    leaveGameByItsRoute(context, reread: () {});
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
      _last == _Write.join ? ChessStrings.joinFailed(l) : GameText.notThrough(l);

  bool get _declining => _decline.busy != null || _decline.written;

  /// Who plays White, no clock, and the board's help: the same on both
  /// faces, worked out from the reading.
  List<GameInviteFact> get _facts {
    final session = widget.reading.session!;
    final white =
        chessSideOf(session, widget.reading.viewerId) == ChessSide.white;
    return [
      (
        icon: Icons.flag_outlined,
        label:
            white
                ? ChessStrings.inviteYouAreWhite(l)
                : ChessStrings.inviteYouAreBlack(l, widget.partnerName),
      ),
      (icon: Icons.timer_off_outlined, label: ChessStrings.inviteNoClock(l)),
      (icon: Icons.touch_app_outlined, label: ChessStrings.inviteShowsMoves(l)),
    ];
  }

  Widget _receivedFace() {
    final quiet = _quiet;
    return GameInviteScreen(
      definition: chessGame,
      status: ChessStrings.inviteWaitingForYou(l),
      heading: ChessStrings.inviteHeading(l, widget.partnerName),
      facts: _facts,
      note: ChessStrings.inviteNote(l),
      actions: Column(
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
            label: ChessStrings.join(l),
            // In, and the game being read again: it is on its way.
            busy: _join.busy != null || _join.written,
            onTap: quiet ? null : _joinGame,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: ChessStrings.notNow(l),
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
    );
  }

  Widget _sentFace() {
    final quiet = _quiet;
    return GameInviteScreen(
      definition: chessGame,
      status: ChessStrings.captionInvitationSent(l),
      heading: ChessStrings.inviteSentHeading(l, widget.partnerName),
      facts: _facts,
      note: ChessStrings.inviteNote(l),
      actions: Column(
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
            label: ChessStrings.cancelInvitation(l),
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
    );
  }
}
