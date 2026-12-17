import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_artwork.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// After locking in all ten (all at once, owner 2026-12-13): the player's
/// answers are final, and the partner is still answering theirs. Counts
/// only: nothing of the partner's picks shows before the reveal.
class WaitingScreen extends ConsumerStatefulWidget {
  const WaitingScreen({
    super.key,
    required this.sessionId,
    required this.totalRounds,
    this.partnerName = 'Partner',
    this.lockedAt,
  });

  final String sessionId;
  final int totalRounds;
  final String partnerName;

  /// When the player locked in; the nudge is offered two hours after.
  final DateTime? lockedAt;

  @override
  ConsumerState<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends ConsumerState<WaitingScreen> {
  Timer? _reminderTimer;
  bool _showRemindButton = false;
  bool _isSendingReminder = false;

  Timer? _handoff;

  /// How long the round stays on screen before the game hands off to the
  /// chat card.
  ///
  /// Matches the session games' grace window rather than the shorter
  /// RoundHandoff pause: partners playing in the same room answer within
  /// seconds, and bouncing them out only to tap back in would be worse
  /// than a brief wait. Past this they are not in the same room.
  static const _graceWindow = Duration(seconds: 20);

  @override
  void initState() {
    super.initState();
    _timeReminder();

    // The answers are locked in; the game is with the partner, who may
    // finish in an hour. Holding the player on a spinner until
    // then made the game feel broken -- the chat card carries the state
    // better than a screen nobody is looking at.
    _handoff = Timer(_graceWindow, _leaveToChat);
  }

  /// Leaves the game the way its back arrow does: back to the page it was
  /// opened from (the chat, for a chat card), or the app's home when
  /// nothing is behind it. Not while anything is open over the wait (the
  /// settings sheet, How to play, the "Leave for now?" question): the
  /// player opened it, and it is not closed under them. That hand-off is
  /// then skipped, not tried again: the player is looking at the game, and
  /// leaves it themselves.
  void _leaveToChat() {
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    leaveGameScreen(context);
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    _handoff?.cancel();
    super.dispose();
  }

  /// The nudge is offered two hours after the lock-in (the server's rule).
  void _timeReminder() {
    _reminderTimer?.cancel();
    final elapsed = DateTime.now().difference(
      widget.lockedAt ?? DateTime.now(),
    );
    final reminderDelay = const Duration(hours: 2) - elapsed;
    if (reminderDelay <= Duration.zero) {
      _showRemindButton = true;
    } else {
      _showRemindButton = false;
      _scheduleReminder(reminderDelay);
    }
  }

  @override
  void didUpdateWidget(covariant WaitingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The lock-in time can arrive after the screen opened (the play state
    // read again): the nudge follows the time the server holds.
    if (oldWidget.lockedAt != widget.lockedAt) _timeReminder();
  }

  void _enableRemindButton() {
    if (mounted) setState(() => _showRemindButton = true);
  }

  void _scheduleReminder(Duration delay) {
    _reminderTimer?.cancel();
    _reminderTimer = Timer(delay, _enableRemindButton);
  }

  Future<void> _sendReminder() async {
    if (_isSendingReminder) return;
    setState(() => _isSendingReminder = true);

    try {
      ref.invalidate(sendReminderProvider(widget.sessionId));
      await ref.read(sendReminderProvider(widget.sessionId).future);
      if (!mounted) return;
      // A tap felt and no sound: no game event is that alone, so the gear's
      // Vibration switch is asked here.
      if (ref.read(gamePrefsProvider).haptics) {
        ref.read(hapticsProvider).light();
      }
      final l = AppLocalizations.of(context)!;
      final partner = thisOrThatPartnerLabel(l, widget.partnerName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.games_thisOrThat_nudgeSent(partner))),
      );
      setState(() => _showRemindButton = false);
      _scheduleReminder(const Duration(hours: 4));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.games_thisOrThat_reminderFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSendingReminder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThisOrThatPalette.of(context);
    // "your partner" when the name is not known, never "Partner".
    final l = AppLocalizations.of(context)!;
    final partner = thisOrThatPartnerLabel(l, widget.partnerName);
    // No count of the partner's answers (owner 2026-12-14): nobody is
    // watched or hurried.

    return ThisOrThatGameScaffold(
      onBack: _showExitConfirmation,
      child: ThisOrThatCentredBody(
        builder:
            (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 4),
                // The game's own two cards, in place of a waiting mark
                // (owner 2026-12-14). Decorative: the words say it all.
                ExcludeSemantics(
                  child: SizedBox.square(
                    key: const ValueKey('tot-waiting-cards'),
                    dimension: 128,
                    child: thisOrThatArtwork(
                      context,
                      thisOrThatTheme,
                      animate: !reduceMotionOf(context),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // The player's side: final, sealed (owner 2026-12-13).
                Container(
                  key: const ValueKey('tot-locked-seal'),
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: GameTheme.tile,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_rounded,
                    size: 26,
                    color: GameTheme.tileInk,
                  ),
                ),
                const SizedBox(height: 16),
                // Not "is answering": the app cannot tell whether the
                // partner is in the game now (owner 2026-12-14).
                Text(
                  l.games_thisOrThat_waitingFor(partner),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.games_thisOrThat_captionLockedIn,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: GameTheme.onGround,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.games_thisOrThat_revealOpens,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: palette.mutedInk,
                    height: 1.4,
                    letterSpacing: 0,
                  ),
                ),
                if (_showRemindButton) ...[
                  const SizedBox(height: 24),
                  GameSecondaryButton(
                    // While it is on its way the button says so, and takes no
                    // second tap.
                    label: _isSendingReminder
                            ? l.games_thisOrThat_sending
                            : l.games_thisOrThat_nudge(partner),
                    onTap: _isSendingReminder ? null : _sendReminder,
                  ),
                ],
              ],
            ),
      ),
    );
  }

  Future<void> _showExitConfirmation() async {
    final l = AppLocalizations.of(context)!;
    final exit = await showDialog<bool>(
      context: context,
      builder:
          (context) => thisOrThatDarkTheme(
            context,
            child: AlertDialog(
              title: Text(l.games_thisOrThat_leaveForNowTitle),
              content: Text(l.games_thisOrThat_leaveForNowBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l.games_thisOrThat_keepWaiting),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l.games_thisOrThat_leaveGame),
                ),
              ],
            ),
          ),
    );
    if (exit == true && mounted) leaveGameScreen(context);
  }
}
