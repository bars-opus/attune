import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_invitation_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_play_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_result_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/state/snakes_provider.dart'
    show snakesGatewayProvider;
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One game of Snakes and Ladders: which one, read through the session
/// gate, and the screen its step calls for ([snakesStepFor]).
///
/// The app's `snakesGame` route builds it. With a session, that game; with
/// none, the couple's open game is resumed, or the landing page takes this
/// route's place. Nothing is ever created from here (decision 6).
///
/// Under an open board the last move is shown before the result
/// ([snakesStepToDraw]): the board stays drawn for a game that finished
/// while it was open, until the board says its last move has been shown.
class SnakesGameScreen extends ConsumerStatefulWidget {
  const SnakesGameScreen({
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
  ConsumerState<SnakesGameScreen> createState() => _SnakesGameScreenState();
}

/// Whether Leave game is offered on [step]: a game in play alone
/// (decision 1). On an invitation its own Cancel invitation / Not now does
/// the job; once the game is over there is nothing to leave.
@visibleForTesting
bool snakesOffersLeave(SnakesStepKind step) => step == SnakesStepKind.play;

/// The screen for [drawn] of [reading]. Back to games on the router's own
/// screens is [onBack]; [onLeave], [leaving], [leaveFailed] and
/// [onEndingShown] are the board's; [partnerNameSettled] and [witness] are
/// the result's.
///
/// Each step's screen has a key of its own: a re-read keeps its State, and
/// a new step is a new screen (the invitation's two faces are never one).
/// A screen is handed only a reading it can stand on: one with no session,
/// or not for a member, is the not-found screen; one whose step is not
/// [drawn] (the board drawn for a result is the one exception) is drawn as
/// its own step.
@visibleForTesting
Widget snakesStepScreen(
  SnakesStepKind drawn,
  SnakesReading reading, {
  required AppLocalizations l,
  String? partnerName,
  required bool partnerNameSettled,
  required VoidCallback onBack,
  required VoidCallback onLeave,
  bool leaving = false,
  bool leaveFailed = false,
  VoidCallback? onEndingShown,
  GameEndWitness? witness,
}) {
  final session = reading.session;
  Widget status(
    SnakesStepKind kind,
    IconData icon,
    String title, [
    String? message,
  ]) => SnakesStatusScreen(
    key: ValueKey('snakes-$kind-${session?.sessionId}'),
    icon: icon,
    title: title,
    message: message,
    actionLabel: GameText.backToGames(l),
    onAction: onBack,
  );
  Widget notFound() => status(
    SnakesStepKind.notFound,
    Icons.search_off_rounded,
    SnakesStrings.notFoundTitle(l),
  );

  if (session == null || !snakesIsMember(session, reading.viewerId)) {
    return notFound();
  }
  final step = snakesStepFor(reading);
  final standsOn =
      drawn == step ||
      (drawn == SnakesStepKind.play && step == SnakesStepKind.result);
  final kind = standsOn ? drawn : step;
  final key = ValueKey('snakes-$kind-${session.sessionId}');
  switch (kind) {
    case SnakesStepKind.notFound:
      return notFound();
    case SnakesStepKind.endedUnplayed:
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        SnakesStrings.endedUnplayedTitle(l),
        SnakesStrings.endedUnplayedBody(l),
      );
    case SnakesStepKind.ended:
      final at = snakesPositions(session, reading.viewerId);
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        SnakesStrings.endedTitle(l),
        SnakesStrings.endedBody(l, at.mine, at.theirs, partnerName),
      );
    case SnakesStepKind.invitation:
    case SnakesStepKind.invitationSent:
      return SnakesInvitationScreen(
        key: key,
        reading: reading,
        sent: kind == SnakesStepKind.invitationSent,
        partnerName: partnerName,
      );
    case SnakesStepKind.play:
      // Made new each time from the reading the gate holds: its roll gate
      // settles when it is drawn again from above.
      return SnakesPlayScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        onLeave: onLeave,
        leaving: leaving,
        leaveFailed: leaveFailed,
        onEndingShown: onEndingShown,
      );
    case SnakesStepKind.result:
      return SnakesResultScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        partnerNameSettled: partnerNameSettled,
        witness: witness,
      );
  }
}

