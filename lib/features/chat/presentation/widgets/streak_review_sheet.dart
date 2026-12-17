import 'package:attune/features/chat/domain/services/streak_recording_session.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The step between recording and sending: send, or cancel.
///
/// Deliberately just those two. A streak is a fast, casual thing — the
/// value is in sending it, not composing it — so there is no caption
/// field, and whether replays are allowed is a persistent choice in chat
/// settings rather than a decision to make on every send.
///
/// It exists at all because a streak should not fly away the instant a
/// finger lifts: a mis-hold would otherwise be unrecallable.
class StreakReviewSheet extends StatelessWidget {
  const StreakReviewSheet({
    super.key,
    required this.segments,
    required this.onSend,
    required this.onDiscard,
  });

  final List<StreakSegment> segments;
  final VoidCallback onSend;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final seconds =
        segments
            .fold<Duration>(Duration.zero, (sum, s) => sum + s.duration)
            .inSeconds;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            // Just the length. A streak is always one clip now, so a count
            // said nothing — and the duration is the only thing worth
            // knowing before deciding whether to send.
            //
            // A photo has no length, so "0s" would be both wrong and the
            // only thing this sheet says about the take (spec §6.3 step 3
            // adds photos here). It gets the media kind instead.
            seconds == 0
                ? AppLocalizations.of(context)!.chat_previewPhoto
                : AppLocalizations.of(context)!.chat_secondsShort(seconds),
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDiscard,
                  child: Text(AppLocalizations.of(context)!.chat_cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: onSend,
                  child: Text(AppLocalizations.of(context)!.chat_send),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
