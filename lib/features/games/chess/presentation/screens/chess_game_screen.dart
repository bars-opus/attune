import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_invitation_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_result_screen.dart';
import 'package:attune/features/games/chess/presentation/state/chess_provider.dart'
    show chessGatewayProvider;
import 'package:attune/features/games/chess/presentation/widgets/chess_game_ui.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One game of chess: which one, read through the session gate, and the
/// screen its step calls for ([chessStepFor]). As SnakesGameScreen.
///
/// The app's `chessGame` route builds it. With a session, that game; with
/// none, the couple's open game is resumed, or the landing page takes this
/// route's place. Nothing is ever created from here.
///
/// Under an open board the last move is shown before the result
/// ([chessStepToDraw]).
///
/// Leaving (Decision 7) is the gear's row, only for a game in play: before
/// two half-moves it is End game (no result); from then on Resign (the
/// partner wins).
class ChessGameScreen extends ConsumerStatefulWidget {
  const ChessGameScreen({
    super.key,
    required this.relationshipId,
    this.sessionId,
  });

  /// Whose game: where the open one is looked for when no session is given.
  final String relationshipId;

  /// The game a chat card or the landing page pointed at. Null: the
  /// couple's open game, if there is one.
  final String? sessionId;

  @override
  ConsumerState<ChessGameScreen> createState() => _ChessGameScreenState();
}

/// Whether the gear offers a way out on [step]: a game in play alone. On an
/// invitation its own Cancel invitation / Not now does the job; once the
/// game is over there is nothing to leave.
@visibleForTesting
bool chessOffersLeave(ChessStepKind step) => step == ChessStepKind.play;

/// Whether a way out of [session] ends it with no result (End game) rather
/// than resigning it: fewer than two half-moves played (Decision 7).
bool _endsWithNoResult(ChessSession session) => session.ply < 2;

/// The screen for [drawn] of [reading]. As snakesStepScreen: each step's
/// screen has a key of its own; a reading with no session, or not for a
/// member, is the not-found screen; a step that is not [drawn] (the board
/// drawn for a result is the one exception) is drawn as its own step.
///
/// The result is always handed a witness: with none given, a fresh one,
/// which never celebrates (a result opened later is silent).
@visibleForTesting
Widget chessStepScreen(
  ChessStepKind drawn,
  ChessReading reading, {
  required AppLocalizations l,
  String? partnerName,
  required bool partnerNameSettled,
  required VoidCallback onBack,
  bool expired = false,
  bool leaving = false,
  bool leaveFailed = false,
  VoidCallback? onEndingShown,
  GameEndWitness? witness,
}) {
  final session = reading.session;
  Widget status(
    ChessStepKind kind,
    IconData icon,
    String title, [
    String? message,
  ]) => ChessStatusScreen(
    key: ValueKey('chess-$kind-${session?.sessionId}'),
    icon: icon,
    title: title,
    message: message,
    actionLabel: GameText.backToGames(l),
    onAction: onBack,
  );
  Widget notFound() => status(
    ChessStepKind.notFound,
    Icons.search_off_rounded,
    ChessStrings.notFoundTitle(l),
  );

  if (session == null || !chessIsMember(session, reading.viewerId)) {
    return notFound();
  }
  final step = chessStepFor(reading, expired: expired);
  final standsOn =
      drawn == step ||
      (drawn == ChessStepKind.play && step == ChessStepKind.result);
  final kind = standsOn ? drawn : step;
  final key = ValueKey('chess-$kind-${session.sessionId}');
  switch (kind) {
    case ChessStepKind.notFound:
      return notFound();
    case ChessStepKind.endedUnplayed:
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        ChessStrings.endedUnplayedTitle(l),
        ChessStrings.endedUnplayedBody(l),
      );
    case ChessStepKind.ended:
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        ChessStrings.endedTitle(l),
        ChessStrings.endedBody(l, 
          (session.ply + 1) ~/ 2,
          partnerName,
          // Lapsed: the server wrote inactivity, or a game still active
          // here was refused as expired (14 days with no move).
          lapsed:
              session.abandonReason == 'inactivity' ||
              session.status == 'active',
        ),
      );
    case ChessStepKind.invitation:
    case ChessStepKind.invitationSent:
      return ChessInvitationScreen(
        key: key,
        reading: reading,
        sent: kind == ChessStepKind.invitationSent,
        partnerName: partnerName,
      );
    case ChessStepKind.play:
      // Made new each time from the reading the gate holds: its write gate
      // settles when it is drawn again from above.
      return ChessPlayScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        partnerNameSettled: partnerNameSettled,
        leaving: leaving,
        leaveFailed: leaveFailed,
        onEndingShown: onEndingShown,
      );
    case ChessStepKind.result:
      return ChessResultScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        partnerNameSettled: partnerNameSettled,
        // Never null: null would have the shell play the end sound for a
        // game this route never saw being played (Review Focus 12).
        witness: witness ?? GameEndWitness(),
      );
  }
}

