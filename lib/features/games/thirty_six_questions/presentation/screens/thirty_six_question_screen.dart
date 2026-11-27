// lib/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart

import 'dart:async';

import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/core/services/app_content_visibility.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_answer_field.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_answers_so_far.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The question: the question, a field for the answer, Submit answer and
/// Skip question.
///
/// Drawn by the session router, from the chapter as read, and never
/// navigates forward: a send or a skip that worked has the chapter read
/// again, and the router draws what the chapter calls for -- the wait, the
/// reveal, or this round's new question.
class ThirtySixQuestionScreen extends ConsumerStatefulWidget {
  final String sessionId;
  final int chapter;

  /// Test seams (stories Wave 3), kept as they were. Each, when given,
  /// stands in for what the screen otherwise reads:
  ///
  /// - [loadOpenRound]: the round to answer (null: none to show), and its
  ///   question. Otherwise the chapter's [ThirtySixChapterSnapshot.openRound].
  /// - [readPartnerAnswered]: whether the partner has answered that round.
  ///   Otherwise [thirtySixPartnerAnsweredProvider]. Either way only `true`
  ///   is said: `false` does not mean the partner has not answered.
  /// - [watchRound]: tells the screen to ask that again, and returns its
  ///   cancel. Otherwise the screen asks again whenever the chapter has
  ///   been read again (the router reads it on every live event).
  ///
  /// The partner is also asked about when the screen opens and when Attune
  /// is on screen again. Nothing here reads Supabase directly any more.
  @visibleForTesting
  final Future<({String id, int number, String text})?> Function()?
  loadOpenRound;
  @visibleForTesting
  final Future<bool> Function(String roundId)? readPartnerAnswered;
  @visibleForTesting
  final VoidCallback Function(String roundId, VoidCallback onChange)?
  watchRound;

  const ThirtySixQuestionScreen({
    super.key,
    required this.sessionId,
    required this.chapter,
    this.loadOpenRound,
    this.readPartnerAnswered,
    this.watchRound,
  });

  @override
  ConsumerState<ThirtySixQuestionScreen> createState() =>
      _ThirtySixQuestionScreenState();
}

/// The control whose write was started last.
enum _Write { submit, skip }

/// Said above the buttons until the next write.
enum _Notice { noSkips, partnerAlready }

typedef _Round = ({String id, int number, String text});

const String _coachGame = '36_questions';

/// The room the tutorial's bubble sits in, between the question and the
/// field: around the whole body the bubble would sit on the far side from
/// the question, which is the field.
const double _coachRoom = 200;

/// Under this many characters, the player is asked first.
const int _shortAnswer = 20;

