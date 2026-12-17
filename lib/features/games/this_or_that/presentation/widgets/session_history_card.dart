import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SessionHistoryCard extends StatelessWidget {
  const SessionHistoryCard({
    super.key,
    required this.session,
    required this.onHide,
    required this.onTap,
  });

  final ThisOrThatSession session;
  final VoidCallback onHide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final palette = ThisOrThatPalette.of(context);
    final showPercentage = session.matchPercentage >= 60;

    return Material(
      color: palette.panel.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.thisSurface,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.style_rounded,
                      size: 21,
                      color: palette.thisColor,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _toneLabel(l, session.tone),
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(
                            color: palette.ink,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(
                            context,
                            session.completedAt ?? session.createdAt,
                          ),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: palette.mutedInk,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l.games_thisOrThat_gameOptions,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: palette.mutedInk,
                    ),
                    onSelected: (value) {
                      if (value == 'hide') onHide();
                    },
                    itemBuilder:
                        (_) => [
                          PopupMenuItem(
                            value: 'hide',
                            child: Row(
                              children: [
                                const Icon(Icons.visibility_off_outlined),
                                const SizedBox(width: 10),
                                Text(l.games_thisOrThat_hideFromView),
                              ],
                            ),
                          ),
                        ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      showPercentage
                          ? l.games_thisOrThat_sharedPicks(session.matchCount)
                          : l.games_thisOrThat_differentPerspectives,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  Text(
                    showPercentage
                        ? '${session.matchPercentage.round()}%'
                        : l.games_thisOrThat_roundsCount(
                          session.totalRoundsCompleted,
                        ),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color:
                          showPercentage
                              ? palette.thisColor
                              : palette.thatColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: palette.mutedInk,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _toneLabel(AppLocalizations l, String tone) {
    if (tone.isEmpty) return l.games_platform_name_thisOrThat;
    return l.games_thisOrThat_toneGame(thisOrThatToneName(l, tone));
  }

  static String _formatDate(BuildContext context, DateTime date) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);
}
