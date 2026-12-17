import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_hunt_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_invitation_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_result_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_start_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_wait_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart'
    show wordHuntGatewayProvider;
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One hunt: which one, read through the session gate, and the screen its
/// step calls for ([wordHuntStepFor]).
///
/// The app's `wordHuntGame` route builds it. With a session, that hunt;
/// with none, the couple's open hunt is resumed, or the landing page takes
/// this route's place. Nothing is ever created from here (decision 4).
class WordHuntGameScreen extends ConsumerStatefulWidget {
  const WordHuntGameScreen({
    super.key,
    required this.relationshipId,
    this.sessionId,
  });

  /// Whose hunt: where the open one is looked for when no session is given.
  final String relationshipId;

  /// The hunt a chat card or the landing page pointed at. Null: the
  /// couple's open hunt, if there is one.
  final String? sessionId;

  @override
  ConsumerState<WordHuntGameScreen> createState() => _WordHuntGameScreenState();
}

/// Whether Leave game is offered on [kind]: Start (it ends the hunt for the
/// couple) and the hunt (it stops this player's looking). On an invitation
/// its own Cancel invitation / Not now does the job; once the attempt is
/// over, there is nothing to leave.
@visibleForTesting
bool wordHuntOffersLeave(WordHuntStepKind kind) =>
    kind == WordHuntStepKind.start || kind == WordHuntStepKind.hunt;

/// The screen for [kind] of [reading]. Back to games on the router's own
/// screens is [onBack]; [onStopLooking], [stopping] and [stopFailed] are the
/// hunt's; [ending] and [endLine] are Start's (End hunt); [witness] is the
/// result's.
///
/// Each step's screen has a key of its own: a re-read keeps its State, and
/// a new step is a new screen (the invitation's two faces are never one).
/// A screen is handed only a reading of its own step: one that cannot be
/// it (no session; no puzzle) is the router's own screen for what it is.
@visibleForTesting
Widget wordHuntStepScreen(
  WordHuntStepKind kind,
  WordHuntReading reading, {
  required AppLocalizations l,
  String? partnerName,
  required VoidCallback onBack,
  required VoidCallback onStopLooking,
  bool stopping = false,
  bool stopFailed = false,
  bool ending = false,
  String? endLine,
  GameEndWitness? witness,
}) {
  final session = reading.session;
  final key = ValueKey('word-hunt-$kind-${session?.sessionId}');
  Widget status(
    WordHuntStepKind kind,
    IconData icon,
    String title, [
    String? message,
  ]) => WordHuntStatusScreen(
    key: ValueKey('word-hunt-$kind-${session?.sessionId}'),
    icon: icon,
    title: title,
    message: message,
    actionLabel: GameText.backToGames(l),
    onAction: onBack,
  );
  Widget notFound() => status(
    WordHuntStepKind.notFound,
    Icons.search_off_rounded,
    WordHuntStrings.notFoundTitle(l),
  );
  Widget notSetUp() => status(
    WordHuntStepKind.notSetUp,
    Icons.extension_off_outlined,
    WordHuntStrings.notSetUpTitle(l),
    WordHuntStrings.notSetUpBody(l),
  );

  if (session == null) return notFound();
  switch (kind) {
    case WordHuntStepKind.notFound:
      return notFound();
    case WordHuntStepKind.endedUnplayed:
      return status(
        kind,
        Icons.hourglass_disabled_outlined,
        WordHuntStrings.endedTitle(l),
        WordHuntStrings.endedBody(l),
      );
    case WordHuntStepKind.notSetUp:
      return notSetUp();
    case WordHuntStepKind.invitation:
    case WordHuntStepKind.invitationSent:
      return WordHuntInvitationScreen(
        key: key,
        reading: reading,
        sent: kind == WordHuntStepKind.invitationSent,
        partnerName: partnerName,
      );
    case WordHuntStepKind.start:
      // A hunt with no puzzle is told before Start: no clock is started.
      if (session.wordLength <= 0) return notSetUp();
      return WordHuntStartScreen(
        key: key,
        reading: reading,
        leaving: ending,
        leaveLine: endLine,
      );
    case WordHuntStepKind.hunt:
      if (session.grid == null || session.word == null) return notSetUp();
      // Made new each time: its gate settles, and its held guess is sent,
      // when it is drawn again from above.
      return WordHuntHuntScreen(
        key: key,
        reading: reading,
        onStopLooking: onStopLooking,
        stopping: stopping,
        stopFailed: stopFailed,
      );
    case WordHuntStepKind.waiting:
      return WordHuntWaitScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
      );
    case WordHuntStepKind.result:
      return WordHuntResultScreen(
        key: key,
        reading: reading,
        partnerName: partnerName,
        witness: witness,
      );
  }
}

