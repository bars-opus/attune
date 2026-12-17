import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart'
    show wordHuntGatewayProvider;
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tutorial's game type: one per device.
const String _coachGame = 'word_hunt';

/// The step before the clock: how long the word is, the sample, how to
/// mark a word, and Start. The first-time tutorial sits here (decision 10),
/// never over a running board.
///
/// Drawn by the session router on the reading it stands on. Start's reply
/// is the puzzle: it is handed to the read, and the router draws the hunt
/// from it with no second round trip.
class WordHuntStartScreen extends ConsumerStatefulWidget {
  const WordHuntStartScreen({
    super.key,
    required this.reading,
    this.leaving = false,
    this.leaveLine,
  });

  /// The hunt as last read; its session is not null.
  final WordHuntReading reading;

  /// End hunt is being sent: nothing on the screen takes a touch, and a
  /// working sign shows.
  final bool leaving;

  /// What the last End hunt came to, said above the pinned button: null,
  /// GameText.notThrough(l) or WordHuntStrings.endRefused(l).
  final String? leaveLine;

  @override
  ConsumerState<WordHuntStartScreen> createState() =>
      _WordHuntStartScreenState();
}

class _WordHuntStartScreenState extends ConsumerState<WordHuntStartScreen>
    with
        GameWriteGates<WordHuntStartScreen>,
        GameCoachReplay<WordHuntStartScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  String get _sessionId => widget.reading.session!.sessionId;

  /// Start. Once it went through, until the hunt is back with data, Start
  /// takes no tap; drawn again then and still this screen, it does.
  late final GameWriteGate _start = writeGate(
    rereading:
        () => wordHuntRereading(
          ProviderScope.containerOf(context, listen: false),
          _sessionId,
        ),
  );

  /// What the tutorial points at.
  final GlobalKey _sampleKey = GlobalKey();
  final GlobalKey _startKey = GlobalKey();

  bool _coaching = false;
  bool _coachMarked = false;

  /// Start was tapped since [WordHuntStartScreen.leaveLine] last changed:
  /// Start's own outcome is what the line says now.
  bool _startedSinceLeaveLine = false;

  @override
  void initState() {
    super.initState();
    _coaching = !ref.read(gameCoachStoreProvider).seen(_coachGame);
  }

  @override
  void didUpdateWidget(WordHuntStartScreen old) {
    super.didUpdateWidget(old);
    if (old.leaveLine != widget.leaveLine) _startedSinceLeaveLine = false;
  }

  /// Tapping Start counts as having seen the tutorial (decision 31), and
  /// puts it away.
  void _sawTutorial() {
    if (_coaching) setState(() => _coaching = false);
    if (_coachMarked) return;
    _coachMarked = true;
    unawaited(ref.read(gameCoachStoreProvider).markSeen(_coachGame));
  }

  /// How to play, on this screen, is the tutorial again.
  void _howToPlay() {
    // The settings sheet can outlive this screen (the hunt began under it).
    if (!mounted) return;
    replayCoach();
    setState(() => _coaching = true);
  }

  Future<void> _startHunt() async {
    // Read before the first await: the reply is handed to the read even if
    // this screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(wordHuntGatewayProvider);
    final stamp = container.read(wordHuntStampProvider);
    final feedback = ref.read(gameFeedbackProvider);
    // End hunt is under way: Start takes no tap.
    if (widget.leaving) return;
    await _start.run(() async {
      // Inside the gate, so a second tap does neither: the touch is
      // answered at once, not a round trip later.
      _sawTutorial();
      _startedSinceLeaveLine = true;
      feedback.fire(GameEvent.tap);
      WordHuntReading? reply;
      try {
        // Stamped as it lands: the display clock runs from here.
        reply = stamp(await gateway.start(sessionId));
      } on WordHuntApiError catch (error) {
        // The hunt has moved on: landed with no reply, and read again.
        if (!wordHuntRefusalIsNews(error.code)) rethrow;
      }
      // The last step, synchronously: the reply is the next read.
      wordHuntWriteLanded(container, sessionId, reply: reply);
    });
  }

  /// The length, the sample at [side], how to mark it, and the clock.
  Widget _column(WordHuntSession session, TextTheme textTheme, double side) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          WordHuntStrings.startTitle(l, session.wordLength),
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(
            color: GameTheme.onGround,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox.square(
            key: _sampleKey,
            dimension: side,
            child: WordHuntSample(side: side),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          WordHuntStrings.startBody(l),
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: GameTheme.onGround,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          WordHuntStrings.startClock(l),
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: GameTheme.onGround,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.reading.session!;
    // A hunt with no puzzle is told before Start: no clock is started on
    // it (decision 6). The router does not draw this step for one.
    if (session.wordLength <= 0) {
      return WordHuntStatusScreen(
        icon: Icons.error_outline_rounded,
        title: WordHuntStrings.notSetUpTitle(l),
        message: WordHuntStrings.notSetUpBody(l),
        actionLabel: GameText.backToGames(l),
        onAction: () => backToGames(context),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final body = LayoutBuilder(
      builder: (context, area) {
        // As wide as 40% of the column, and no taller than 22% of the body
        // area: on a small phone at a large text size the tutorial's bubble
        // then sits under the sample, never over it.
        final side = math
            .min((area.maxWidth - 40) * 0.4, area.maxHeight * 0.22)
            .clamp(80.0, 160.0);
        return WordHuntScrollBody(child: _column(session, textTheme, side));
      },
    );

    final leaving = widget.leaving;
    final quiet = _start.quiet || leaving;
    // End hunt's line, until Start is tapped again; then Start's own.
    final leaveLine = _startedSinceLeaveLine ? null : widget.leaveLine;
    return WordHuntScaffold(
      // Wrapped whole below: the tutorial's bubble needs the body's area.
      scrolls: false,
      onHowToPlay: _howToPlay,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Start is the primary and shows its own ring; End hunt's is here.
          GameWriteStatus(
            working: leaving,
            failed: leaveLine != null || _start.failed,
            failureText: leaveLine ?? WordHuntStrings.startFailed(l),
          ),
          KeyedSubtree(
            key: _startKey,
            child: GamePrimaryButton(
              label: WordHuntStrings.start(l),
              // Started, and the hunt on its way: it shows its own ring.
              busy: _start.busy != null || _start.written,
              onTap: quiet ? null : _startHunt,
            ),
          ),
        ],
      ),
      child: IgnorePointer(
        // End hunt is under way: nothing here takes a touch.
        ignoring: leaving,
        child:
            !_coaching
                ? body
                : GameCoach(
                  gameType: _coachGame,
                  // Drawn only for a first-time player and for How to play.
                  force: true,
                  replay: coachReplay,
                  onDone: () {
                    if (mounted) setState(() => _coaching = false);
                  },
                  steps: [
                    GameCoachStep(
                      text: WordHuntStrings.coach(l)[0],
                      target: _sampleKey,
                    ),
                    GameCoachStep(
                      text: WordHuntStrings.coach(l)[1],
                      target: _sampleKey,
                    ),
                    GameCoachStep(
                      text: WordHuntStrings.coach(l)[2],
                      target: _startKey,
                    ),
                  ],
                  child: body,
                ),
      ),
    );
  }
}
