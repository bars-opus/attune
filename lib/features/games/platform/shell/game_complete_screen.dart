import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_push.dart'
    show gameResultSeenProvider;
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_backdrop.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Remembers, for one session's route, whether its game was seen before it
/// finished, and lets that ending be celebrated once.
///
/// A route holds one per session and account, tells it of every reading it
/// draws, and hands it to the result screen, which asks it -- once, after
/// its first frame -- whether to play the completion sound. A result opened
/// later (seen only finished) and a result drawn again after an error and
/// Try again (already celebrated) are silent.
class GameEndWitness {
  bool _seenUnfinished = false;
  bool _closed = false;
  bool _ready = false;

  /// Told of every reading the route draws: whether the game is over in it.
  void note({required bool finished}) {
    if (_closed) return;
    if (!finished) {
      _seenUnfinished = true;
    } else if (_seenUnfinished) {
      _ready = true;
    } else {
      // Finished on the first look: an ending this route did not see.
      _closed = true;
    }
  }

  /// True once, and only when the game was noted unfinished before finished.
  bool takeCelebration() {
    if (!_ready) return false;
    _ready = false;
    _closed = true;
    return true;
  }
}

/// Where every game ends.
///
/// A headline, one word spelled in tiles, the players' names, and whatever
/// the game wants to say about how it went. It names the two people who
/// played rather than scoring either of them.
class GameCompleteScreen extends ConsumerStatefulWidget {
  const GameCompleteScreen({
    super.key,
    required this.theme,
    required this.headline,
    required this.word,
    required this.onBackToGames,
    this.names = const [],
    this.summary,
    this.onPlayAgain,
    this.primaryLabel,
    this.primaryIcon = Icons.replay_rounded,
    this.busy = false,
    this.witness,
    this.sessionId,
  });

  final GameTheme theme;

  /// The line over the tiles, such as "This or That".
  final String headline;

  /// The word spelled in tiles, such as "COMPLETE".
  final String word;

  /// Who played. Joined with an ampersand.
  final List<String> names;

  /// The game's own account of the result.
  final Widget? summary;

  /// Null hides Play again.
  final VoidCallback? onPlayAgain;

  /// What the primary button says and shows: Play again, unless the game
  /// leads somewhere else from here (the next chapter, say).
  /// Null: the shared Play again words.
  final String? primaryLabel;
  final IconData primaryIcon;

  final VoidCallback onBackToGames;

  /// Play again is starting a game: its button shows it is working, and
  /// neither button takes a tap meanwhile.
  final bool busy;

  /// Null: the completion sound plays when the screen arrives, as before.
  /// Given: it plays only when [GameEndWitness.takeCelebration] says so.
  final GameEndWitness? witness;

  /// The finished session this result is of, once the server has said it is
  /// completed; null reports nothing.
  ///
  /// Given, the screen tells the server it is on screen
  /// ([gameResultSeenProvider]), so the "Your game has finished" push
  /// queued for this account is not sent: once per session, after the
  /// frame, only while this route is in front and the app is in the
  /// foreground. Tried when the screen arrives, when the session arrives,
  /// when the route is in front again and when the app comes back; a report
  /// that fails is tried again at the next of those, never on a timer.
  /// Best-effort: a report that never lands means the push is sent. Nothing
  /// drawn depends on it, and it is not tied to [witness].
  final String? sessionId;

  @override
  ConsumerState<GameCompleteScreen> createState() => _GameCompleteScreenState();
}

class _GameCompleteScreenState extends ConsumerState<GameCompleteScreen>
    with GameRouteResume<GameCompleteScreen>, WidgetsBindingObserver {
  /// The session the server has been told is on screen.
  String? _seenReported;

  /// A report is out: no second one starts meanwhile.
  bool _seenReporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Once, when the screen arrives -- not on every rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.witness?.takeCelebration() ?? true) {
        ref.read(gameFeedbackProvider).fire(GameEvent.complete);
      }
    });
    // A call of its own, after the frame: not the celebration's.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSeen());
  }

  @override
  void didUpdateWidget(GameCompleteScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sessionId != null && widget.sessionId != oldWidget.sessionId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reportSeen());
    }
  }

  @override
  void onRouteResumed() => _reportSeen();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reportSeen();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Tells the server this result is on screen, once per session: only
  /// while mounted, in front, and in the foreground (or a lifecycle not
  /// known yet). Caught whole, the read of the call included: a failure is
  /// tried again at the next occasion, and the push is sent meanwhile.
  Future<void> _reportSeen() async {
    final sessionId = widget.sessionId;
    if (!mounted || sessionId == null) return;
    if (_seenReporting || _seenReported == sessionId) return;
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    _seenReporting = true;
    try {
      await ref.read(gameResultSeenProvider)(sessionId);
      _seenReported = sessionId;
    } catch (error) {
      debugPrint(
        'Games: the result seen was not reported (${error.runtimeType})',
      );
    } finally {
      _seenReporting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final names = widget.names.where((name) => name.trim().isNotEmpty).toList();

    return Scaffold(
      backgroundColor: GameTheme.ground,
      body: GameBackdrop(
        theme: widget.theme,
        child: SafeArea(
          child: GameContentWidth(
            maxWidth: ContentWidth.form,
            child: Column(
              children: [
                Expanded(
                  // Centred when it fits, scrolling when it does not.
                  child: LayoutBuilder(
                    builder:
                        (context, box) => SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: box.maxHeight,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: _content(names),
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.onPlayAgain != null) ...[
                        GamePrimaryButton(
                          label:
                              widget.primaryLabel ??
                              GameText.playAgain(AppLocalizations.of(context)!),
                          icon: widget.primaryIcon,
                          onTap: widget.onPlayAgain,
                          busy: widget.busy,
                        ),
                        const SizedBox(height: 12),
                      ],
                      GameSecondaryButton(
                        label: GameText.backToGames(AppLocalizations.of(context)!),
                        onTap: widget.busy ? null : widget.onBackToGames,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(List<String> names) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.headline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GameLetterTiles(word: widget.word, tileSize: 36),
        if (names.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            names.join(' & '),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ],
        if (widget.summary != null) ...[
          const SizedBox(height: 20),
          widget.summary!,
        ],
      ],
    );
  }
}