class _WordHuntGameScreenState extends ConsumerState<WordHuntGameScreen>
    with WidgetsBindingObserver {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// With no session given: the open hunt found, once it is.
  String? _found;

  /// With no session given: looking for the open hunt, and whether that
  /// failed.
  bool _resolving = false;
  bool _resolveFailed = false;

  String? get _sessionId => widget.sessionId ?? _found;

  /// Asks once and stops once: a second confirm cannot stop twice, and a
  /// tap while the question is open or a stop runs asks nothing more. Made
  /// anew when the hunt is drawn again from data after a stop landed.
  GameLeaveGate _leave = GameLeaveGate();

  /// From the stop being confirmed until it failed -- or, once it landed,
  /// until the hunt is back with data newer than [_landedOver].
  bool _stopping = false;
  bool _stopFailed = false;
  bool _stopLanded = false;
  WordHuntReading? _landedOver;

  /// End hunt on Start: from the end being confirmed until it failed, was
  /// refused, or found the hunt elsewhere -- and for good once it worked.
  /// Never cleared by a run that asked nothing (GameLeaveResult.stayed).
  bool _ending = false;

  /// What the last End hunt came to, above Start: null,
  /// GameText.notThrough(l) or WordHuntStrings.endRefused(l).
  String? _endLine;

  /// End hunt was refused or met news, and the hunt is being read again:
  /// nothing on Start takes a touch until it is back with data newer than
  /// [_endLandedOver] -- then a new leave gate, so End hunt asks again.
  bool _endLanded = false;
  WordHuntReading? _endLandedOver;

  /// Back at the front and the read again failed: asked again every
  /// overRetry until one lands (the hunt's clock and the wait's poll stand
  /// still while the phone sleeps).
  Timer? _resumeRetry;

  /// Whether this route saw the hunt before both attempts were over: the
  /// result celebrates once, and only then. One per session and account.
  GameEndWitness _witness = GameEndWitness();
  String? _witnessFor;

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
  void didUpdateWidget(WordHuntGameScreen old) {
    super.didUpdateWidget(old);
    if (old.sessionId == widget.sessionId) return;
    // Another session under the same element: nothing of the last one's is
    // kept -- its question, its stop, its failure line, its retry.
    _leave = GameLeaveGate();
    _stopping = false;
    _stopFailed = false;
    _stopLanded = false;
    _landedOver = null;
    _ending = false;
    _endLine = null;
    _endLanded = false;
    _endLandedOver = null;
    _resumeRetry?.cancel();
    _resumeRetry = null;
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
    _resumeRetry?.cancel();
    _resumeRetry = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ---- Which hunt.

  /// The couple's open hunt is shown; none -- or the server's FORBIDDEN --
  /// is the landing page in this route's place; anything else that fails,
  /// Try again. Nothing is created.
  Future<void> _resolve() async {
    final gateway = ref.read(wordHuntGatewayProvider);
    if (ref.read(wordHuntSignedInNowProvider)() == null) {
      // Signed out: the sign-in screen, and nothing is asked.
      setState(() => _resolving = false);
      return;
    }
    // Try again: the failure stays drawn, busy, until this is answered.
    if (!_resolving) setState(() => _resolving = true);
    WordHuntSession? open;
    try {
      open = await gateway.getActiveSession(widget.relationshipId);
    } on WordHuntApiError catch (error) {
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
        pathParameters: {'gameType': wordHuntGame.gameType},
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
    if (state != AppLifecycleState.resumed) {
      // Asleep again: nothing is asked until it is back.
      _resumeRetry?.cancel();
      _resumeRetry = null;
      return;
    }
    final sessionId = _sessionId;
    if (sessionId == null || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    // A refresh the player did not cause: one that fails keeps the screen.
    wordHuntReadAgain(container, sessionId);
    _resumeRetry?.cancel();
    _resumeRetry = Timer.periodic(WordHuntTiming.overRetry, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final read = wordHuntReadingProvider(sessionId);
      final now = container.exists(read) ? container.read(read) : null;
      if (now != null && now.isLoading) return;
      if (now != null && now.hasError) {
        wordHuntReadAgain(container, sessionId);
        return;
      }
      // Landed, or nothing here reads the hunt.
      timer.cancel();
      if (identical(_resumeRetry, timer)) _resumeRetry = null;
    });
  }

  // ---- Stop looking: Leave game.

  void _toGames() => backToGames(context);

  /// Stop looking, from the hunt's button, its back, and the gear's Leave
  /// game. Asked from this router's own context: the sheet the tap came
  /// from is closed first, and the screen under it may have been replaced.
  void _stopLooking() => unawaited(_stop());

  Future<void> _stop() async {
    final sessionId = _sessionId;
    if (!mounted || sessionId == null) return;
    // Read before the first await: the reply is handed to the read even if
    // this screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final read = wordHuntReadingProvider(sessionId);
    final session =
        container.exists(read) ? container.read(read).valueOrNull?.session : null;
    // The hunt is no longer the step (the deadline passed under the open
    // sheet; a find moved it on): what is open over the game is closed, and
    // nothing is asked.
    if (session == null ||
        wordHuntStepFor(session) != WordHuntStepKind.hunt) {
      closeRoutesAbove(context);
      return;
    }
    final gateway = container.read(wordHuntGatewayProvider);
    final stamp = container.read(wordHuntStampProvider);
    final partnerName =
        container.read(wordHuntPartnerNameProvider(session.partnerId)).valueOrNull;
    final gate = _leave;
    // Asked again: the line of the last attempt goes.
    if (_stopFailed) setState(() => _stopFailed = false);
    // The question answered after the hunt moved on stops nothing.
    var stale = false;

    GameLeaveResult result;
    try {
      result = await gate.run(
        context,
        theme: wordHuntTheme,
        title: WordHuntStrings.stopTitle(l),
        message: WordHuntStrings.stopBody(l, partnerName),
        stayLabel: WordHuntStrings.keepLooking(l),
        leaveLabel: WordHuntStrings.stopLooking(l),
        end: () async {
          // Answered after the step moved on (zero passed, a find landed,
          // under the question): what is shown is already true.
          final now =
              container.exists(read)
                  ? container.read(read).valueOrNull?.session
                  : null;
          if (now == null ||
              wordHuntStepFor(now) != WordHuntStepKind.hunt ||
              !identical(gate, _leave)) {
            stale = true;
            return;
          }
          if (mounted) {
            setState(() {
              _stopping = true;
              _stopFailed = false;
            });
          }
          WordHuntReading? reply;
          try {
            // Stamped as it lands.
            reply = stamp(await gateway.giveUp(sessionId));
          } on WordHuntApiError catch (error) {
            // The hunt has moved on: landed with no reply, and read again.
            if (!wordHuntRefusalIsNews(error.code)) rethrow;
          }
          // Until the hunt is back with data newer than this, nothing on it
          // takes a touch.
          _stopLanded = true;
          _landedOver =
              container.exists(read) ? container.read(read).valueOrNull : null;
          // The last step, synchronously: the reply is the next read.
          wordHuntWriteLanded(container, sessionId, reply: reply);
          wordHuntAttemptEnded(container, sessionId);
        },
      );
    } catch (error) {
      debugPrint('Word Hunt: Stop looking could not be asked: $error');
      result = GameLeaveResult.stayed;
    }
    if (!mounted) return;
    switch (result) {
      case GameLeaveResult.left:
        // Nothing was stopped: a gate that asks again, should the hunt ever
        // be drawn again.
        if (stale && identical(gate, _leave)) _leave = GameLeaveGate();
        // Drawn from what landed: the wait or the result, or the hunt read
        // again.
        setState(() {});
      case GameLeaveResult.failed:
        // Said on the hunt; nothing is read again; it can be asked again.
        if (!identical(gate, _leave)) return;
        setState(() {
          _stopping = false;
          _stopFailed = true;
        });
      case GameLeaveResult.stayed:
        // Kept looking, or asked while a stop runs: nothing changes (a stop
        // under way is still under way).
        break;
    }
  }

  // ---- End hunt: Leave game on Start.

  /// End hunt, from the gear's Leave game on Start. Asked from this
  /// router's own context: the sheet the tap came from is closed first, and
  /// the screen under it may have been replaced.
  void _endBeforeStart() => unawaited(_endHunt());

  Future<void> _endHunt() async {
    final sessionId = _sessionId;
    if (!mounted || sessionId == null) return;
    // Read before the first await: the hunt is read again even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final read = wordHuntReadingProvider(sessionId);
    WordHuntSession? held() =>
        container.exists(read) ? container.read(read).valueOrNull?.session : null;
    final session = held();
    // Start is no longer the step (the hunt began, or ended, under the
    // open sheet): what is open over the game is closed, and nothing is
    // asked.
    if (session == null ||
        wordHuntStepFor(session) != WordHuntStepKind.start) {
      closeRoutesAbove(context);
      return;
    }
    final partnerName =
        container.read(wordHuntPartnerNameProvider(session.partnerId)).valueOrNull;
    final gate = _leave;
    // Nothing was ended (the question answered after Start moved on, or the
    // hunt found elsewhere): a gate that asks again.
    var stale = false;

    GameLeaveResult result;
    try {
      result = await gate.run(
        context,
        theme: wordHuntTheme,
        title: WordHuntStrings.endHuntTitle(l),
        message: WordHuntStrings.endHuntBody(l, partnerName),
        stayLabel: WordHuntStrings.keepHunt(l),
        leaveLabel: WordHuntStrings.endHunt(l),
        // Asked again: the line of the last attempt goes -- only once the
        // question is asked. A tap the gate turns away (the hunt being read
        // again after a refusal) leaves the refusal said.
        onAsk: () {
          if (mounted && _endLine != null) setState(() => _endLine = null);
        },
        end: () async {
          // Answered after the step moved on (I started, the hunt lapsed,
          // under the question): what is shown is already true.
          final now = held();
          if (now == null ||
              wordHuntStepFor(now) != WordHuntStepKind.start ||
              !identical(gate, _leave)) {
            stale = true;
            return;
          }
          if (mounted) {
            setState(() {
              _ending = true;
              _endLine = null;
            });
          }
          final WordHuntReading? moved;
          try {
            // Sent only for a hunt still on its Start step, read inside
            // this call; the server ends it only while nobody has started.
            moved = await wordHuntEndWhile(
              container,
              sessionId,
              status: 'active',
            );
          } on WordHuntApiError catch (error) {
            if (error.code == 'GAME_IN_PROGRESS') {
              // The partner has started (the payload does not say so):
              // nothing was ended, and that is said. Not a failure of the
              // connection: the hunt is read again, and Start stays quiet
              // until it is back with data.
              _heldForEnd(container, sessionId, refused: true);
              return;
            }
            if (!wordHuntRefusalIsNews(error.code)) rethrow;
            // The hunt lapsed or ended under the question: nothing was
            // ended, nothing is said, and it is read again.
            stale = true;
            _heldForEnd(container, sessionId, refused: false);
            return;
          }
          if (moved != null) {
            // Not on its Start step any more: nothing was ended. The last
            // step, synchronously: drawn from that read.
            stale = true;
            if (mounted) setState(() => _ending = false);
            wordHuntWriteLanded(container, sessionId, reply: moved);
            return;
          }
          // Ended. Where the couple stands has changed: dropped first.
          container.invalidate(wordHuntStandingProvider);
          void reread() => wordHuntWriteLanded(container, sessionId);
          if (!mounted) {
            reread();
            return;
          }
          // Back by the game's own route; with nowhere to go back to, the
          // hunt is read again and shows that it ended before it was
          // played.
          leaveGameByItsRoute(context, reread: reread);
        },
      );
    } catch (error) {
      debugPrint('Word Hunt: End hunt could not be asked: $error');
      result = GameLeaveResult.stayed;
    }
    if (!mounted) return;
    switch (result) {
      case GameLeaveResult.left:
        // Nothing was ended and nothing is being read for it: a gate that
        // asks again. (Refused or news: a new gate once the hunt is back.)
        if (stale && !_endLanded && identical(gate, _leave)) {
          _leave = GameLeaveGate();
        }
        setState(() {});
      case GameLeaveResult.failed:
        // Said above Start; nothing is read again; it can be asked again.
        if (!identical(gate, _leave)) return;
        setState(() {
          _ending = false;
          _endLine = GameText.notThrough(l);
        });
      case GameLeaveResult.stayed:
        // Kept it, or asked while an end runs: nothing changes (an end
        // under way is still under way).
        break;
    }
  }

  /// End hunt was refused ([refused]: said as endRefused) or met news:
  /// nothing was ended. The hunt is read again; until it is back with data,
  /// nothing on Start takes a touch.
  void _heldForEnd(
    ProviderContainer container,
    String sessionId, {
    required bool refused,
  }) {
    final read = wordHuntReadingProvider(sessionId);
    _endLanded = true;
    _endLandedOver =
        container.exists(read) ? container.read(read).valueOrNull : null;
    if (mounted) {
      setState(() {
        _ending = false;
        _endLine = refused ? WordHuntStrings.endRefused(l) : null;
      });
    }
    // The last step, synchronously: the hunt is read again.
    wordHuntWriteLanded(container, sessionId);
  }

  /// Start, drawn from [reading], under End hunt's leave scope: quiet while
  /// an end is sent, and after one was refused until the hunt is back.
  Widget _start(
    WordHuntReading reading,
    String sessionId, {
    required String? partnerName,
  }) {
    final container = ProviderScope.containerOf(context, listen: false);
    final held =
        _endLanded &&
        (wordHuntRereading(container, sessionId) ||
            identical(reading, _endLandedOver));
    final screen = wordHuntStepScreen(
      WordHuntStepKind.start,
      reading,
      l: l,
      partnerName: partnerName,
      onBack: _toGames,
      onStopLooking: _stopLooking,
      ending: _ending || held,
      endLine: _endLine,
    );
    return GameLeaveScope(
      onLeave: _endBeforeStart,
      label: WordHuntStrings.endThisHunt(l),
      child: screen,
    );
  }

  /// The hunt, drawn from [reading]: after a stop landed, with nothing
  /// taking a touch until the hunt is back with data newer than it -- then
  /// a new leave gate, so Stop looking asks again.
  Widget _hunt(
    WordHuntReading reading,
    String sessionId, {
    required String? partnerName,
  }) {
    if (_stopLanded) {
      final container = ProviderScope.containerOf(context, listen: false);
      if (!wordHuntRereading(container, sessionId) &&
          !identical(reading, _landedOver)) {
        _stopLanded = false;
        _landedOver = null;
        _stopping = false;
        _leave = GameLeaveGate();
      }
    }
    final screen = wordHuntStepScreen(
      WordHuntStepKind.hunt,
      reading,
      l: l,
      partnerName: partnerName,
      onBack: _toGames,
      onStopLooking: _stopLooking,
      stopping: _stopping,
      stopFailed: _stopFailed,
    );
    return GameLeaveScope(
      onLeave: _stopLooking,
      label: WordHuntStrings.stopLooking(l),
      child: screen,
    );
  }

  // ---- The screen.

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(wordHuntSignedInNowProvider)() != null;
    final sessionId = _sessionId;
    if (sessionId == null) {
      if (!signedIn) return _signIn();
      if (!_resolving && !_resolveFailed) {
        // Signed in since it was signed out: the open hunt is looked for.
        _resolving = true;
        _resolveAfterFrame();
      }
      if (_resolveFailed) {
        return WordHuntStatusScreen(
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
      return const WordHuntLoadingScreen();
    }

    // The gate holds the rules of the reads: read again when this route
    // opens (the read is kept for the app run), on every live event of the
    // hunt, and by Try again; the last screen kept over a refresh the
    // player did not cause; after a write of the player's, a re-read that
    // fails is the error screen.
    return GameSessionGate(
      key: ValueKey(sessionId),
      sessionId: sessionId,
      reads: [wordHuntReadingProvider(sessionId)],
      // A failed read is kept for the rest of the app run: Try again drops
      // the couple and the name read with it.
      retryAlso: [wordHuntCoupleProvider, wordHuntPartnerNameProvider],
      signedIn: signedIn,
      loading: (_) => const WordHuntLoadingScreen(),
      signIn: (_) => _signIn(),
      error:
          (_, retry, busy) => WordHuntStatusScreen(
            icon: Icons.cloud_off_rounded,
            title: GameText.somethingWentWrong(l),
            actionLabel: GameText.tryAgain(l),
            onAction: retry,
            busy: busy,
          ),
      builder:
          (_, gate) => gate.when(
            wordHuntReadingProvider(sessionId),
            data: (reading) => _step(gate, reading, sessionId),
          ),
    );
  }

  Widget _signIn() => WordHuntStatusScreen(
    icon: Icons.lock_outline_rounded,
    title: GameText.signInToContinue(l),
  );

  Widget _step(GameGate gate, WordHuntReading reading, String sessionId) {
    final session = reading.session;
    // Never waited for, never kept: no name yet is "your partner".
    final partnerName =
        session == null
            ? null
            : gate
                .watch(wordHuntPartnerNameProvider(session.partnerId))
                .valueOrNull;
    final kind = wordHuntStepFor(session);
    final witnessFor = '$sessionId:${ref.read(wordHuntSignedInNowProvider)()}';
    if (_witnessFor != witnessFor) {
      _witnessFor = witnessFor;
      _witness = GameEndWitness();
    }
    _witness.note(finished: kind == WordHuntStepKind.result);
    if (_endLanded) {
      // End hunt was refused or met news: once the hunt is back with data,
      // a new leave gate, so Leave game asks again -- on Start or the hunt.
      final container = ProviderScope.containerOf(context, listen: false);
      if (!wordHuntRereading(container, sessionId) &&
          !identical(reading, _endLandedOver)) {
        _endLanded = false;
        _endLandedOver = null;
        _leave = GameLeaveGate();
      }
    }
    if (kind == WordHuntStepKind.start) {
      return _start(reading, sessionId, partnerName: partnerName);
    }
    if (kind == WordHuntStepKind.hunt) {
      return _hunt(reading, sessionId, partnerName: partnerName);
    }
    return wordHuntStepScreen(
      kind,
      reading,
      l: l,
      partnerName: partnerName,
      onBack: _toGames,
      onStopLooking: _stopLooking,
      witness: _witness,
    );
  }
}