class _ChessGameScreenState extends ConsumerState<ChessGameScreen>
    with WidgetsBindingObserver {
  /// With no session given: the open game found, once it is.
  String? _found;

  /// With no session given: looking for the open game, and whether that
  /// failed.
  bool _resolving = false;
  bool _resolveFailed = false;

  String? get _sessionId => widget.sessionId ?? _found;

  /// Asks once and ends once. Made anew after a question answered on a game
  /// that had moved on.
  GameLeaveGate _leave = GameLeaveGate();

  /// From the end being confirmed until it failed, or found the game had
  /// moved on.
  bool _leaving = false;
  bool _leaveFailed = false;

  /// The board has been drawn for a game in play, and has said its last
  /// move has been shown.
  bool _boardOpen = false;
  bool _endingShown = false;

  /// Where the board sits: one place per session and account, so the board
  /// keeps its State when the way out stops being offered around it.
  GlobalKey _boardSlot = GlobalKey();
  String? _boardSlotFor;

  /// Whether this route saw the game before it finished. Made anew with the
  /// board's slot, per session and account.
  GameEndWitness _witness = GameEndWitness();

  /// A reading made for another account was met: asked about after this
  /// frame, once.
  bool _foreignAsked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.sessionId == null) {
      _resolving = true;
      _resolveAfterFrame();
    }
  }

  @override
  void didUpdateWidget(ChessGameScreen old) {
    super.didUpdateWidget(old);
    if (old.sessionId == widget.sessionId) return;
    _leave = GameLeaveGate();
    _leaving = false;
    _leaveFailed = false;
    _boardOpen = false;
    _endingShown = false;
    _boardSlot = GlobalKey();
    _boardSlotFor = null;
    _found = null;
    _resolveFailed = false;
    _resolving = widget.sessionId == null;
    if (_resolving) _resolveAfterFrame();
  }

  void _resolveAfterFrame() {
    // After the frame: the landing page may take this route's place, and a
    // route cannot be replaced while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.sessionId == null) unawaited(_resolve());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ---- Which game.

  /// The couple's open game is shown; none -- or the server's FORBIDDEN --
  /// is the landing page in this route's place; anything else that fails,
  /// Try again. Nothing is created.
  Future<void> _resolve() async {
    final gateway = ref.read(chessGatewayProvider);
    if (ref.read(chessSignedInNowProvider)() == null) {
      setState(() => _resolving = false);
      return;
    }
    if (!_resolving) setState(() => _resolving = true);
    ChessSession? open;
    try {
      open = await gateway.getActiveSession(widget.relationshipId);
    } on ChessApiError catch (error) {
      if (!mounted) return;
      if (error.code != 'FORBIDDEN') {
        _resolveFailedNow();
        return;
      }
    } catch (_) {
      if (!mounted) return;
      _resolveFailedNow();
      return;
    }
    if (!mounted) return;
    if (open == null) {
      context.pushReplacementNamed(
        'gameLanding',
        pathParameters: {'gameType': chessGame.gameType},
      );
      return;
    }
    final found = open.sessionId;
    setState(() {
      _found = found;
      _resolving = false;
      _resolveFailed = false;
    });
  }

  void _resolveFailedNow() {
    setState(() {
      _resolving = false;
      _resolveFailed = true;
    });
  }

  // ---- Coming back to the front.

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final sessionId = _sessionId;
    if (sessionId == null || !mounted) return;
    chessReadAgain(
      ProviderScope.containerOf(context, listen: false),
      sessionId,
    );
  }

  // ---- End game and Resign.

  void _toGames() => backToGames(context);

  void _leaveGame() => unawaited(_leaveNow());

  Future<void> _leaveNow() async {
    final l = AppLocalizations.of(context)!;
    final sessionId = _sessionId;
    if (!mounted || sessionId == null) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final read = chessReadingProvider(sessionId);
    ChessReading? held() =>
        container.exists(read) ? container.read(read).valueOrNull : null;
    bool inPlay(ChessReading? reading) =>
        reading != null &&
        chessStepFor(
              reading,
              expired: container.read(chessExpiredProvider(sessionId)),
            ) ==
            ChessStepKind.play;

    final reading = held();
    // No longer in play (it ended or finished under the open sheet): what
    // is open over the game is closed, and nothing is asked.
    if (!inPlay(reading)) {
      closeRoutesAbove(context);
      return;
    }
    final session = reading!.session!;
    final partnerName =
        container
            .read(
              chessPartnerNameProvider(
                chessPartnerId(session, reading.viewerId),
              ),
            )
            .valueOrNull;
    // Decided from the game as it stood when asked; the server checks it
    // again (RESIGN_INSTEAD, STATE_CHANGED: news).
    final noResult = _endsWithNoResult(session);
    final label = noResult ? ChessStrings.endGame(l) : ChessStrings.resign(l);
    final gate = _leave;
    if (_leaveFailed) setState(() => _leaveFailed = false);
    var stale = false;

    GameLeaveResult result;
    try {
      result = await gate.run(
        context,
        theme: chessTheme,
        // The question is the title, a full sentence of its own; the
        // message says what it means (the button keeps the row's word).
        title: noResult ? ChessStrings.endGameTitle(l) : ChessStrings.resignTitle(l),
        message:
            noResult
                ? ChessStrings.endGameBody(l)
                : ChessStrings.resignBody(l, partnerName),
        stayLabel: ChessStrings.keepPlaying(l),
        leaveLabel: label,
        end: () async {
          // Answered after the game moved on under the question: what is
          // shown is already true.
          if (!inPlay(held()) || !identical(gate, _leave)) {
            stale = true;
            return;
          }
          if (mounted) setState(() => _leaving = true);
          final now =
              noResult
                  ? await chessEndWhile(container, sessionId, status: 'active')
                  : await chessResign(container, sessionId);
          if (now != null) {
            // News (the partner moved, mated, resigned or it lapsed): the
            // game as just read is already handed to the read. Nothing was
            // ended by this, and nothing is said to have failed.
            stale = true;
            if (mounted) setState(() => _leaving = false);
            return;
          }
          // Landed: marked and read again by the call itself.
          if (!noResult) {
            // Resigned: the result is drawn here, from the re-read.
            return;
          }
          // Ended with no result: back by the game's own route; with
          // nowhere to go back to, the re-read shows that it ended.
          if (!mounted) return;
          leaveGameByItsRoute(context, reread: () {});
        },
      );
    } catch (error) {
      debugPrint('Chess: leaving could not be asked: ${error.runtimeType}');
      result = GameLeaveResult.stayed;
    }
    if (!mounted) return;
    switch (result) {
      case GameLeaveResult.left:
        if (stale && identical(gate, _leave)) _leave = GameLeaveGate();
        setState(() {});
      case GameLeaveResult.failed:
        // Said on the board; nothing is read again; it can be asked again.
        if (!identical(gate, _leave)) return;
        setState(() {
          _leaving = false;
          _leaveFailed = true;
        });
      case GameLeaveResult.stayed:
        break;
    }
  }

  /// The board says the last move has been shown: the result may be drawn.
  void _endingWasShown(String sessionId) {
    if (!mounted || _endingShown || _sessionId != sessionId) return;
    setState(() => _endingShown = true);
  }

  // ---- The screen.

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final account = ref.watch(chessSignedInNowProvider)();
    final sessionId = _sessionId;
    if (sessionId == null) {
      if (account == null) return _signIn(l);
      if (!_resolving && !_resolveFailed) {
        _resolving = true;
        _resolveAfterFrame();
      }
      if (_resolveFailed) {
        return ChessStatusScreen(
          icon: Icons.cloud_off_rounded,
          title: GameText.somethingWentWrong(l),
          actionLabel: GameText.tryAgain(l),
          onAction: () {
            if (!_resolving) unawaited(_resolve());
          },
          busy: _resolving,
        );
      }
      return const ChessLoadingScreen();
    }

    // The gate holds the rules of the reads: read again when this route
    // opens (lesson 3), on every live event of the game, and by Try again.
    // Keyed by the account too: another account is another gate.
    return GameSessionGate(
      key: ValueKey('$sessionId:$account'),
      sessionId: sessionId,
      reads: [chessReadingProvider(sessionId)],
      retryAlso: [chessCoupleProvider, chessPartnerNameProvider],
      signedIn: account != null,
      loading: (_) => const ChessLoadingScreen(),
      signIn: (_) => _signIn(l),
      error:
          (_, retry, busy) => ChessStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameText.somethingWentWrong(l),
            actionLabel: GameText.tryAgain(l),
            onAction: retry,
            busy: busy,
          ),
      builder:
          (_, gate) => gate.when(
            chessReadingProvider(sessionId),
            data: (reading) => _step(gate, reading, sessionId, account),
          ),
    );
  }

  Widget _signIn(AppLocalizations l) => ChessStatusScreen(
    icon: Icons.lock_outline_rounded,
    title: GameText.signInToContinue(l),
  );

  /// A reading made for another account than [account]: drawn as loading,
  /// and after this frame built again or read again. Never invalidated
  /// inside the build.
  Widget _notThisAccount(String sessionId, String? account) {
    if (!_foreignAsked) {
      _foreignAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _foreignAsked = false;
        if (!mounted || _sessionId != sessionId) return;
        if (ref.read(chessSignedInNowProvider)() != account) {
          setState(() {});
          return;
        }
        chessReadAgain(
          ProviderScope.containerOf(context, listen: false),
          sessionId,
        );
      });
    }
    return const ChessLoadingScreen();
  }

  Widget _step(
    GameGate gate,
    ChessReading reading,
    String sessionId,
    String? account,
  ) {
    final l = AppLocalizations.of(context)!;
    if (reading.viewerId != account ||
        ref.read(chessSignedInNowProvider)() != account) {
      return _notThisAccount(sessionId, account);
    }
    final slotFor = '$sessionId:$account';
    if (_boardSlotFor != slotFor) {
      if (_boardSlotFor != null) {
        _leave = GameLeaveGate();
        _leaving = false;
        _leaveFailed = false;
        _boardOpen = false;
        _endingShown = false;
      }
      _boardSlotFor = slotFor;
      _boardSlot = GlobalKey();
      _witness = GameEndWitness();
    }
    final session = reading.session;
    String? partnerName;
    var nameSettled = true;
    if (session != null && chessIsMember(session, reading.viewerId)) {
      final name = gate.watch(
        chessPartnerNameProvider(chessPartnerId(session, reading.viewerId)),
      );
      partnerName = name.valueOrNull;
      nameSettled = !name.isLoading;
    }
    // The server said SESSION_EXPIRED while the read says active: drawn
    // as ended (review Phase 3 I1).
    final expired = gate.watch(chessExpiredProvider(sessionId));
    final step = chessStepFor(reading, expired: expired);
    _witness.note(finished: step == ChessStepKind.result);
    if (step == ChessStepKind.play) _boardOpen = true;
    final drawn = chessStepToDraw(
      step,
      boardOpen: _boardOpen,
      endingShown: _endingShown,
    );
    final screen = chessStepScreen(
      drawn,
      reading,
      l: l,
      partnerName: partnerName,
      partnerNameSettled: nameSettled,
      onBack: _toGames,
      expired: expired,
      leaving: _leaving,
      leaveFailed: _leaveFailed,
      onEndingShown: () => _endingWasShown(sessionId),
      witness: _witness,
    );
    if (drawn != ChessStepKind.play) return screen;
    final board = KeyedSubtree(key: _boardSlot, child: screen);
    if (!chessOffersLeave(step)) return board;
    return GameLeaveScope(
      onLeave: _leaveGame,
      label:
          _endsWithNoResult(session!)
              ? ChessStrings.endGame(l)
              : ChessStrings.resign(l),
      child: board,
    );
  }
}