class _ThirtySixQuestionScreenState
    extends ConsumerState<ThirtySixQuestionScreen>
    with
        ThirtySixLegacyRoute<ThirtySixQuestionScreen>,
        GameWriteGates<ThirtySixQuestionScreen>,
        GameCoachReplay<ThirtySixQuestionScreen> {
  @override
  String get legacySessionId => widget.sessionId;

  final TextEditingController _answer = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// What the tutorial points at. The field's key also keeps the field, its
  /// words, cursor and focus, whatever is drawn above it.
  final GlobalKey _cardKey = GlobalKey();
  final GlobalKey _fieldKey = GlobalKey();

  /// Submit answer and Skip question, one at a time. Once one went
  /// through, until the chapter has been read again with data, nothing
  /// here takes a tap. Drawn again then, and still this screen, the buttons
  /// are the player's again.
  late final GameWriteGate _write = writeGate(
    rereading:
        () => thirtySixChapterRereading(
          ProviderScope.containerOf(context, listen: false),
          widget.sessionId,
        ),
  );

  /// The round being answered. Fixed for this screen: the router draws a
  /// new one for another round, or another question on this one.
  _Round? _round;

  /// The question the words in the field were typed for. Another question
  /// on screen with words in the field: the partner's skip changed it.
  String? _typedFor;

  /// What the round state last said. Only true is shown.
  bool? _partnerAnswered;

  /// The server refused a skip because the partner has answered.
  bool _partnerRefusedSkip = false;

  _Notice? _notice;
  _Write? _last;

  /// The write is past its question and at the server.
  bool _inFlight = false;

  bool _coaching = false;
  bool _coachMarked = false;
  bool _opened = false;
  bool _bindScheduled = false;
  VoidCallback? _unwatch;
  bool _watchingChapter = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // About to be replaced: the router that replaces it draws the question.
    if (openedByLegacyRoute) return;
    _coaching = !ref.read(gameCoachStoreProvider).seen(_coachGame);
    // Kept mounted behind the privacy cover (stories Wave 3), so a partner's
    // answer missed while away is asked about again on return.
    ref.listenManual<bool>(appContentVisibleProvider, (prev, next) {
      if (next && prev == false) unawaited(_checkPartner());
    });
    final load = widget.loadOpenRound;
    if (load != null) {
      load().then(
        (round) {
          if (round == null || !mounted) return;
          setState(() => _bind(round));
        },
        onError: (Object error) {
          debugPrint('36 Questions: the open round did not load: $error');
        },
      );
      return;
    }
    final open =
        ref
            .read(thirtySixChapterSnapshotProvider(widget.sessionId))
            .valueOrNull
            ?.openRound;
    if (open != null) {
      _bind((id: open.id, number: open.number, text: open.question));
    }
  }

  @override
  void dispose() {
    _unwatch?.call();
    _answer.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// This screen is about [round]: the words typed for it come back, and
  /// the partner is asked about.
  void _bind(_Round round) {
    _round = round;
    final draft = ref.read(thirtySixAnswerDraftProvider(widget.sessionId));
    if (draft != null && draft.roundId == round.id && draft.text.isNotEmpty) {
      _answer.text = draft.text;
      _typedFor = draft.question;
    }
    unawaited(_checkPartner());
    _watch(round.id);
  }

  void _watch(String roundId) {
    final watch = widget.watchRound;
    if (watch != null) {
      _unwatch?.call();
      _unwatch = watch(roundId, () {
        if (mounted) unawaited(_checkPartner());
      });
      return;
    }
    if (_watchingChapter) return;
    _watchingChapter = true;
    ref.listenManual<AsyncValue<ThirtySixChapterSnapshot?>>(
      thirtySixChapterSnapshotProvider(widget.sessionId),
      (prev, next) {
        // A read of the chapter came back with data: the partner may have
        // answered since (their row cannot be read, so it is asked).
        final reread =
            prev != null && prev.isLoading && !next.isLoading && next.hasValue;
        if (reread && !next.hasError) unawaited(_checkPartner());
      },
    );
  }

  /// Asks whether the partner has answered this round. A read that fails
  /// changes nothing.
  Future<void> _checkPartner() async {
    final round = _round;
    if (round == null) return;
    bool? answered;
    try {
      final seam = widget.readPartnerAnswered;
      answered =
          seam != null
              ? await seam(round.id)
              : await ref.read(thirtySixPartnerAnsweredProvider)(
                widget.sessionId,
              );
    } catch (error) {
      debugPrint('36 Questions: the partner could not be asked about: $error');
      return;
    }
    if (!mounted || answered == null || _round?.id != round.id) return;
    if (answered == _partnerAnswered) return;
    setState(() => _partnerAnswered = answered);
  }

  /// The question on [round] as read now.
  String _questionOf(_Round round, ThirtySixChapterSnapshot? chapter) {
    if (widget.loadOpenRound != null) return round.text;
    return chapter?.round(round.id)?.question ?? round.text;
  }

  ThirtySixChapterSnapshot? _chapter() =>
      ref.read(thirtySixChapterSnapshotProvider(widget.sessionId)).valueOrNull;

  void _onEdited(String text) {
    final round = _round;
    if (round == null) return;
    // Typed now, so typed for the question on screen now.
    final question = _questionOf(round, _chapter());
    _typedFor = question;
    ref.read(thirtySixAnswerDraftProvider(widget.sessionId).notifier).state =
        text.isEmpty
            ? null
            : ThirtySixAnswerDraft(
              roundId: round.id,
              question: question,
              text: text,
            );
    setState(() {
      if (text.isNotEmpty) _sawTutorial();
    });
  }

  /// Doing what the tutorial says counts as having seen it, and puts it
  /// away: otherwise a player who follows it is shown it on every
  /// question. Called inside a setState.
  void _sawTutorial() {
    _coaching = false;
    if (_coachMarked) return;
    _coachMarked = true;
    unawaited(ref.read(gameCoachStoreProvider).markSeen(_coachGame));
  }

  void _howToPlay() {
    replayCoach();
    setState(() => _coaching = true);
  }

  void _setInFlight(bool value) {
    _inFlight = value;
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    final round = _round;
    final text = _answer.text.trim();
    if (round == null || text.isEmpty || _write.quiet) return;
    // Read before the first await: once the answer is in, the router may
    // put the wait in this screen's place, and what follows still runs.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = widget.sessionId;
    setState(() {
      _notice = null;
      _last = _Write.submit;
      _sawTutorial();
    });
    final sent = await _write.run(() async {
      if (text.length < _shortAnswer && await _askShortAnswer() != true) {
        throw const GameWriteDeclined();
      }
      final userId = container.read(currentUserIdProvider);
      if (userId == null) throw StateError('signed out');
      _setInFlight(true);
      try {
        await container
            .read(thirtySixQuestionRepositoryProvider)
            .submitAnswer(roundId: round.id, userId: userId, answerText: text);
      } finally {
        _inFlight = false;
      }
    }, control: _Write.submit);
    // Failed: said in place, the words still there, and nothing read again.
    if (!sent) return;
    container.read(gameFeedbackProvider).fire(GameEvent.place);
    container.read(thirtySixAnswerDraftProvider(sessionId).notifier).state =
        null;
    // The visit first: the router then shows this round's wait, or its
    // reveal, once the chapter is back.
    final visit = container.read(thirtySixVisitProvider(sessionId).notifier);
    visit.state = visit.state.lookingAt(round.id);
    refreshThirtySixChapter(container, sessionId);
  }

  /// The server is the guard (it refuses a skip once the partner has
  /// answered, and a third skip); the app is the courtesy.
  Future<void> _skip() async {
    final round = _round;
    if (round == null || _write.quiet) return;
    // The chapter's count, as last read; the server keeps the limit.
    final skipsUsed = _chapter()?.skipsUsed ?? 0;
    if (skipsUsed >= 2) {
      setState(() => _notice = _Notice.noSkips);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = widget.sessionId;
    setState(() {
      _notice = null;
      _last = _Write.skip;
    });
    var refused = false;
    final skipped = await _write.run(() async {
      if (await _askSkip(skipsUsed) != true) throw const GameWriteDeclined();
      _setInFlight(true);
      try {
        await container
            .read(thirtySixQuestionRepositoryProvider)
            .useSkip(
              sessionId: sessionId,
              roundId: round.id,
              // The app's language, as the chapter's questions were chosen.
              locale: container.read(currentLocaleProvider).languageCode,
            );
      } on PostgrestException catch (error) {
        if (!error.message.contains('partner_answered')) rethrow;
        // Not a failure: the partner has answered this one, so it stays.
        refused = true;
        throw const GameWriteDeclined();
      } finally {
        _inFlight = false;
      }
      // The player's own skip: the words were for the question just
      // skipped, so the new question opens empty.
      container.read(thirtySixAnswerDraftProvider(sessionId).notifier).state =
          null;
    }, control: _Write.skip);
    if (refused) {
      // Nothing is read again: the round is as it was.
      if (mounted) {
        setState(() {
          _partnerRefusedSkip = true;
          _notice = _Notice.partnerAlready;
        });
      }
      return;
    }
    // Failed: said in place, and nothing read again.
    if (!skipped) return;
    container.read(gameFeedbackProvider).fire(GameEvent.tap);
    refreshThirtySixChapter(container, sessionId);
  }

  /// Opened from this screen's context, above the backdrop: in the game's
  /// dark theme, or it would be light in a light app.
  Future<bool?> _askShortAnswer() {
    return showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => gameDarkTheme(
            dialogContext,
            thirtySixTheme,
            child: AlertDialog(
              title: const Text('Short answer'),
              content: const Text(
                'Your answer is quite short. A sentence or two is enough.\n\n'
                'Do you want to submit it anyway?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Keep writing'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Submit anyway'),
                ),
              ],
            ),
          ),
    );
  }

  Future<bool?> _askSkip(int skipsUsed) {
    final left = 2 - skipsUsed;
    return showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => gameDarkTheme(
            dialogContext,
            thirtySixTheme,
            child: AlertDialog(
              title: const Text('Skip this question?'),
              content: Text(
                'A replacement question will be selected. '
                'You have $left skip${left > 1 ? 's' : ''} remaining.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Opened by its older route: about to hand over to the session router,
    // which shows whatever the chapter calls for.
    if (openedByLegacyRoute) return const ThirtySixLoadingScreen();
    final chapter =
        ref
            .watch(thirtySixChapterSnapshotProvider(widget.sessionId))
            .valueOrNull;
    if (_round == null && widget.loadOpenRound == null && !_bindScheduled) {
      final open = chapter?.openRound;
      if (open != null) {
        // Not while building: the words typed for it go into the field.
        _bindScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _round != null) return;
          setState(
            () =>
                _bind((id: open.id, number: open.number, text: open.question)),
          );
        });
      }
    }
    final round = _round;
    if (round == null) return const ThirtySixLoadingScreen();

    final question = _questionOf(round, chapter);
    // Never waited for: no name is "your partner".
    final partnerName = ref.watch(partnerNameProvider).valueOrNull;
    final partner = GameStrings.partnerLabel(partnerName, sentenceStart: true);
    final partnerAnswered = _partnerAnswered == true || _partnerRefusedSkip;
    final textTheme = Theme.of(context).textTheme;

    final quiet = _write.quiet;
    final hasWords = _answer.text.trim().isNotEmpty;
    final sending = _last == _Write.submit && (_inFlight || _write.written);
    final skipping = _last == _Write.skip && (_inFlight || _write.written);
    final swapped = hasWords && _typedFor != null && _typedFor != question;
    final String? failure =
        !_write.failed
            ? null
            : _last == _Write.skip
            ? 'The question could not be skipped. Try again.'
            : 'Your answer could not be sent. Try again.';
    final String? notice = switch (_notice) {
      _Notice.noSkips => 'No skips remaining (max 2 per chapter)',
      _Notice.partnerAlready => '$partner has already answered this one.',
      null =>
        swapped
            ? 'This question was swapped. Your words are still here.'
            : null,
    };

    return ThirtySixScaffold(
      chapter: widget.chapter,
      question: round.number,
      questions: thirtySixQuestionsPerChapter,
      // How to play, on this screen, is the tutorial again.
      onHowToPlay: _howToPlay,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (failure != null)
            GameWriteStatus(working: false, failed: true, failureText: failure)
          // Skip is the quieter button: its ring is here.
          else if (skipping)
            const GameWriteStatus(working: true, failed: false)
          else if (notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GameFailureLine(text: notice),
            ),
          GamePrimaryButton(
            label: 'Submit answer',
            busy: sending,
            onTap: !quiet && hasWords ? _submit : null,
          ),
          if (!partnerAnswered) ...[
            const SizedBox(height: 12),
            GameSecondaryButton(
              label: 'Skip question',
              onTap: quiet ? null : _skip,
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThirtySixQuestionCard(key: _cardKey, question: question),
          if (_coaching) ...[
            const SizedBox(height: 8),
            GameCoach(
              gameType: _coachGame,
              // Shown whenever this screen draws it: it is drawn only for a
              // first-time player and for How to play.
              force: true,
              replay: coachReplay,
              onDone: () {
                if (mounted) setState(() => _coaching = false);
              },
              steps: [
                GameCoachStep(
                  text: 'Read the question. There is no clock.',
                  target: _cardKey,
                ),
                GameCoachStep(
                  text: 'Write your answer. A sentence or two is enough.',
                  target: _fieldKey,
                ),
                GameCoachStep(
                  text:
                      '$partner answers the same question. You see each '
                      'other\'s answers once you have each answered.',
                ),
              ],
              child: const SizedBox(height: _coachRoom, width: double.infinity),
            ),
          ],
          const SizedBox(height: 24),
          // White: the body sits on the game's colour.
          Text(
            'Your answer',
            style: textTheme.titleSmall?.copyWith(
              color: GameTheme.onGround,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GameAnswerField(
            key: _fieldKey,
            controller: _answer,
            focusNode: _focus,
            readOnly: quiet,
            hint: 'A sentence or two is enough...',
            maxLength: 400,
            onChanged: _onEdited,
          ),
          const SizedBox(height: 10),
          _line(
            Icons.lock_outline_rounded,
            '$partner sees your answer once you have each answered.',
            textTheme,
          ),
          if (partnerAnswered) ...[
            const SizedBox(height: 8),
            _line(
              Icons.check_circle_rounded,
              '$partner has answered this one.',
              textTheme,
            ),
          ],
          if (chapter?.anyRevealed ?? false) ...[
            const SizedBox(height: 20),
            GameSecondaryButton(
              label: 'See answers so far',
              onTap:
                  () => openThirtySixAnswersSoFar(
                    context,
                    sessionId: widget.sessionId,
                    chapter: widget.chapter,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text, TextTheme textTheme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: GameTheme.onGround),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: GameTheme.onGround,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
