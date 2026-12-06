import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/state/word_hunt_provider.dart'
    show wordHuntGatewayProvider;
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A hunt's invitation, in either of its faces: to the partner it was sent
/// to (Join the hunt, Not now), and to the player who sent it (Cancel
/// invitation).
///
/// Drawn by the session router on the reading it stands on, and never
/// navigates forward: a write that worked has the hunt read again, and the
/// router draws what the hunt now is. Not now and Cancel invitation that
/// worked leave by the game's own route.
class WordHuntInvitationScreen extends ConsumerStatefulWidget {
  const WordHuntInvitationScreen({
    super.key,
    required this.reading,
    required this.sent,
    this.partnerName,
  });

  /// The hunt as last read; its session is not null.
  final WordHuntReading reading;

  /// True: the viewer sent it. Decided from the reading by whoever draws
  /// this (wordHuntStepFor), never from an account id kept on the phone.
  final bool sent;

  /// Null: "your partner".
  final String? partnerName;

  @override
  ConsumerState<WordHuntInvitationScreen> createState() =>
      _WordHuntInvitationScreenState();
}

/// The control whose write was tapped last.
enum _Write { join, decline }

class _WordHuntInvitationScreenState
    extends ConsumerState<WordHuntInvitationScreen>
    with GameWriteGates<WordHuntInvitationScreen> {
  String get _sessionId => widget.reading.session!.sessionId;

  bool _rereading() => wordHuntRereading(
    ProviderScope.containerOf(context, listen: false),
    _sessionId,
  );

  /// Join the hunt. Once it went through, until the hunt has been read
  /// again with data, nothing here takes a tap.
  late final GameWriteGate _join = writeGate(rereading: _rereading);

  /// Not now and Cancel invitation: the one decline of either face.
  late final GameWriteGate _decline = writeGate(rereading: _rereading);

  _Write? _last;

  /// The landing page's Join failed just before this opened: its failure
  /// line is shown from the first frame, until a write is tried here.
  bool _joinFailedBefore = false;

  @override
  void initState() {
    super.initState();
    final joinFailed = wordHuntJoinFailedProvider(_sessionId);
    if (!ref.read(joinFailed)) return;
    _joinFailedBefore = true;
    _last = _Write.join;
    final container = ProviderScope.containerOf(context, listen: false);
    // Said once: cleared after this frame, never while the tree is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(joinFailed.notifier).state = false;
    });
  }

  bool get _quiet => _join.quiet || _decline.quiet;

  Future<void> _joinHunt() async {
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(wordHuntGatewayProvider);
    // Either gate quiet refuses this one too: Join and Not now tapped in one
    // frame write once (the other button is disabled only at the next build).
    if (_quiet) return;
    _last = _Write.join;
    _joinFailedBefore = false;
    await _join.run(() async {
      try {
        await gateway.acceptSession(sessionId);
      } on WordHuntApiError catch (error) {
        // The hunt has moved on (joined already, cancelled, lapsed): not a
        // failure. It is read again and shows where it now is.
        if (!wordHuntRefusalIsNews(error.code)) rethrow;
      }
      // The last step, synchronously: the hunt is read again.
      wordHuntWriteLanded(container, sessionId);
    }, control: _Write.join);
  }

  /// Not now, and Cancel invitation: sent only for a hunt still invited.
  /// The invitation ends, and the player is taken back where they came
  /// from; no longer an invitation, nothing is ended and it is drawn as it
  /// now is.
  Future<void> _declineHunt() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(wordHuntGatewayProvider);
    // Either gate quiet refuses this one too: Join and Not now tapped in one
    // frame write once (the other button is disabled only at the next build).
    if (_quiet) return;
    _last = _Write.decline;
    _joinFailedBefore = false;
    var moved = false;
    final declined = await _decline.run(() async {
      try {
        // Ended only while it is still an invitation: a Cancel crossing
        // the partner's Join ends nothing (STATE_CHANGED).
        await gateway.declineSession(sessionId, whileStatus: 'invited');
      } on WordHuntApiError catch (error) {
        if (error.code != 'STATE_CHANGED' &&
            !wordHuntRefusalIsNews(error.code)) {
          rethrow;
        }
        // The partner joined, or it ended: nothing was ended. Shown where
        // it now is, here, with nothing said.
        moved = true;
        wordHuntWriteLanded(container, sessionId);
      }
    }, control: _Write.decline);
    // Failed: said in place, and nothing is read again. Moved: read again.
    if (!declined || moved) return;
    // Where the couple stands has changed: dropped before leaving.
    container.invalidate(wordHuntStandingProvider);
    void reread() => wordHuntWriteLanded(container, sessionId);
    if (!mounted) {
      reread();
      return;
    }
    // Decided now, from the game's own route, with nothing awaited: a sheet
    // opened over the screen while the write ran is closed, never taken
    // for the way back. With nowhere to go back to, the hunt is read again
    // and shows that it has ended.
    leaveGameByItsRoute(context, reread: reread);
  }

  @override
  Widget build(BuildContext context) {
    return widget.sent ? _sentFace() : _receivedFace();
  }

  bool get _failed =>
      _last == _Write.join
          ? _join.failed || _joinFailedBefore
          : _last == _Write.decline && _decline.failed;

  String get _failureText =>
      _last == _Write.join
          ? WordHuntStrings.joinFailed
          : GameStrings.notThrough;

  bool get _declining => _decline.busy != null || _decline.written;

  Widget _receivedFace() {
    final quiet = _quiet;
    return WordHuntScaffold(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Join is the primary and shows its own ring; Not now's is here.
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GamePrimaryButton(
            label: WordHuntStrings.join,
            // In, and the hunt being read again: it is on its way.
            busy: _join.busy != null || _join.written,
            onTap: quiet ? null : _joinHunt,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: WordHuntStrings.notNow,
            onTap: quiet ? null : _declineHunt,
          ),
        ],
      ),
      child: GameMessage(
        icon: wordHuntGame.icon,
        title: WordHuntStrings.invitationTitle(widget.partnerName),
        message: WordHuntStrings.invitationBody,
      ),
    );
  }

  Widget _sentFace() {
    final quiet = _quiet;
    return WordHuntScaffold(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cancel invitation is the quieter button: the ring is here.
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GameSecondaryButton(
            label: WordHuntStrings.cancelInvitation,
            onTap: quiet ? null : _declineHunt,
          ),
        ],
      ),
      child: GameMessage(
        icon: Icons.send_rounded,
        title: WordHuntStrings.sentTitle(widget.partnerName),
        message: WordHuntStrings.sentBody(widget.partnerName),
        below: const GameWaitingMark(),
      ),
    );
  }
}
