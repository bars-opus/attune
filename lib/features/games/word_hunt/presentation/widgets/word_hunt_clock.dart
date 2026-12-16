import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:async';

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:flutter/material.dart';

/// The caption over the number, from wordHuntClockFace, redrawn once a
/// second by a timer of its own: nothing above it is rebuilt. [onOver] is
/// called once when the face first reads over. Not a live region.
///
/// The face is the server's pair of timestamps advanced by the reading's
/// [WordHuntReading.sinceArrival], never the phone's wall clock. A new
/// [reading] reseeds it. It keeps ticking under reduced motion: it is
/// information, not movement.
///
/// [onOver] is called outside a build: from the tick that first reads
/// over, or, for a reading that already reads over when it is handed in,
/// after that frame -- so whoever holds the clock never draws 0:00 over a
/// hunt it thinks is running. It may come for a reading the holder has
/// already found over: make it idempotent.
class WordHuntClock extends StatefulWidget {
  const WordHuntClock({super.key, required this.reading, this.onOver});

  /// The hunt as last read; its session is not null.
  final WordHuntReading reading;

  final VoidCallback? onOver;

  @override
  State<WordHuntClock> createState() => _WordHuntClockState();
}

class _WordHuntClockState extends State<WordHuntClock> {
  Timer? _tick;

  /// The face read over at the last tick (or when the reading came in).
  bool _over = false;

  ({String caption, String label, bool over})? _face(AppLocalizations l) {
    final session = widget.reading.session;
    if (session == null) return null;
    return wordHuntClockFace(l, session, widget.reading.sinceArrival());
  }

  bool _readsOver() {
    final session = widget.reading.session;
    if (session == null) return false;
    return wordHuntClockOver(session, widget.reading.sinceArrival());
  }

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(WordHuntClock old) {
    super.didUpdateWidget(old);
    if (!identical(old.reading, widget.reading)) _seed();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _seed() {
    _over = _readsOver();
    if (_over) {
      final seeded = widget.reading;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(widget.reading, seeded)) widget.onOver?.call();
      });
    }
    _arm();
  }

  /// The next tick, at the moment the number next changes: a second's
  /// boundary of what is shown (the time so far, or, in the last minute,
  /// the time left). At most a second away.
  void _arm() {
    _tick?.cancel();
    _tick = null;
    final session = widget.reading.session;
    if (session == null || _over) return;
    final since = widget.reading.sinceArrival();
    final remaining = wordHuntRemaining(session, since);
    final elapsed = wordHuntElapsed(session, since);
    if (remaining == null || elapsed == null) return;
    final counting = remaining <= WordHuntTiming.lastMinute;
    final into = (counting ? remaining : elapsed).inMicroseconds % 1000000;
    // Counting down, the number changes as the time left crosses a whole
    // second; counting up, as the time so far does.
    var wait = Duration(microseconds: counting ? into : 1000000 - into);
    if (wait == Duration.zero) wait = const Duration(seconds: 1);
    if (!counting && remaining - wait < WordHuntTiming.lastMinute) {
      // The count down begins before the next whole second of the time so
      // far: tick when it begins.
      final toLastMinute = remaining - WordHuntTiming.lastMinute;
      if (toLastMinute > Duration.zero) wait = toLastMinute;
    }
    _tick = Timer(wait, _onTick);
  }

  void _onTick() {
    if (!mounted) return;
    final over = _readsOver();
    setState(() {});
    if (over && !_over) {
      _over = true;
      widget.onOver?.call();
      return;
    }
    _arm();
  }

  @override
  Widget build(BuildContext context) {
    final face = _face(AppLocalizations.of(context)!);
    if (face == null) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          face.caption,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        Text(
          face.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: GameTheme.onGround,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
