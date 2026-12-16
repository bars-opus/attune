import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/domain/chess_touch.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/state/chess_prefs.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_game_ui.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_moves_sheet.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_pieces_sheet.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_promotion_picker.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_sent_tick.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The board in play, on either side's move: the partner's row, the board
/// from the viewer's side, the viewer's row, whose move it is, and one line
/// under it.
///
/// Drawn by the session router on the reading it stands on, and kept across
/// a change of move. A move is picked by two taps (chessTouch) and sent
/// through one write gate: the piece is shown moving at once, and the board
/// takes no tap until the write is over -- and, after a move the server
/// already had or refused as news, until the game is handed in again with
/// data (lesson 2). A failure in place puts the piece back and says so,
/// for as long as the position it was true of is on the board.
///
/// A draw (Decision 9): Offer a draw under the status line while the game
/// is active, no offer is open and two half-moves have been played since
/// the last; my open offer said in its place; the partner's above the
/// rows, with Accept the draw and Keep playing. Each draw write goes
/// through the same write gate as a move, so every control is quiet while
/// one is out.
///
/// Teaching (Task 17): a touch that does nothing -- a move that is not
/// allowed, a piece with nowhere to go, the partner's piece, a touch on the
/// partner's move -- says why in the line under the status sentence, for as
/// long as the position and the piece picked up it was true of stand. A
/// refused move also sounds wrong and shakes the piece. "Show where pieces
/// can go" off draws no dots or rings. The school button opens How the
/// pieces move, and a first game walks through the board (GameCoach),
/// replayed by the settings sheet's How to play.
///
/// The partner's move (Task 18), as Snakes replays a roll: when a reading's
/// newest move is the partner's and this account has not been shown it in
/// this app run, the board shows the position before it, waits
/// ChessTiming.replayLead, slides the piece (ChessTiming.move), then shows
/// the game as it is and says the move in the line under the status
/// sentence, read aloud. Only the newest move; once per move per app run
/// (ChessWatched, noted as it begins); a tap on the board ends it at its
/// end; under Reduce Motion it is at its end at once. A reading handed in
/// meanwhile waits for its end. My own move, and a game already over when
/// the screen opens (Review Focus 12), are never replayed. Castling slides
/// the rook with the king. See the moves opens the move list.
///
/// The board's entrance (owner 2026-12-15), as Snakes' board landing: when
/// the screen opens on a game in play the board arrives (ChessBoardIntro:
/// the frame, the squares in a wave, the pieces set down where they stand,
/// then the marks). Once per opening -- never again on a move, a new
/// reading or a sheet closed -- and not at all under Reduce Motion. The
/// squares are named and take a tap from its first frame: a touch on the
/// board ends it at once and is the touch it would have been. The
/// partner's move to replay waits for its end (the pieces arrive where
/// they stood before that move); a move arriving live ends it.
///
/// As SnakesPlayScreen. Task 19 adds the sounds.
class ChessPlayScreen extends ConsumerStatefulWidget {
  const ChessPlayScreen({
    super.key,
    required this.reading,
    this.partnerName,
    this.partnerNameSettled = true,
    this.leaving = false,
    this.leaveFailed = false,
    this.onEndingShown,
  });

  /// The session is not null and the viewer a member. Active -- or
  /// completed, while the last move is shown.
  final ChessReading reading;

  /// Null: "your partner".
  final String? partnerName;

  /// The partner's name has been read (or could not be): until then a
  /// sentence that names them is drawn with the name as it is, and read
  /// aloud only once it is known.
  final bool partnerNameSettled;

  /// A leave is being sent: nothing here takes a touch.
  final bool leaving;

  /// The last leave failed: said in the line.
  final bool leaveFailed;

  /// The game is over and nothing of it is left to show. Called once.
  final VoidCallback? onEndingShown;

  /// The status sentence, the partner's row and the viewer's row, for
  /// tests.
  static const Key statusKey = ValueKey('chess-status');
  static const Key partnerRowKey = ValueKey('chess-row-partner');
  static const Key myRowKey = ValueKey('chess-row-mine');

  /// The line under the status sentence when it says why a touch did
  /// nothing, for tests.
  static const Key teachKey = ValueKey('chess-teach');

  /// The line under the status sentence when it says the partner's
  /// replayed move, for tests.
  static const Key sentenceKey = ValueKey('chess-move-sentence');

  /// The partner's open draw offer's sentence, for tests.
  static const Key theirOfferKey = ValueKey('chess-their-offer');

  @override
  ConsumerState<ChessPlayScreen> createState() => _ChessPlayScreenState();
}

/// How many times the play screen has replayed a game's moves to count
/// the captured pieces. For tests (review M8).
@visibleForTesting
int chessCapturedReplays = 0;

/// The viewer's move as it is shown while it is sent: [before] with the
/// piece crossing, then [after]. [from] is the reading it was sent from;
/// [over] once the write has come back.
class _Pending {
  _Pending({
    required this.move,
    required this.before,
    required this.after,
    required this.from,
  });

  final ChessMove move;
  final ChessPosition before, after;
  final ChessReading from;
  bool over = false;

  /// Its sound has played (as it landed): never twice.
  bool sounded = false;
}