class _SnakesGameScreenState extends ConsumerState<SnakesGameScreen>
    with WidgetsBindingObserver {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// With no session given: the open game found, once it is.
  String? _found;

  /// With no session given: looking for the open game, and whether that
  /// failed.
  bool _resolving = false;
  bool _resolveFailed = false;

  String? get _sessionId => widget.sessionId ?? _found;

  /// Asks once and ends once: a second confirm cannot end twice, and a tap
  /// while the question is open or an end runs asks nothing more. Made
  /// anew after a question answered on a game that had moved on.
  GameLeaveGate _leave = GameLeaveGate();

  /// From the end being confirmed until it failed, or found the game had
  /// moved on. Never cleared because a second Leave game was refused.
  bool _leaving = false;
  bool _leaveFailed = false;

  /// The board has been drawn for a game in play, and has said its last
  /// move has been shown.
  bool _boardOpen = false;
  bool _endingShown = false;

  /// Where the board sits: one place per session and account, so the board
  /// keeps its State when Leave game stops being offered around it (the
  /// game finished under it and its last move is still being shown).
  GlobalKey _boardSlot = GlobalKey();
  String? _boardSlotFor;

  /// Whether this route saw the game before it finished: the result
  /// celebrates once, and only then. Made anew with the board's slot, per
  /// session and account.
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
  void didUpdateWidget(SnakesGameScreen old) {
    super.didUpdateWidget(old);
    if (old.sessionId == widget.sessionId) return;
    // Another session under the same element: nothing of the last one's is
    // kept -- its question, its end, its failure line, its open board.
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
    final gateway = ref.read(snakesGatewayProvider);
    if (ref.read(snakesSignedInNowProvider)() == null) {
      // Signed out: the sign-in screen, and nothing is asked.
      setState(() => _resolving = false);
      return;
    }
    // Try again: the failure stays drawn, busy, until this is answered.
    if (!_resolving) setState(() => _resolving = true);
    SnakesSession? open;
    try {
      open = await gateway.getActiveSession(widget.relationshipId);
    } on SnakesApiError catch (error) {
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
      // Nothing waited on: a replaced route's future completes only on a
      // pop. The landing page's Play creates and opens with a session, so
      // this cannot loop.
      context.pushReplacementNamed(
        'gameLanding',
        pathParameters: {'gameType': snakesGame.gameType},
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
    // Once (decision 35): a refresh the player did not cause, so one that
    // fails keeps the screen; the live channel's reconnect covers it.
    snakesReadAgain(
      ProviderScope.containerOf(context, listen: false),
      sessionId,
    );
  }

  // ---- Leave game.

  void _toGames() => backToGames(context);

  /// Leave game, from the gear's row and the board's End this game. Asked
  /// from this router's own context: the sheet the tap came from is closed
  /// first, and the screen under it may have been replaced.
  void _leaveGame() => unawaited(_leaveNow());

  Future<void> _leaveNow() async {
    final sessionId = _sessionId;
    if (!mounted || sessionId == null) return;
    // Read before the first await: the end is handed to the read even if
    // this screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final read = snakesReadingProvider(sessionId);
    SnakesReading? held() =>
        container.exists(read) ? container.read(read).valueOrNull : null;
    bool inPlay(SnakesReading? reading) =>
        reading != null && snakesStepFor(reading) == SnakesStepKind.play;

    final reading = held();
    // The game is no longer in play (it ended or finished under the open
    // sheet): what is open over the game is closed, and nothing is asked.
    if (!inPlay(reading)) {
      closeRoutesAbove(context);
      return;
    }
    final session = reading!.session!;
    final partnerName =
        container
            .read(
              snakesPartnerNameProvider(
                snakesPartnerId(session, reading.viewerId),
              ),
            )
            .valueOrNull;
    final gate = _leave;
    // Asked again: the line of the last attempt goes.
    if (_leaveFailed) setState(() => _leaveFailed = false);
    // The question answered after the game moved on ends nothing.
    var stale = false;

    GameLeaveResult result;
    try {
      result = await gate.run(
        context,
        theme: snakesTheme,
        title: SnakesStrings.leaveTitle(l),
        message: SnakesStrings.leaveBody(l, partnerName),
        stayLabel: SnakesStrings.keepPlaying(l),
        leaveLabel: SnakesStrings.endGame(l),
        end: () async {
          // Answered after the game moved on under the question (a live
          // event landed): what is shown is already true.
          if (!inPlay(held()) || !identical(gate, _leave)) {
            stale = true;
            return;
          }
          if (mounted) setState(() => _leaving = true);
          // Sent only for a game still in play, read inside this call.
          final now = await snakesDeclineWhile(
            container,
            sessionId,
            status: 'active',
          );
          if (now != null) {
            // It had finished or ended under the question: nothing was
            // ended. The last step, synchronously: drawn from that read --
            // the last move, then the result; or the ended screen.
            stale = true;
            if (mounted) setState(() => _leaving = false);
            snakesWriteLanded(container, sessionId, reply: now);
            return;
          }
          // Ended. Where the couple stands has changed: dropped first.
          container.invalidate(snakesStandingProvider);
          void reread() => snakesWriteLanded(container, sessionId);
          if (!mounted) {
            reread();
            return;
          }
          // Back by the game's own route; with nowhere to go back to, the
          // game is read again and shows that it ended.
          leaveGameByItsRoute(context, reread: reread);
        },
      );
    } catch (error) {
      debugPrint('Snakes and Ladders: Leave game could not be asked: $error');
      result = GameLeaveResult.stayed;
    }
    if (!mounted) return;
    switch (result) {
      case GameLeaveResult.left:
        // Nothing was ended: a gate that asks again.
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
        // Kept playing, or asked while an end runs: nothing changes (an end
        // under way is still under way).
        break;
    }
  }

  /// The board says the last move has been shown: the result may be drawn.
  /// It may say so again (a board drawn anew on a finished game).
  void _endingWasShown(String sessionId) {
    if (!mounted || _endingShown || _sessionId != sessionId) return;
    setState(() => _endingShown = true);
  }

  // ---- The screen.

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(snakesSignedInNowProvider)();
    final sessionId = _sessionId;
    if (sessionId == null) {
      if (account == null) return _signIn();
      if (!_resolving && !_resolveFailed) {
        // Signed in since it was signed out: the open game is looked for.
        _resolving = true;
        _resolveAfterFrame();
      }
      if (_resolveFailed) {
        return SnakesStatusScreen(
          icon: Icons.cloud_off_rounded,
          title: GameText.somethingWentWrong(l),
          actionLabel: GameText.tryAgain(l),
          onAction: () {
            // Two taps ask once.
            if (!_resolving) unawaited(_resolve());
          },
          busy: _resolving,
        );
      }
      return const SnakesLoadingScreen();
    }

    // The gate holds the rules of the reads: read again when this route
    // opens (the read is kept for the app run), on every live event of the
    // game, and by Try again; the last screen kept over a refresh the
    // player did not cause; after a write of the player's, a re-read that
    // fails is the error screen. Keyed by the account too: another account
    // is another gate, with nothing of the last one's.
    return GameSessionGate(
      key: ValueKey('$sessionId:$account'),
      sessionId: sessionId,
      reads: [snakesReadingProvider(sessionId)],
      // A failed read is kept for the rest of the app run: Try again drops
      // the couple and the name read with it.
      retryAlso: [snakesCoupleProvider, snakesPartnerNameProvider],
      signedIn: account != null,
      loading: (_) => const SnakesLoadingScreen(),
      signIn: (_) => _signIn(),
      error:
          (_, retry, busy) => SnakesStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameText.somethingWentWrong(l),
            actionLabel: GameText.tryAgain(l),
            onAction: retry,
            busy: busy,
          ),
      builder:
          (_, gate) => gate.when(
            snakesReadingProvider(sessionId),
            data: (reading) => _step(gate, reading, sessionId, account),
          ),
    );
  }

  Widget _signIn() => SnakesStatusScreen(
    icon: Icons.lock_outline_rounded,
    title: GameText.signInToContinue(l),
  );

  /// A reading made for another account than [account], or [account] no
  /// longer the one signed in: drawn as loading, and after this frame
  /// either built again (another account signed in: another gate) or read
  /// again. Never invalidated inside the build.
  Widget _notThisAccount(String sessionId, String? account) {
    if (!_foreignAsked) {
      _foreignAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _foreignAsked = false;
        if (!mounted || _sessionId != sessionId) return;
        if (ref.read(snakesSignedInNowProvider)() != account) {
          setState(() {});
          return;
        }
        snakesReadAgain(
          ProviderScope.containerOf(context, listen: false),
          sessionId,
        );
      });
    }
    return const SnakesLoadingScreen();
  }

  Widget _step(
    GameGate gate,
    SnakesReading reading,
    String sessionId,
    String? account,
  ) {
    if (reading.viewerId != account ||
        ref.read(snakesSignedInNowProvider)() != account) {
      return _notThisAccount(sessionId, account);
    }
    // Another account under the same session (one phone shared by both):
    // nothing of the last account's is kept either -- its question, its
    // end, its failure line, its open board. Set in the build without a
    // setState, and only when the account (or session) has changed.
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
    // Never waited for, never kept: no name yet is "your partner".
    String? partnerName;
    var nameSettled = true;
    if (session != null && snakesIsMember(session, reading.viewerId)) {
      final name = gate.watch(
        snakesPartnerNameProvider(snakesPartnerId(session, reading.viewerId)),
      );
      partnerName = name.valueOrNull;
      nameSettled = !name.isLoading;
    }
    final step = snakesStepFor(reading);
    _witness.note(finished: step == SnakesStepKind.result);
    if (step == SnakesStepKind.play) _boardOpen = true;
    final drawn = snakesStepToDraw(
      step,
      boardOpen: _boardOpen,
      endingShown: _endingShown,
    );
    final screen = snakesStepScreen(
      l: l,
      drawn,
      reading,
      partnerName: partnerName,
      partnerNameSettled: nameSettled,
      onBack: _toGames,
      onLeave: _leaveGame,
      leaving: _leaving,
      leaveFailed: _leaveFailed,
      onEndingShown: () => _endingWasShown(sessionId),
      witness: _witness,
    );
    if (drawn != SnakesStepKind.play) return screen;
    final board = KeyedSubtree(key: _boardSlot, child: screen);
    // Leave game only for a game in play, never while its ending shows.
    if (!snakesOffersLeave(step)) return board;
    return GameLeaveScope(
      onLeave: _leaveGame,
      label: SnakesStrings.endThisGame(l),
      child: board,
    );
  }
}
