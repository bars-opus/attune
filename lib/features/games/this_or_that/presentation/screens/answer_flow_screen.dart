import 'dart:async';
import 'dart:io';

import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/review_screen.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Answering all ten (owner 2026-12-13, all at once): one question at a
/// time, at the player's own pace, then the review and Lock in.
///
/// The flow, not the question, saves and sends each pick: it lives across
/// the ten questions, so a pick still being sent when the next question
/// opens is not lost. Every pick is written to the phone's outbox first,
/// sent, and kept there until the server has it; a pick that could not be
/// sent is retried every 30 seconds while Attune is on screen, and once
/// more before Lock in.
class ThisOrThatAnswerFlow extends ConsumerStatefulWidget {
  const ThisOrThatAnswerFlow({
    super.key,
    required this.sessionId,
    required this.rounds,
    required this.isPartnerA,
    required this.tone,
    required this.partnerName,
    required this.playState,
    this.onLockedIn,
    this.onHold,
  });

  final String sessionId;
  final List<GameRound> rounds;
  final bool isPartnerA;
  final String tone;
  final String partnerName;
  final ThisOrThatPlayState? playState;
  final VoidCallback? onLockedIn;

  /// true when a lock-in starts: the game stays on this flow, whatever is
  /// read meanwhile, so the tick plays on the review; false once it has
  /// played, or the lock-in failed.
  final ValueChanged<bool>? onHold;

  @override
  ConsumerState<ThisOrThatAnswerFlow> createState() =>
      _ThisOrThatAnswerFlowState();
}

/// The pick could not be sent; it is kept on the phone.
class _NotSent implements Exception {
  const _NotSent();
}

class _ThisOrThatAnswerFlowState extends ConsumerState<ThisOrThatAnswerFlow> {
  static const Duration _advanceDelay = Duration(milliseconds: 450);

  /// roundId → 'a' | 'b': the viewer's picks, the server's and this phone's.
  final Map<String, String> _picks = {};

  /// Rounds whose pick is saved on this phone and not yet on the server.
  final Set<String> _waiting = {};

  /// The question on screen; [_rounds].length is the review.
  late int _index;

  /// The player has moved or picked: a late restore no longer moves them.
  bool _touched = false;

  /// The question was opened from the review: a pick goes back to it.
  bool _fromReview = false;

  /// The review has dealt its picks in once; back from an edit it does not.
  bool _reviewDealt = false;

  /// Sends run one after another, in the order the picks were made.
  Future<void> _sends = Future.value();
  Timer? _retryTimer;
  Timer? _advanceTimer;

  List<GameRound> get _rounds => widget.rounds;
  bool get _onReview => _index >= _rounds.length;

  String? _serverPick(GameRound round) =>
      widget.isPartnerA ? round.answerA : round.answerB;

  @override
  void initState() {
    super.initState();
    _takeServerPicks();
    _index = _firstUnanswered();
    unawaited(_restoreOutbox());
    // Kept mounted behind the privacy cover (stories Wave 3): a queued
    // pick waits while Attune is not on screen, then retries at once.
    ref.listenManual<bool>(appContentVisibleProvider, (prev, next) {
      if (next && prev == false) unawaited(_retry());
    });
  }

