import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_invitation_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_result_screen.dart';
import 'package:attune/features/games/pool/presentation/state/pool_provider.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_game_ui.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One game of pool: which one, read through the session gate, and the
/// screen its step calls for ([poolStepFor]). As ChessGameScreen.
///
/// The app's `poolGame` route builds it. With a session, that game; with
/// none, the couple's open game is resumed, or the landing page takes this
/// route's place. Nothing is ever created from here.
///
/// Under an open table the shot that ended the game is shown before the
/// result ([poolStepToDraw]).
///
/// Leaving is the gear's row, only for a game in play: before two shots it
/// is End game (no result); from then on Resign (the partner wins). The
/// server checks it again: RESIGN_INSTEAD and STATE_CHANGED are news, the
/// game is read again and the row follows what it now is.
class PoolGameScreen extends ConsumerStatefulWidget {
  const PoolGameScreen({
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
  ConsumerState<PoolGameScreen> createState() => _PoolGameScreenState();
}

/// Whether the gear offers a way out on [step]: a game in play alone.
@visibleForTesting
bool poolOffersLeave(PoolStepKind step) => step == PoolStepKind.play;

/// Fewer than two shots: End game, with no result.
bool _endsWithNoResult(PoolSession session) => session.shotNo < 2;

/// The screen for [drawn] of [reading]. As chessStepScreen: each step's
/// screen has a key of its own; a reading with no session, or not for a
/// member, is the not-found screen. A game that ended with shots is drawn
/// by the result screen (Task 24's ruling).
@visibleForTesting
Widget poolStepScreen(
  PoolStepKind drawn,
  PoolReading reading, {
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
    PoolStepKind kind,
    IconData icon,
    String title, [
    String? message,
  ]) => PoolStatusScreen(
    key: ValueKey('pool-$kind-${session?.sessionId}'),
    icon: icon,
    title: title,
    message: message,
    actionLabel: GameText.backToGames(l),
    onAction: onBack,
  );
  Widget notFound() => status(
    PoolStepKind.notFound,
    Icons.search_off_rounded,
    PoolStrings.notFoundTitle(l),
  );

  if (session == null || !poolIsMember(session, reading.viewerId)) {
    return notFound();
  }
  final step = poolStepFor(reading, expired: expired);
  final standsOn =
      drawn == step ||
      (drawn == PoolStepKind.play && step == PoolStepKind.result);
  final kind = standsOn ? drawn : step;
  final key = ValueKey('pool-$kind-${session.sessionId}');
  switch (kind) {
    case PoolStepKind.notFound:
      return notFound();
    case PoolStepKind.endedUnplayed:
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        PoolStrings.endedUnplayedTitle(l),
        PoolStrings.endedUnplayedBody(l),
      );
    case PoolStepKind.invitation:
    case PoolStepKind.invitationSent:
      return PoolInvitationScreen(
        key: key,
        reading: reading,
        sent: kind == PoolStepKind.invitationSent,
        partnerName: partnerName,
      );
    case PoolStepKind.play:
      // Made new each time from the reading the gate holds: its write gate
      // settles when it is drawn again from above.
      return PoolPlayScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        partnerNameSettled: partnerNameSettled,
        leaving: leaving,
        leaveFailed: leaveFailed,
        onEndingShown: onEndingShown,
      );
    case PoolStepKind.ended:
    case PoolStepKind.result:
      return PoolResultScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        partnerNameSettled: partnerNameSettled,
        // Never null: null would have the shell play the end sound for a
        // game this route never saw being played.
        witness: witness ?? GameEndWitness(),
      );
  }
}