/// The partner's newest move being replayed: [before] for the lead, then
/// the piece crossing. [leadShare] is the lead's part of the controller's
/// run, 0 to 1; [fenAfter] the position it leaves, which its sentence is
/// true of; [givesCheck] whether it gives check.
class _Replay {
  const _Replay({
    required this.move,
    required this.before,
    required this.fenAfter,
    required this.givesCheck,
    required this.leadShare,
  });

  final ChessMove move;
  final ChessPosition before;
  final String fenAfter;
  final bool givesCheck;
  final double leadShare;
}

/// A write of this screen: what [GameWriteGate.busy] holds, and what a
/// failure line is about.
enum _Write { move, offer, accept, decline }

/// The tutorial's game type: its seen flag (GameCoachStore).
const String _coachGame = 'chess';

/// A refused move's shake of the piece picked up. A movement: through
/// GameMotion.of, none under Reduce Motion.
const Duration _shakeLength = Duration(milliseconds: 300);

class _ChessPlayScreenState extends ConsumerState<ChessPlayScreen>
    with
        TickerProviderStateMixin,
        GameWriteGates<ChessPlayScreen>,
        GameCoachReplay<ChessPlayScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// The piece picked up, and the position it was picked up on: a change
  /// of position drops it.
  int? _selected;
  String? _selectedOn;

  /// The viewer's move being sent and shown. Null: the reading's position.
  _Pending? _pending;

  /// The piece crossing the board: ChessTiming.move, at its end at once
  /// under Reduce Motion.
  late final AnimationController _slide = AnimationController(vsync: this)
    ..addStatusListener(_onSlide);

  /// Every write: the move and the draw's. Quiet while one is sent; after
  /// a move the server already had or refused as news, and after a draw
  /// write that worked, until the game is handed in again with data.
  late final GameWriteGate _gate = writeGate(
    rereading: () => _awaitingData,
  );

  /// The move landed and the game is being read again: only a reading
  /// handed in that is not [_movedOn] clears it.
  bool _awaitingData = false;

  /// The position on which the partner kept playing past my draw offer.
  String? _declinedOn;
  ChessReading? _movedOn;

  /// The move came back unsure (it may not have been made): its ply and
  /// the position it was sent on, until the game is handed in again. Then,
  /// if the game is still at that ply, [_notSentOn] says so (review M2).
  ({int ply, String fen})? _unsure;
  String? _notSentOn;

  /// An offer that crossed the partner's move came back as news: the
  /// position it was refused on, said while it stands (review M4).
  String? _offerStaleOn;

  /// The position (FEN) each failure line was true of: said only while it
  /// is still the position. [_failedWrite]: which write it was.
  String? _failedOn;
  _Write? _failedWrite;
  String? _leaveFailedOn;

  /// Why the last touch did nothing, and the position (FEN) and the piece
  /// picked up it was true of: said only while both still stand, and gone
  /// at the next touch.
  String? _teach;
  String? _teachOn;
  int? _teachFor;

  /// The piece picked up shaking after a refused move.
  late final AnimationController _shake = AnimationController(vsync: this);

  /// The status sentence shaking: a touch while it is the partner's move
  /// (owner 2026-12-15: a shake, not the sentence said again).
  late final AnimationController _statusShake = AnimationController(
    vsync: this,
  );

  /// The partner's move being replayed, and its run: the lead, then the
  /// slide. Null: none.
  _Replay? _replay;
  late final AnimationController _replaying = AnimationController(
    vsync: this,
  )..addStatusListener(_onReplay);

  /// The board's entrance as the game opens (owner 2026-12-15): see
  /// [ChessBoardIntro]. Run once, on opening; at its end at once under
  /// Reduce Motion, and for a game already over.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: ChessBoardIntro.length,
  )..addStatusListener(_onIntro);

  /// The opening's replay, held until the board has arrived: no piece
  /// crosses a board still coming in.
  bool _replayHeld = false;

  /// The newest ply this screen has begun to show.
  int _seenPly = 0;

  /// Check's bell, ChessTiming.checkAfter after the move's knock.
  Timer? _checkBell;

  /// The last replayed move, and the position (FEN) it is true of: said
  /// under the status sentence while that position stands, in the
  /// partner's name as it is now. [_sayReplayed]: not yet read aloud (it
  /// waits for the partner's name).
  _Replay? _said;
  String? _sentenceOn;
  bool _sayReplayed = false;

  /// [replay] in one sentence, in the partner's name as it is now.
  String _sentenceOf(_Replay replay) => ChessStrings.moveSentence(l, 
    replay.before,
    replay.move,
    mine: false,
    name: widget.partnerName,
    givesCheck: replay.givesCheck,
  );

  /// What the tutorial points at.
  final GlobalKey _boardKey = GlobalKey();
  final GlobalKey _statusSlotKey = GlobalKey();
  final GlobalKey _piecesKey = GlobalKey();

  /// The first reading has been met.
  bool _opened = false;

  /// onEndingShown has been scheduled: never twice.
  bool _endingScheduled = false;

  String get _fen => widget.reading.session!.fen;

  /// The captured pieces, worked out once per position: chessCaptured
  /// replays every stored move, and this screen builds on every tap
  /// (review M8).
  ({String sessionId, int ply, String fen})? _capturedFor;
  ({List<ChessKind> byWhite, List<ChessKind> byBlack})? _captured;

  ({List<ChessKind> byWhite, List<ChessKind> byBlack}) _capturedOf(
    ChessSession session,
  ) {
    final key = (
      sessionId: session.sessionId,
      ply: session.ply,
      fen: session.fen,
    );
    final held = _captured;
    if (held != null && _capturedFor == key) return held;
    chessCapturedReplays++;
    _capturedFor = key;
    return _captured = chessCaptured(session);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // The board arrives, once. Not under Reduce Motion, and not for a game
    // already over (the result takes this screen's place after its frame).
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.reading.session?.status != 'active') {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
    // Drawn anew over a leave that failed: said while the position stands.
    if (widget.leaveFailed) _leaveFailedOn = _fen;
    _consider(widget.reading, opening: true);
    _maybeEnd();
  }

  @override
  void didUpdateWidget(ChessPlayScreen old) {
    // Before the gates are settled: a reading that is not the one the move
    // came back on is the game back with data.
    if (_awaitingData && !identical(widget.reading, _movedOn)) {
      _awaitingData = false;
      final unsure = _unsure;
      _unsure = null;
      if (unsure != null && widget.reading.session?.ply == unsure.ply) {
        _notSentOn = unsure.fen;
      }
    }
    super.didUpdateWidget(old);
    if (widget.leaveFailed && !old.leaveFailed) _leaveFailedOn = _fen;
    // My open offer closed with the game still on: the partner kept
    // playing (Keep playing, or a move). Said while that position stands.
    final was = old.reading.session;
    final now = widget.reading.session;
    if (was != null &&
        now != null &&
        was.drawOfferedBy == widget.reading.viewerId &&
        now.drawOfferedBy == null &&
        now.status == 'active') {
      _declinedOn = now.fen;
    }
    _consider(widget.reading, opening: false);
    _sayReplayedMove();
    _maybeDrop();
    _maybeEnd();
  }

  /// The board has arrived (or the entrance was ended by a touch or a
  /// move): the replay that waited for it begins.
  void _onIntro(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    if (!_replayHeld) return;
    _replayHeld = false;
    if (_replay != null) _replaying.forward(from: 0);
  }

  /// The entrance at its end now, and what waited on it begun.
  void _skipIntro() {
    if (_intro.isAnimating) _intro.value = 1;
  }

  @override
  void dispose() {
    _replayHeld = false;
    _intro.dispose();
    _slide.dispose();
    _shake.dispose();
    _statusShake.dispose();
    _replaying.dispose();
    _checkBell?.cancel();
    super.dispose();
  }

  // ---- The partner's move, replayed.

  /// What to do about [reading]'s newest move. A replay running: nothing
  /// now; asked again when it ends.
  void _consider(ChessReading reading, {required bool opening}) {
    if (_replay != null) return;
    final session = reading.session;
    final account = reading.viewerId;
    if (session == null || !chessIsMember(session, account)) return;
    if (session.moves.isEmpty) return;
    final newest = session.moves.last;
    if (newest.ply <= _seenPly) return;
    _seenPly = newest.ply;
    // Noted as it begins: left mid-replay, it is not replayed again.
    final watched = ref.read(chessWatchedProvider);
    final through = watched.through(account, session.sessionId);
    watched.note(account, session.sessionId, newest.ply);
    // My own move is never replayed; on opening, nor is a move this account
    // was already shown, or a game already over (Review Focus 12).
    if (newest.playerId == account) return;
    if (opening && (newest.ply <= through || session.status != 'active')) {
      return;
    }
    final ChessPosition before;
    final ChessMove? move;
    try {
      before = chessPositionBefore(session, newest.ply);
      move = chessMoveFromUci(before, newest.uci);
    } on Object {
      return;
    }
    if (move == null) return;
    final lead = GameMotion.of(context, ChessTiming.replayLead);
    final length = GameMotion.of(context, ChessTiming.move);
    final total = lead + length;
    final replay = _Replay(
      move: move,
      before: before,
      fenAfter: newest.fenAfter,
      givesCheck: chessInCheck(chessPlay(before, move)),
      leadShare:
          total == Duration.zero
              ? 0
              : lead.inMicroseconds / total.inMicroseconds,
    );
    if (total == Duration.zero) {
      // Reduce Motion: at its end at once.
      _replayEnded(replay);
      return;
    }
    setState(() {
      _replay = replay;
      _selected = null;
    });
    _replaying.duration = total;
    // The opening's replay waits while the board arrives; the entrance's
    // end, or a tap that ends it, begins it. A move that arrives live
    // while the board is still coming in does not wait: it ends the
    // entrance and plays.
    if (opening && _intro.isAnimating) {
      _replayHeld = true;
    } else {
      _skipIntro();
      _replaying.forward(from: 0);
    }
  }

  void _onReplay(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    final replay = _replay;
    if (replay != null) _replayEnded(replay);
  }

  /// A tap on the board while the partner's move replays: at its end now.
  void _finishReplay() {
    // While the board arrives, a tap ends the entrance instead: the replay
    // that waited for it begins.
    if (_intro.isAnimating) {
      _skipIntro();
      return;
    }
    final replay = _replay;
    if (replay == null) return;
    _replaying.stop();
    _replayEnded(replay);
  }

  /// The game as it is, and the move said: in the line and aloud. Then a
  /// reading handed in meanwhile is looked at, and the ending.
  void _replayEnded(_Replay replay) {
    setState(() {
      _replay = null;
      _said = replay;
      _sentenceOn = replay.fenAfter;
      _sayReplayed = true;
    });
    // Landed: it sounds as a live move does.
    _sound(replay.before, replay.move);
    _sayReplayedMove();
    _consider(widget.reading, opening: false);
    _maybeEnd();
  }

  /// The replayed move read aloud once, after the frame, in the partner's
  /// name: while the name is still being read it waits (didUpdateWidget
  /// asks again), so it is never said as "Your partner" and then shown as
  /// the name.
  void _sayReplayedMove() {
    if (!_sayReplayed || !widget.partnerNameSettled) return;
    final replay = _said;
    _sayReplayed = false;
    if (replay == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_said, replay)) return;
      if (_sentenceOn != _fen) return;
      unawaited(
        SemanticsService.announce(
          _sentenceOf(replay),
          Directionality.of(context),
        ),
      );
    });
  }

  // ---- The move shown, and the ending.

  void _onSlide(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _landed();
    setState(() {});
    _maybeDrop();
    _maybeEnd();
  }

  /// The move sent is shown to its end and the write is over: once the
  /// game handed in is not the one it was sent from, the board shows that.
  void _maybeDrop() {
    final pending = _pending;
    if (pending == null || !pending.over || _slide.isAnimating) return;
    if (identical(widget.reading, pending.from)) return;
    setState(() => _pending = null);
  }

  /// The game is over and its last move shown to its end: onEndingShown,
  /// once, after the frame.
  void _maybeEnd() {
    if (_endingScheduled ||
        _pending != null ||
        _slide.isAnimating ||
        _replay != null) {
      return;
    }
    final session = widget.reading.session;
    if (session == null || session.status != 'completed') return;
    _endingScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onEndingShown?.call();
    });
  }

  // ---- A touch.

  /// The piece picked up, if it is still on the position it was picked up
  /// on.
  int? get _selectedNow => _selectedOn == _fen ? _selected : null;

  void _onSquare(int square) {
    // A touch while the board arrives ends the entrance, and is then the
    // touch it would have been: every square is already where it will be.
    _skipIntro();
    if (_gate.quiet || widget.leaving || _pending != null) return;
    final reading = widget.reading;
    final session = reading.session!;
    final ChessPosition position;
    try {
      position = chessPositionOf(session);
    } on FormatException {
      return;
    }
    final touch = chessTouch(
      position: position,
      viewer: chessSideOf(session, reading.viewerId),
      canMove: chessCanMove(reading),
      selected: _selectedNow,
      square: square,
    );
    // Whatever this touch does, the last one's sentence goes.
    String? teach;
    final name = widget.partnerName;
    switch (touch) {
      case ChessTouchSelect(:final square, :final moves):
        ref.read(gameFeedbackProvider).fire(GameEvent.tap);
        if (moves.isEmpty) {
          teach = ChessStrings.nowhereToGo(l, 
            position.at(square)!.kind,
            inCheck: _checkedKing(position) != null,
          );
        }
        setState(() {
          _selected = square;
          _selectedOn = session.fen;
        });
      case ChessTouchClear():
        setState(() => _selected = null);
      case ChessTouchMove():
        _send(touch, position);
      // The piece stays picked up, and shakes.
      case ChessTouchRefuse(:final reason, :final piece):
        ref.read(gameFeedbackProvider).fire(GameEvent.wrong);
        teach = ChessStrings.refusal(l, reason, piece);
        _shakePiece();
      case ChessTouchPartnersPiece():
        teach = ChessStrings.partnersPiece(l, name);
      case ChessTouchPartnersMove():
        // The status already says whose move it is: it shakes.
        ref.read(gameFeedbackProvider).fire(GameEvent.wrong);
        _shakeStatus();
    }
    _say(teach, session.fen);
  }

  /// [text] in the line under the status sentence, for [fen] and the piece
  /// picked up now, and told to a screen reader; null clears it.
  void _say(String? text, String fen) {
    setState(() {
      _teach = text;
      _teachOn = fen;
      _teachFor = _selectedNow;
    });
    if (text == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _teach != text) return;
      unawaited(SemanticsService.announce(text, Directionality.of(context)));
    });
  }

  /// The status sentence shakes once: not under Reduce Motion.
  void _shakeStatus() {
    final length = GameMotion.of(context, const Duration(milliseconds: 420));
    if (length == Duration.zero) return;
    _statusShake.duration = length;
    _statusShake.forward(from: 0);
  }

  /// The piece picked up shakes once: not under Reduce Motion.
  void _shakePiece() {
    final length = GameMotion.of(context, _shakeLength);
    if (length == Duration.zero) return;
    _shake.duration = length;
    _shake.forward(from: 0);
  }

  /// Sends [touch] from [position], asking for the new piece first when a
  /// pawn reaches the last row: dismissed, nothing is sent and the pawn
  /// stays picked up.
  Future<void> _send(ChessTouchMove touch, ChessPosition position) async {
    final reading = widget.reading;
    final session = reading.session!;
    // Read before the first await: the reply reaches the read even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = session.sessionId;
    final ply = session.ply;
    final sentOn = session.fen;
    _notSentOn = null;
    _offerStaleOn = null;
    var through = false;
    final ok = await _gate.run(control: _Write.move, () async {
      ChessKind? promotion;
      if (touch.needsPromotion) {
        promotion = await showChessPromotionPicker(
          context,
          side: position.turn,
        );
        // Dismissed, or the game moved on while it was open. A refresh
        // that changed nothing (a live event, a resume) hands in a new
        // reading of the same position: the choice stands (review M3).
        final now = mounted ? widget.reading : null;
        if (promotion == null ||
            now == null ||
            now.viewerId != reading.viewerId ||
            now.session?.ply != ply ||
            now.session?.fen != sentOn ||
            !chessCanMove(now)) {
          throw const GameWriteDeclined();
        }
      }
      final move = chessLegalMovesFrom(position, touch.from).firstWhere(
        (move) => move.to == touch.to && move.promotion == promotion,
      );
      _show(move, position, widget.reading);
      final outcome = await sendChessMove(
        container,
        sessionId,
        ply: ply,
        uci: move.uci,
      );
      if (!mounted) return;
      through =
          outcome == ChessSendOutcome.folded ||
          outcome == ChessSendOutcome.known;
      _awaitingData =
          outcome == ChessSendOutcome.rereading ||
          outcome == ChessSendOutcome.unsure;
      _unsure =
          outcome == ChessSendOutcome.unsure ? (ply: ply, fen: sentOn) : null;
      _movedOn = widget.reading;
    });
    if (!mounted) return;
    if (ok) {
      _gate.settle();
      // The games' tick over the board (owner 2026-12-15), once the server
      // has the move; never under Reduce Motion (showGameSentTick).
      final over = through ? gameOverlayRectOf(context, _boardKey) : null;
      if (over != null) {
        showGameSentTick(
          context,
          over: over,
          accent: chessTheme.primary,
          label: ChessStrings.moveSent(l),
        );
      }
    } else if (_pending != null) {
      // Failed in place (or declined once shown): the piece goes back,
      // and a check it gave does not ring.
      _slide.stop();
      _checkBell?.cancel();
      setState(() {
        _pending = null;
        if (_gate.failed) {
          _failedOn = sentOn;
          _failedWrite = _Write.move;
        }
      });
    }
    _pending?.over = true;
    _maybeDrop();
    _maybeEnd();
  }

  /// Offer a draw: asked first (the shell's dialog), then sent for the
  /// position on the board. An offer that crossed the partner's move is
  /// refused as news, and the game is shown as it now is.
  Future<void> _offerDraw() {
    final name = widget.partnerName;
    return _drawWrite(_Write.offer, (container, session) async {
      final offer = await askToLeaveGame(
        context,
        theme: chessTheme,
        title: ChessStrings.offerDrawTitle(l, name),
        message: ChessStrings.offerDrawBody(l),
        stayLabel: ChessStrings.declineDraw(l),
        leaveLabel: ChessStrings.offerDraw(l),
      );
      if (!offer || !mounted) throw const GameWriteDeclined();
      final now = await chessOfferDraw(
        container,
        session.sessionId,
        ply: session.ply,
      );
      // Refused as news on another position (STALE_MOVE): no offer was
      // made, and the player is told so.
      final moved = now?.session;
      if (moved != null &&
          moved.status == 'active' &&
          moved.ply != session.ply) {
        _offerStaleOn = moved.fen;
      }
    });
  }

  /// Accept the draw (true) or Keep playing (false), to the partner's
  /// open offer.
  Future<void> _answerDraw(bool accept) => _drawWrite(
    accept ? _Write.accept : _Write.decline,
    (container, session) =>
        chessAnswerDraw(container, session.sessionId, accept: accept),
  );

  /// [write] through the gate, for the position on the board now. Worked
  /// (or news): quiet until the game is handed in again with data. Failed:
  /// said in the line while the position stands.
  Future<void> _drawWrite(
    _Write kind,
    Future<void> Function(ProviderContainer container, ChessSession session)
    write,
  ) async {
    final session = widget.reading.session!;
    // Read before the first await, as a move does.
    final container = ProviderScope.containerOf(context, listen: false);
    final sentOn = session.fen;
    _offerStaleOn = null;
    final ok = await _gate.run(control: kind, () async {
      await write(container, session);
      if (!mounted) return;
      _awaitingData = true;
      _movedOn = widget.reading;
    });
    if (!mounted) return;
    if (ok) {
      _gate.settle();
    } else if (_gate.failed) {
      setState(() {
        _failedOn = sentOn;
        _failedWrite = kind;
      });
    }
  }

  /// [move] shown from [before] at once: crossing the board, or at its end
  /// under Reduce Motion.
  void _show(ChessMove move, ChessPosition before, ChessReading from) {
    setState(() {
      _selected = null;
      _pending = _Pending(
        move: move,
        before: before,
        after: chessPlay(before, move),
        from: from,
      );
    });
    final length = GameMotion.of(context, ChessTiming.move);
    if (length == Duration.zero) {
      _slide.value = 1;
      // At its end at once: landed now (a controller already at 1 tells
      // no listener).
      _landed();
    } else {
      _slide.duration = length;
      _slide.forward(from: 0);
    }
  }

  // ---- The sound of a move.

  /// The viewer's move shown has landed: its sound, once.
  void _landed() {
    final pending = _pending;
    if (pending == null || pending.sounded) return;
    pending.sounded = true;
    _sound(pending.before, pending.move);
  }

  /// [move] from [before] as it lands: a knock (a move, a capture or
  /// castling), a promotion's reveal, and check's bell
  /// ChessTiming.checkAfter later. Sound and Vibration are GameFeedback's.
  void _sound(ChessPosition before, ChessMove move) {
    final feedback = ref.read(gameFeedbackProvider);
    feedback.fire(
      move.isCastle
          ? GameEvent.castle
          : move.isCapture
          ? GameEvent.capture
          : GameEvent.pieceMove,
    );
    if (move.promotion != null) feedback.fire(GameEvent.reveal);
    _checkBell?.cancel();
    _checkBell = null;
    final bool check;
    try {
      check = chessInCheck(chessPlay(before, move));
    } on Object {
      return;
    }
    if (!check) return;
    _checkBell = Timer(ChessTiming.checkAfter, () {
      _checkBell = null;
      if (mounted) feedback.fire(GameEvent.check);
    });
  }

  // ---- Drawing.

  static const TextStyle _nameStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  // The rows sit high on the game's colour, where the muted ink reaches
  // only 3.2:1 (Task 21): the side is said in the full ink, lighter.
  static const TextStyle _sideStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle _statusStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle _teachStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// How tall [lines] lines of [style] are here, at the text scale.
  static double _linesHigh(BuildContext context, TextStyle? style, int lines) {
    final painter = TextPainter(
      text: TextSpan(
        text: List.filled(lines, 'A').join('\n'),
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  static ({int from, int to})? _squaresOf(String uci) {
    try {
      return (
        from: chessSquare(uci.substring(0, 2)),
        to: chessSquare(uci.substring(2, 4)),
      );
    } on Object {
      return null;
    }
  }

  static int? _checkedKing(ChessPosition position) {
    try {
      return chessInCheck(position) ? position.kingOf(position.turn) : null;
    } on StateError {
      return null;
    }
  }

  /// [move] crossing from [before] at [t]: a captured piece fading, and
  /// castling's rook crossing with the king.
  static ChessMovingPiece _movingOf(
    ChessMove move,
    ChessPosition before,
    double t,
  ) {
    ({ChessPiece piece, int square})? fading;
    if (move.isCapture) {
      final square =
          move.isEnPassant
              ? move.to + (before.turn == ChessSide.white ? -8 : 8)
              : move.to;
      final taken = before.at(square);
      if (taken != null) fading = (piece: taken, square: square);
    }
    ({ChessPiece piece, int from, int to})? alongside;
    if (move.isCastle) {
      final from = move.isCastleKingSide ? move.from + 3 : move.from - 4;
      final to = move.isCastleKingSide ? move.from + 1 : move.from - 1;
      final rook = before.at(from);
      if (rook != null) alongside = (piece: rook, from: from, to: to);
    }
    return ChessMovingPiece(
      piece: before.at(move.from)!,
      from: move.from,
      to: move.to,
      t: t,
      fading: fading,
      alongside: alongside,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final reading = widget.reading;
    final session = reading.session!;
    final name = widget.partnerName;
    final ChessPosition held;
    try {
      held = chessPositionOf(session);
    } on FormatException {
      return const ChessStatusScreen(
        icon: Icons.error_outline_rounded,
        title: ChessStrings.somethingWentWrong,
      );
    }
    final viewer = chessSideOf(session, reading.viewerId);
    final active = session.status == 'active';
    final pending = _pending;
    final replay = _replay;
    final takesTouch =
        active &&
        pending == null &&
        replay == null &&
        !_gate.quiet &&
        !widget.leaving;

    // Where the piece picked up can go. "Show where pieces can go" off
    // (Decision 13) draws only the piece picked up; a screen reader still
    // hears where it can go ("Move knight to f3": the switch is visual).
    final selected = pending == null && replay == null ? _selectedNow : null;
    final targets = <int>{};
    final captures = <int>{};
    final mover = selected == null ? null : held.at(selected);
    if (selected != null && mover != null && mover.side == held.turn) {
      for (final move in chessLegalMovesFrom(held, selected)) {
        targets.add(move.to);
        if (move.isCapture) captures.add(move.to);
      }
    }
    final showMoves = ref.watch(chessShowMovesProvider);

    final newest = session.moves.isEmpty ? null : session.moves.last;
    final lastMove =
        pending != null
            ? (from: pending.move.from, to: pending.move.to)
            : newest == null
            ? null
            : _squaresOf(newest.uci);

    // The status sentence, from the position on the board.
    final shown = replay?.before ?? pending?.after ?? held;
    Widget status = const SizedBox.shrink();
    if (active) {
      status = Semantics(
        key: ChessPlayScreen.statusKey,
        container: true,
        liveRegion: true,
        child: AnimatedBuilder(
          animation: _statusShake,
          builder: (context, child) {
            final v = _statusShake.value;
            final dx =
                _statusShake.isAnimating
                    ? 10 * math.sin(v * math.pi * 6) * (1 - v)
                    : 0.0;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Text(
            ChessStrings.status(l, 
              mine: shown.turn == viewer,
              inCheck: _checkedKing(shown) != null,
              name: name,
            ),
            textAlign: TextAlign.center,
            style: _statusStyle,
          ),
        ),
      );
    }

    // The line under it: why the last touch did nothing, or a failure,
    // each while the position it was true of stands.
    final teach = _teach;
    final teachHere =
        teach != null &&
        _teachOn == session.fen &&
        _teachFor == _selectedNow &&
        pending == null;
    final failedHere = _gate.failed && _failedOn == session.fen;
    final tooSoon =
        failedHere &&
        _failedWrite == _Write.offer &&
        _gate.error is ChessApiError &&
        (_gate.error! as ChessApiError).code == 'DRAW_OFFER_TOO_SOON';
    final Widget line;
    if (widget.leaveFailed && _leaveFailedOn == session.fen) {
      line = GameFailureLine(text: ChessStrings.leaveFailed(l));
    } else if (widget.leaving) {
      line = const GameWriteStatus(working: true, failed: false);
    } else if (teachHere) {
      line = Semantics(
        key: ChessPlayScreen.teachKey,
        container: true,
        child: Text(teach, textAlign: TextAlign.center, style: _teachStyle),
      );
    } else if (failedHere) {
      final error = _gate.error;
      final code = error is ChessApiError ? error.code : null;
      line = GameFailureLine(
        text: switch (_failedWrite) {
          _Write.move when code == 'ILLEGAL_MOVE' =>
            ChessStrings.moveNotAccepted(l),
          _Write.move || null => ChessStrings.moveNotSent(l),
          _ when tooSoon => ChessStrings.drawTooSoon(l),
          _ => ChessStrings.drawNotSent(l),
        },
      );
    } else if (_offerStaleOn == session.fen && !_gate.quiet) {
      line = GameFailureLine(text: ChessStrings.drawOfferStale(l));
    } else if (_notSentOn == session.fen && !_gate.quiet) {
      // A move that came back unsure and was not made (review M2).
      line = GameFailureLine(text: ChessStrings.moveNotSent(l));
    } else if (_said != null &&
        _sentenceOn == session.fen &&
        replay == null &&
        pending == null) {
      // The partner's move, replayed: said while its position stands.
      line = Semantics(
        key: ChessPlayScreen.sentenceKey,
        container: true,
        child: Text(
          _sentenceOf(_said!),
          textAlign: TextAlign.center,
          style: _teachStyle,
        ),
      );
    } else {
      line = const SizedBox.shrink();
    }

    final failureStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.35);
    final statusRoom = _linesHigh(context, _statusStyle, 2);
    final lineRoom = _linesHigh(context, failureStyle, 2);
    Widget slot(double room, Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: room),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: child,
      ),
    );

    // While the partner's capture is replayed, it is not counted until it
    // lands (under Reduce Motion it lands at once).
    final captured = _capturedOf(session);
    final landing = replay?.move.captured;
    final replaySide = replay?.before.turn;
    // The two players face each other over the board (owner 2026-12-15):
    // the partner at the top left, you at the top right, each with what
    // they have taken under their name.
    Widget player({required Key key, required bool mine}) {
      final side = mine ? viewer : viewer.other;
      var taken = side == ChessSide.white ? captured.byWhite : captured.byBlack;
      if (landing != null && side == replaySide) {
        final i = taken.lastIndexOf(landing);
        if (i >= 0) taken = [...taken]..removeAt(i);
      }
      final align = mine ? TextAlign.end : TextAlign.start;
      return Semantics(
        key: key,
        container: true,
        excludeSemantics: true,
        label: ChessStrings.playerRow(l, 
          mine: mine,
          side: side,
          taken: taken,
          name: name,
        ),
        child: Column(
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mine ? ChessStrings.you(l) : ChessStrings.partnerRowName(l, name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: align,
              style: _nameStyle,
            ),
            Text(
              ChessStrings.sideName(l, side),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: align,
              style: _sideStyle,
            ),
            if (taken.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                alignment: mine ? WrapAlignment.end : WrapAlignment.start,
                spacing: 1,
                runSpacing: 1,
                children: [
                  for (final kind in taken)
                    ChessPieceMark(
                      piece: ChessPiece(side.other, kind),
                      size: 20,
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    final board = AnimatedBuilder(
      animation: Listenable.merge([_slide, _shake, _replaying]),
      builder: (context, _) {
        final sliding = pending != null && _slide.isAnimating;
        var position =
            pending == null ? held : (sliding ? pending.before : pending.after);
        var marked = lastMove;
        ChessMovingPiece? moving;
        if (replay != null) {
          // The partner's move replayed: the position before it through
          // the lead, then the piece crossing.
          position = replay.before;
          marked = null;
          final v = _replaying.value;
          if (v > replay.leadShare) {
            final t = (v - replay.leadShare) / (1 - replay.leadShare);
            marked = (from: replay.move.from, to: replay.move.to);
            moving = _movingOf(
              replay.move,
              replay.before,
              Curves.easeInOutCubic.transform(t.clamp(0.0, 1.0)),
            );
          }
        } else if (sliding) {
          moving = _movingOf(
            pending.move,
            pending.before,
            Curves.easeInOutCubic.transform(_slide.value),
          );
        } else if (pending == null &&
            _shake.isAnimating &&
            selected != null &&
            held.at(selected) != null) {
          // A refused move: the piece picked up shakes on its square, a
          // little towards the next square and back, dying away.
          final v = _shake.value;
          moving = ChessMovingPiece(
            piece: held.at(selected)!,
            from: selected,
            to: chessFile(selected) < 7 ? selected + 1 : selected - 1,
            t: 0.08 * math.sin(v * math.pi * 6) * (1 - v),
          );
        }
        return ChessBoard(
          position: position,
          viewer: viewer,
          selected: selected,
          targets: showMoves ? targets : const {},
          captures: showMoves ? captures : const {},
          saidTargets: targets,
          saidCaptures: captures,
          lastMove: marked,
          checkSquare: _checkedKing(position),
          moving: moving,
          onSquare: takesTouch ? _onSquare : null,
          intro: _intro,
        );
      },
    );
    // A tap on the board while the partner's move replays ends it.
    final Widget boardArea =
        replay == null
            ? board
            : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _finishReplay,
              child: board,
            );

    // A draw: the partner's open offer, or my open offer's sentence or
    // Offer a draw, all under the status sentence and the line.
    final offeredBy = active ? session.drawOfferedBy : null;
    final busy = _gate.busy;
    // The partner's offer goes under the status sentence and the line, not
    // above them: it can stay open for hours, and while it does, "You are
    // in check" and the reason a move is not allowed must stay in view
    // under the whole board on a small phone (320x568). The offer and its
    // two buttons are a scroll away; its sentence is a live region, so it
    // is still announced.
    Widget? theirOffer;
    if (offeredBy != null && offeredBy != reading.viewerId) {
      theirOffer = Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              key: ChessPlayScreen.theirOfferKey,
              container: true,
              liveRegion: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.handshake_outlined,
                      size: 24,
                      color: GameTheme.onGround,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      ChessStrings.drawOfferFrom(l, name),
                      textAlign: TextAlign.center,
                      style: _statusStyle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GamePrimaryButton(
              label: ChessStrings.acceptDraw(l),
              busy: busy == _Write.accept,
              onTap: takesTouch ? () => _answerDraw(true) : null,
            ),
            const SizedBox(height: 10),
            GameSecondaryButton(
              label: ChessStrings.declineDraw(l),
              onTap: takesTouch ? () => _answerDraw(false) : null,
            ),
          ],
        ),
      );
    }
    Widget? drawControl;
    if (offeredBy != null && offeredBy == reading.viewerId) {
      drawControl = Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          ChessStrings.drawOffered(l, name),
          textAlign: TextAlign.center,
          style: _sideStyle,
        ),
      );
    } else if (active && offeredBy == null && _declinedOn == session.fen) {
      drawControl = Semantics(
        container: true,
        liveRegion: true,
        child: Text(
          ChessStrings.drawDeclined(l, name),
          textAlign: TextAlign.center,
          style: _sideStyle,
        ),
      );
    } else if (active &&
        offeredBy == null &&
        !tooSoon &&
        (session.drawOfferPly == null ||
            session.ply >= session.drawOfferPly! + 2)) {
      drawControl = GameSecondaryButton(
        label: ChessStrings.offerDraw(l),
        onTap: takesTouch ? _offerDraw : null,
      );
    }

    // The first game's tutorial (GameCoach shows it once per phone), and
    // again from the settings sheet's How to play.
    final steps =
        active
            ? [
              GameCoachStep(
                text: ChessStrings.coachSide(l, viewer, name),
                target: _boardKey,
              ),
              GameCoachStep(text: ChessStrings.coachTouch(l), target: _boardKey),
              GameCoachStep(
                text: ChessStrings.coachWhy(l),
                target: _statusSlotKey,
              ),
              GameCoachStep(text: ChessStrings.coachHelp(l), target: _piecesKey),
            ]
            : const <GameCoachStep>[];

    // How the pieces move sits at the end of my row, beside the board, not
    // in a row of its own under the body: on a small phone that row would
    // push the status sentence and the reason under the fold.
    // Its name on a long press, as How to play's words name it (the label
    // is already in its semantics).
    final pieces = Tooltip(
      message: ChessStrings.piecesTitle(l),
      excludeFromSemantics: true,
      child: GameRoundButton(
        key: _piecesKey,
        icon: Icons.school_outlined,
        semanticLabel: ChessStrings.piecesTitle(l),
        onTap: () => showChessPieces(context),
      ),
    );

    return ChessScaffold(
      scrolls: false,
      onHowToPlay: replayCoach,
      child: GameCoach(
        gameType: _coachGame,
        steps: steps,
        replay: coachReplay,
        child: ChessScrollBody(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: player(
                      key: ChessPlayScreen.partnerRowKey,
                      mine: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: player(key: ChessPlayScreen.myRowKey, mine: true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              KeyedSubtree(key: _boardKey, child: boardArea),
              const SizedBox(height: 10),
              Align(alignment: AlignmentDirectional.centerEnd, child: pieces),
              const SizedBox(height: 16),
              KeyedSubtree(
                key: _statusSlotKey,
                child: slot(statusRoom, status),
              ),
              const SizedBox(height: 6),
              slot(lineRoom, line),
              if (theirOffer != null) theirOffer,
              if (drawControl != null) ...[
                const SizedBox(height: 10),
                drawControl,
              ],
              const SizedBox(height: 10),
              GameSecondaryButton(
                label: ChessStrings.seeMoves(l),
                onTap:
                    () => showChessMoves(
                      context,
                      session: session,
                      viewerId: reading.viewerId,
                      partnerName: name,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