  @override
  void didUpdateWidget(covariant ThisOrThatAnswerFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.rounds, widget.rounds)) _takeServerPicks();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  /// The server's picks, except where this phone holds a newer one.
  void _takeServerPicks() {
    for (final round in _rounds) {
      final pick = _serverPick(round);
      if (pick != null && !_waiting.contains(round.id)) _picks[round.id] = pick;
    }
  }

  int _firstUnanswered() {
    final index = _rounds.indexWhere((round) => _picks[round.id] == null);
    return index < 0 ? _rounds.length : index;
  }

  Future<void> _restoreOutbox() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final outbox = ref.read(thisOrThatAnswerOutboxProvider);
    final restored = <String, String>{};
    for (final round in _rounds) {
      if (round.bothAnswered) continue;
      try {
        final pending = await outbox.read(userId: userId, roundId: round.id);
        if (pending != null) restored[round.id] = pending.choice;
      } catch (_) {
        // A cache miss must never keep the questions from showing.
      }
    }
    if (!mounted || restored.isEmpty) return;
    setState(() {
      _picks.addAll(restored);
      _waiting.addAll(restored.keys);
      if (!_touched) _index = _firstUnanswered();
    });
    _startRetryTimer();
    unawaited(_retry());
  }

  void _pick(int index, String choice) {
    final round = _rounds[index];
    _touched = true;
    // The same pick again only moves on: it is saved (or on its way).
    if (_picks[round.id] != choice) {
      setState(() => _picks[round.id] = choice);
      unawaited(_queueSend(round.id, choice).catchError((_) {}));
    }

    final next = _fromReview ? _rounds.length : _nextIndexAfter(index);
    _advanceTimer?.cancel();
    final delay = reduceMotionOf(context) ? Duration.zero : _advanceDelay;
    _advanceTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() {
        _index = next;
        if (_onReview) _fromReview = false;
      });
    });
  }

  /// The next question with no pick, or the review when every one has one.
  int _nextIndexAfter(int index) {
    if (index + 1 < _rounds.length && _picks[_rounds[index + 1].id] == null) {
      return index + 1;
    }
    final firstOpen = _firstUnanswered();
    return firstOpen < _rounds.length ? firstOpen : _rounds.length;
  }

  void _go(int index) {
    _advanceTimer?.cancel();
    _touched = true;
    setState(() => _index = index);
  }

  Future<void> _queueSend(String roundId, String choice) {
    final send = _sends.then((_) => _send(roundId, choice));
    // A failed send does not stop the ones after it.
    _sends = send.catchError((_) {});
    return send;
  }

  /// Saves the pick on the phone, then sends it. Throws [_NotSent] when it
  /// stays on the phone.
  Future<void> _send(String roundId, String choice) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) throw const _NotSent();
    // A later pick of the same round has replaced this one.
    if (_picks[roundId] != choice) return;

    final outbox = ref.read(thisOrThatAnswerOutboxProvider);
    var savedLocally = false;
    try {
      await outbox.save(userId: userId, roundId: roundId, choice: choice);
      savedLocally = true;
    } catch (_) {
      // The request can still succeed; only claim the phone has it when it
      // was written.
    }

    try {
      final request = (
        roundId: roundId,
        choice: choice,
        isPartnerA: widget.isPartnerA,
      );
      ref.invalidate(submitAnswerProvider(request));
      await ref.read(submitAnswerProvider(request).future);
    } catch (error) {
      if (savedLocally && _isRetryable(error)) {
        if (mounted) setState(() => _waiting.add(roundId));
        _startRetryTimer();
        throw const _NotSent();
      }
      // Refused: the server's pick stands.
      try {
        await outbox.remove(userId: userId, roundId: roundId);
      } catch (_) {}
      if (!mounted) throw const _NotSent();
      setState(() {
        _waiting.remove(roundId);
        final round = _rounds.where((r) => r.id == roundId).firstOrNull;
        final server = round == null ? null : _serverPick(round);
        if (server == null) {
          _picks.remove(roundId);
        } else {
          _picks[roundId] = server;
        }
      });
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.games_thisOrThat_pickNotSaved,
          ),
        ),
      );
      throw const _NotSent();
    }

    try {
      // Kept if a newer pick of the round was saved meanwhile.
      if (_picks[roundId] == choice) {
        await outbox.remove(userId: userId, roundId: roundId);
      }
    } catch (_) {
      // The server has it; a stale entry is dropped on its next refusal.
    }
    if (mounted && _picks[roundId] == choice) {
      setState(() => _waiting.remove(roundId));
      if (_waiting.isEmpty) {
        _retryTimer?.cancel();
        _retryTimer = null;
      }
    }
  }

  void _startRetryTimer() {
    _retryTimer ??= Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_retry()),
    );
  }

  Future<void> _retry() async {
    if (!mounted || _waiting.isEmpty) return;
    if (!ref.read(appContentVisibleProvider)) return;
    await _flush().catchError((_) {});
  }

  /// Sends every pick still on the phone. Throws [_NotSent] if one stays.
  Future<void> _flush() async {
    final waiting = [..._waiting];
    for (final roundId in waiting) {
      final choice = _picks[roundId];
      if (choice != null) await _queueSend(roundId, choice);
    }
  }

  bool _isRetryable(Object error) {
    if (error is TimeoutException || error is SocketException) return true;
    if (error is PostgrestException || error is AuthException) return false;
    final message = error.toString().toLowerCase();
    return message.contains('connection') ||
        message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup') ||
        message.contains('timed out');
  }

  /// Sends what is still on the phone, then locks in. Throws when the
  /// answers could not all reach the server: the review says so.
  Future<void> _lockIn() async {
    widget.onHold?.call(true);
    try {
      await _sends;
      await _flush();
      if (_waiting.isNotEmpty) throw const _NotSent();
      ref.invalidate(lockInAnswersProvider(widget.sessionId));
      await ref.read(lockInAnswersProvider(widget.sessionId).future);
    } catch (_) {
      widget.onHold?.call(false);
      rethrow;
    }
    widget.onLockedIn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final rounds = _rounds;
    if (_onReview) {
      return ThisOrThatReviewScreen(
        rounds: rounds,
        picks: Map.unmodifiable(_picks),
        totalRounds: rounds.length,
        onEdit: (index) {
          _fromReview = true;
          _reviewDealt = true;
          _go(index);
        },
        onLockIn: _lockIn,
        dealIn: !_reviewDealt,
        onLockedInShown: () => widget.onHold?.call(false),
      );
    }

    final l = AppLocalizations.of(context)!;
    final round = rounds[_index];
    return QuestionScreen(
      key: ValueKey('tot-question-${round.id}'),
      roundId: round.id,
      questionText: round.displayQuestionTextIn(l),
      optionA: round.optionA ?? l.games_thisOrThat_optionA,
      optionB: round.optionB ?? l.games_thisOrThat_optionB,
      emojiA: round.emojiA,
      emojiB: round.emojiB,
      roundNumber: round.roundNumber,
      totalRounds: rounds.length,
      tone: widget.tone,
      partnerName: widget.partnerName,
      isCustom: round.isCustom,
      picked: _picks[round.id],
      onPick: round.bothAnswered ? null : (choice) => _pick(_index, choice),
      onPrevious: _index > 0 ? () => _go(_index - 1) : null,
      partnerLockedIn: widget.playState?.partnerLockedIn ?? false,
      waitingToConnect: _waiting.isNotEmpty,
    );
  }
}
