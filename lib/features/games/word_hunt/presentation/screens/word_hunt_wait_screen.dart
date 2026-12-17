import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The wait: my attempt is over, my partner's is not.
///
/// Drawn by the session router on the reading it stands on. It shows only
/// the viewer's own outcome -- the server sends nothing of the partner's
/// until both attempts are over, and nothing here may print a result for
/// someone still hunting. It never closes itself (D1): it stays until the
/// hunt reads as the result, and the router draws that in its place.
///
/// While it is drawn it asks again every [WordHuntTiming.waitPoll] (D22: a
/// partner whose ten minutes run out with their app closed fires no live
/// event). Through [wordHuntReadAgain]: one read at a time, and one that
/// fails marks nothing, so the wait stays.
///
/// Its title is announced once, after its first frame, when the viewer did
/// not find it (arrived at by Stop looking or time up); after a find it is
/// not: the hunt has said "You found it." already.
class WordHuntWaitScreen extends ConsumerStatefulWidget {
  const WordHuntWaitScreen({
    super.key,
    required this.reading,
    this.partnerName,
  });

  /// The hunt as last read; its session is not null, and the viewer's
  /// attempt is over.
  final WordHuntReading reading;

  /// Null: "your partner". Read from here on every build: it arrives after
  /// the first frames under the router.
  final String? partnerName;

  @override
  ConsumerState<WordHuntWaitScreen> createState() => _WordHuntWaitScreenState();
}

class _WordHuntWaitScreenState extends ConsumerState<WordHuntWaitScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Read once, while mounted: the timer never reaches for a context.
  late final ProviderContainer _container;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = widget.reading.session;
      if (!mounted || session == null) return;
      if (wordHuntMyOutcome(session).foundIt) return;
      unawaited(
        SemanticsService.announce(
          WordHuntStrings.waitNotFound(l),
          Directionality.of(context),
        ),
      );
    });
    _poll = Timer.periodic(WordHuntTiming.waitPoll, (_) {
      if (!mounted) return;
      // The session as it is now: a reading handed in since may be newer.
      final session = widget.reading.session;
      if (session == null) return;
      wordHuntReadAgain(_container, session.sessionId);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _poll = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.reading.session!;
    final mine = wordHuntMyOutcome(session);
    final found = mine.foundIt;
    final textTheme = Theme.of(context).textTheme;

    return WordHuntScaffold(
      bottom: SizedBox(
        width: double.infinity,
        child: GameSecondaryButton(
          label: GameText.backToGames(l),
          onTap: () => backToGames(context),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GameWaitingMark(),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              found ? WordHuntStrings.waitFound(l) : WordHuntStrings.waitNotFound(l),
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                color: GameTheme.onGround,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
          if (found) ...[
            const SizedBox(height: 8),
            Text(
              wordHuntOutcomeLabel(l, mine, session.myElapsedMs),
              key: const ValueKey('word-hunt-wait-time'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: GameTheme.onGround,
                fontSize: 48,
                fontWeight: FontWeight.w900,
                height: 1.1,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            WordHuntStrings.waitLine(l, widget.partnerName),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: GameTheme.onGround,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