class _PoolGameScreenState extends ConsumerState<PoolGameScreen>
    with WidgetsBindingObserver {
  AppLocalizations get l => AppLocalizations.of(context)!;

  String? _found;
  bool _resolving = false;
  bool _resolveFailed = false;

  String? get _sessionId => widget.sessionId ?? _found;

  GameLeaveGate _leave = GameLeaveGate();
  bool _leaving = false;
  bool _leaveFailed = false;

  /// The table has been drawn for a game in play, and has said the shot
  /// that ended it has been shown.
  bool _tableOpen = false;
  bool _endingShown = false;

  /// Where the table sits: one place per session and account.
  GlobalKey _tableSlot = GlobalKey();
  String? _tableSlotFor;

  GameEndWitness _witness = GameEndWitness();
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
  void didUpdateWidget(PoolGameScreen old) {
    super.didUpdateWidget(old);
    if (old.sessionId == widget.sessionId) return;
    _leave = GameLeaveGate();
    _leaving = false;
    _leaveFailed = false;
    _tableOpen = false;
    _endingShown = false;
    _tableSlot = GlobalKey();
    _tableSlotFor = null;
    _found = null;
    _resolveFailed = false;
    _resolving = widget.sessionId == null;
    if (_resolving) _resolveAfterFrame();
  }

  void _resolveAfterFrame() {
    // After the frame: the landing page may take this route's place.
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

  Future<void> _resolve() async {
    final gateway = ref.read(poolGatewayProvider);
    if (ref.read(poolSignedInNowProvider)() == null) {
      setState(() => _resolving = false);
      return;
    }
    if (!_resolving) setState(() => _resolving = true);
    PoolSession? open;
    try {
      open = await gateway.getActiveSession(widget.relationshipId);
    } on PoolApiError catch (error) {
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
        pathParameters: {'gameType': poolGame.gameType},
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
    poolReadAgain(ProviderScope.containerOf(context, listen: false), sessionId);
  }

  // ---- End game and Resign.

  void _toGames() => backToGames(context);

  void _leaveGame() => unawaited(_leaveNow());

  Future<void> _leaveNow() async {
    final sessionId = _sessionId;
    if (!mounted || sessionId == null) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final read = poolReadingProvider(sessionId);
    PoolReading? held() =>
        container.exists(read) ? container.read(read).valueOrNull : null;
    bool inPlay(PoolReading? reading) =>
        reading != null &&
        poolStepFor(
              reading,
              expired: container.read(poolExpiredProvider(sessionId)),
            ) ==
            PoolStepKind.play;

    final reading = held();
    if (!inPlay(reading)) {
      closeRoutesAbove(context);
      return;
    }
    final session = reading!.session!;
    final partnerName =
        container
            .read(
              poolPartnerNameProvider(poolPartnerId(session, reading.viewerId)),
            )
            .valueOrNull;
    // Decided from the game as it stood when asked; the server checks it
    // again (RESIGN_INSTEAD, STATE_CHANGED: news).
    final noResult = _endsWithNoResult(session);
    final label = noResult ? PoolStrings.endGame(l) : PoolStrings.resign(l);
    final gate = _leave;
    if (_leaveFailed) setState(() => _leaveFailed = false);
    var stale = false;

    GameLeaveResult result;
    try {
      result = await gate.run(
        context,
        theme: PoolLook.theme,
        title: noResult ? PoolStrings.endGameTitle(l) : PoolStrings.resignTitle(l),
        message:
            noResult
                ? PoolStrings.endGameBody(l)
                : PoolStrings.resignBody(l, partnerName),
        stayLabel: PoolStrings.keepPlaying(l),
        leaveLabel: label,
        end: () async {
          if (!inPlay(held()) || !identical(gate, _leave)) {
            stale = true;
            return;
          }
          if (mounted) setState(() => _leaving = true);
          final news =
              noResult
                  ? await poolEndWhile(container, sessionId, status: 'active')
                  : await poolResign(container, sessionId);
          if (news != null) {
            // News: the game is read again by the call and drawn as it now
            // is; nothing was ended here and nothing failed.
            stale = true;
            if (mounted) setState(() => _leaving = false);
            return;
          }
          // Resigned: the result is drawn here, from the re-read.
          if (!noResult) return;
          if (!mounted) return;
          leaveGameByItsRoute(context, reread: () {});
        },
      );
    } catch (error) {
      debugPrint('Pool: leaving could not be asked: ${error.runtimeType}');
      result = GameLeaveResult.stayed;
    }
    if (!mounted) return;
    switch (result) {
      case GameLeaveResult.left:
        if (stale && identical(gate, _leave)) _leave = GameLeaveGate();
        setState(() {});
      case GameLeaveResult.failed:
        if (!identical(gate, _leave)) return;
        setState(() {
          _leaving = false;
          _leaveFailed = true;
        });
      case GameLeaveResult.stayed:
        break;
    }
  }

  void _endingWasShown(String sessionId) {
    if (!mounted || _endingShown || _sessionId != sessionId) return;
    setState(() => _endingShown = true);
  }

  // ---- The screen.

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(poolSignedInNowProvider)();
    final sessionId = _sessionId;
    if (sessionId == null) {
      if (account == null) return _signIn();
      if (!_resolving && !_resolveFailed) {
        _resolving = true;
        _resolveAfterFrame();
      }
      if (_resolveFailed) {
        return PoolStatusScreen(
          icon: Icons.cloud_off_rounded,
          title: GameText.somethingWentWrong(l),
          actionLabel: GameText.tryAgain(l),
          onAction: () {
            if (!_resolving) unawaited(_resolve());
          },
          busy: _resolving,
        );
      }
      return const PoolLoadingScreen();
    }

    // The gate holds the rules of the reads: read again when this route
    // opens (lesson 3), on every live event of the game, and by Try again.
    return GameSessionGate(
      key: ValueKey('$sessionId:$account'),
      sessionId: sessionId,
      reads: [poolReadingProvider(sessionId)],
      retryAlso: [poolCoupleProvider, poolPartnerNameProvider],
      signedIn: account != null,
      loading: (_) => const PoolLoadingScreen(),
      signIn: (_) => _signIn(),
      error:
          (_, retry, busy) => PoolStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameText.somethingWentWrong(l),
            actionLabel: GameText.tryAgain(l),
            onAction: retry,
            busy: busy,
          ),
      builder:
          (_, gate) => gate.when(
            poolReadingProvider(sessionId),
            data: (reading) => _step(gate, reading, sessionId, account),
          ),
    );
  }

  Widget _signIn() => PoolStatusScreen(
    icon: Icons.lock_outline_rounded,
    title: GameText.signInToContinue(l),
  );

  /// A reading made for another account: drawn as loading, and after this
  /// frame built again or read again.
  Widget _notThisAccount(String sessionId, String? account) {
    if (!_foreignAsked) {
      _foreignAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _foreignAsked = false;
        if (!mounted || _sessionId != sessionId) return;
        if (ref.read(poolSignedInNowProvider)() != account) {
          setState(() {});
          return;
        }
        poolReadAgain(
          ProviderScope.containerOf(context, listen: false),
          sessionId,
        );
      });
    }
    return const PoolLoadingScreen();
  }

  Widget _step(
    GameGate gate,
    PoolReading reading,
    String sessionId,
    String? account,
  ) {
    if (reading.viewerId != account ||
        ref.read(poolSignedInNowProvider)() != account) {
      return _notThisAccount(sessionId, account);
    }
    final slotFor = '$sessionId:$account';
    if (_tableSlotFor != slotFor) {
      if (_tableSlotFor != null) {
        _leave = GameLeaveGate();
        _leaving = false;
        _leaveFailed = false;
        _tableOpen = false;
        _endingShown = false;
      }
      _tableSlotFor = slotFor;
      _tableSlot = GlobalKey();
      _witness = GameEndWitness();
    }
    final session = reading.session;
    String? partnerName;
    var nameSettled = true;
    if (session != null && poolIsMember(session, reading.viewerId)) {
      final name = gate.watch(
        poolPartnerNameProvider(poolPartnerId(session, reading.viewerId)),
      );
      partnerName = name.valueOrNull;
      nameSettled = !name.isLoading;
    }
    final expired = gate.watch(poolExpiredProvider(sessionId));
    final step = poolStepFor(reading, expired: expired);
    _witness.note(finished: step == PoolStepKind.result);
    if (step == PoolStepKind.play) _tableOpen = true;
    final drawn = poolStepToDraw(
      step,
      tableOpen: _tableOpen,
      endingShown: _endingShown,
    );
    final screen = poolStepScreen(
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
    if (drawn != PoolStepKind.play) return screen;
    final table = KeyedSubtree(key: _tableSlot, child: screen);
    if (!poolOffersLeave(step)) return table;
    return GameLeaveScope(
      onLeave: _leaveGame,
      label:
          _endsWithNoResult(session!)
              ? PoolStrings.endGame(l)
              : PoolStrings.resign(l),
      child: table,
    );
  }
}
