import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/state/pool_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A pool invitation, in either of its faces: to the partner it was sent
/// to (Join, Not now), and to the player who sent it (Cancel invitation).
/// As ChessInvitationScreen, on the shared [GameInviteScreen], with the
/// facts that matter before a first shot: who breaks, and no clock.
///
/// Drawn by the session router on the reading it stands on, and never
/// navigates forward: a write that worked has the game read again, and the
/// router draws what the game now is. Not now and Cancel invitation are
/// sent only for a game still invited (poolEndWhile): one that worked
/// leaves by the game's own route; one that found the game had moved ends
/// nothing, and the game is drawn as that read found it.
class PoolInvitationScreen extends ConsumerStatefulWidget {
  const PoolInvitationScreen({
    super.key,
    required this.reading,
    required this.sent,
    this.partnerName,
  });

  /// The game as last read; its session is not null.
  final PoolReading reading;

  /// True: the viewer sent it (poolStepFor decides).
  final bool sent;

  /// Null: "your partner".
  final String? partnerName;

  @override
  ConsumerState<PoolInvitationScreen> createState() =>
      _PoolInvitationScreenState();
}

/// The control whose write was tapped last.
enum _Write { join, decline }

class _PoolInvitationScreenState extends ConsumerState<PoolInvitationScreen>
    with GameWriteGates<PoolInvitationScreen> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  String get _sessionId => widget.reading.session!.sessionId;

  bool _rereading() => poolRereading(
    ProviderScope.containerOf(context, listen: false),
    _sessionId,
  );

  late final GameWriteGate _join = writeGate(rereading: _rereading);
  late final GameWriteGate _decline = writeGate(rereading: _rereading);

  _Write? _last;

  /// The landing page's Join failed just before this opened: its failure
  /// line shows from the first frame, until a write is tried here.
  bool _joinFailedBefore = false;

  @override
  void initState() {
    super.initState();
    final joinFailed = poolJoinFailedProvider(_sessionId);
    if (widget.sent || !ref.read(joinFailed)) return;
    _joinFailedBefore = true;
    _last = _Write.join;
    final container = ProviderScope.containerOf(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(joinFailed.notifier).state = false;
    });
  }

  bool get _quiet => _join.quiet || _decline.quiet;

  Future<void> _joinGame() async {
    if (_quiet) return;
    // Read before the first await: the re-read is asked for even if this
    // screen has gone by then.
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    final gateway = container.read(poolGatewayProvider);
    _last = _Write.join;
    _joinFailedBefore = false;
    await _join.run(() async {
      try {
        await gateway.acceptSession(sessionId);
      } on PoolApiError catch (error) {
        // The game has moved on (joined already, cancelled, lapsed): not a
        // failure. It is read again and shows where it now is.
        if (!poolRefusalIsNews(error.code) &&
            error.code != 'NOT_FOUND' &&
            error.code != 'FORBIDDEN') {
          rethrow;
        }
      }
      // The last step, synchronously: the game is read again.
      poolWriteLanded(container, sessionId);
    }, control: _Write.join);
  }

  /// Not now, and Cancel invitation: sent only for a game still invited.
  Future<void> _declineGame() async {
    if (_quiet) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final sessionId = _sessionId;
    _last = _Write.decline;
    _joinFailedBefore = false;
    var moved = false;
    final declined = await _decline.run(() async {
      final news = await poolEndWhile(container, sessionId, status: 'invited');
      if (news != null) moved = true;
    }, control: _Write.decline);
    if (!declined || moved || !mounted) return;
    leaveGameByItsRoute(context, reread: () {});
  }

  @override
  Widget build(BuildContext context) =>
      widget.sent ? _sentFace() : _receivedFace();

  bool get _failed =>
      _last == _Write.join
          ? _join.failed || _joinFailedBefore
          : _last == _Write.decline && _decline.failed;

  String get _failureText =>
      _last == _Write.join ? PoolStrings.joinFailed(l) : GameText.notThrough(l);

  bool get _declining => _decline.busy != null || _decline.written;

  /// Who breaks and no clock: the same on both faces.
  List<GameInviteFact> get _facts {
    final session = widget.reading.session!;
    final iBreak = session.breakerId == widget.reading.viewerId;
    return [
      (
        icon: Icons.flag_outlined,
        label:
            iBreak
                ? PoolStrings.inviteYouBreak(l)
                : PoolStrings.inviteTheyBreak(l, widget.partnerName),
      ),
      (icon: Icons.timer_off_outlined, label: PoolStrings.inviteNoClock(l)),
    ];
  }

  Widget _receivedFace() {
    final quiet = _quiet;
    return GameInviteScreen(
      definition: poolGame,
      status: PoolStrings.inviteWaitingForYou(l),
      heading: PoolStrings.inviteHeading(l, widget.partnerName),
      facts: _facts,
      note: PoolStrings.inviteNote(l),
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GamePrimaryButton(
            label: PoolStrings.join(l),
            busy: _join.busy != null || _join.written,
            onTap: quiet ? null : _joinGame,
          ),
          const SizedBox(height: 12),
          GameSecondaryButton(
            label: PoolStrings.notNow(l),
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
    );
  }

  Widget _sentFace() {
    final quiet = _quiet;
    return GameInviteScreen(
      definition: poolGame,
      status: PoolStrings.captionInvitationSent(l),
      heading: PoolStrings.inviteSentHeading(l, widget.partnerName),
      facts: _facts,
      note: PoolStrings.inviteNote(l),
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameWriteStatus(
            working: _declining,
            failed: _failed,
            failureText: _failureText,
          ),
          GameSecondaryButton(
            label: PoolStrings.cancelInvitation(l),
            onTap: quiet ? null : _declineGame,
          ),
        ],
      ),
    );
  }
}
