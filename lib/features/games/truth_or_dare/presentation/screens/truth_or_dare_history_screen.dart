// lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TruthOrDareHistoryScreen extends ConsumerStatefulWidget {
  const TruthOrDareHistoryScreen({super.key});

  @override
  ConsumerState<TruthOrDareHistoryScreen> createState() =>
      _TruthOrDareHistoryScreenState();
}

class _TruthOrDareHistoryScreenState
    extends ConsumerState<TruthOrDareHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Kept for the app run: read again each time this opens, so a game
    // finished since shows, and a read that failed is asked again. Through
    // the container: the screen's own ref cannot be used before initState
    // has finished.
    ProviderScope.containerOf(
      context,
      listen: false,
    ).invalidate(truthOrDareSessionHistoryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(truthOrDareSessionHistoryProvider);

    return TruthOrDareScaffold(
      title: l.games_truthOrDare_pastGames,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(truthOrDareSessionHistoryProvider);
          await ref.read(truthOrDareSessionHistoryProvider.future);
        },
        child: historyAsync.when(
          loading:
              () => Center(
                // Holds still under reduced motion, unlike a spinner.
                child: TruthOrDareWaitingMark(color: palette.ink),
              ),
          error:
              (_, __) => _HistoryMessage(
                icon: Icons.cloud_off_rounded,
                title: l.games_truthOrDare_wentWrongGoBack,
              ),
          data: (sessions) {
            if (sessions.isEmpty) {
              return _HistoryMessage(
                icon: Icons.history_outlined,
                title: l.games_truthOrDare_noHistory,
                message: l.games_truthOrDare_noHistoryBody,
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: sessions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final session = sessions[index];
                final date =
                    DateTime.parse(session['created_at'] as String).toLocal();
                final tone = session['tone'] as String;
                final truthsCount = session['truths_count'] ?? 0;
                final daresCount = session['dares_count'] ?? 0;
                final totalRounds = truthsCount + daresCount;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.panel,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Game icon
                          const Text('🎲', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l.games_platform_name_truthOrDare,
                              style: textTheme.titleSmall?.copyWith(
                                color: palette.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          // Tone badge
                          _Chip(
                            label: truthOrDareToneLabel(l, tone),
                            color:
                                TruthOrDarePalette.of(
                                  context,
                                  tone: tone,
                                ).toneAccent,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        MyDateFormat.toDate(date),
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.mutedInk,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Stats
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Chip(
                            label: l.games_truthOrDare_truthsChip(truthsCount),
                            color: palette.truth,
                          ),
                          _Chip(
                            label: l.games_truthOrDare_daresChip(daresCount),
                            color: palette.dare,
                          ),
                          _Chip(
                            label: l.games_truthOrDare_roundsChip(totalRounds),
                            color: palette.ink,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// A small label on a faint fill of [color], with a dot of it.
///
/// The words are white, not [color]: on the dark panel the faintest tone,
/// Intimate's violet, fell under 4.5:1 at this size. The colour is still
/// what tells the chips apart.
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: TruthOrDarePalette.of(context).ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// The empty and failed states: an icon, a heading and a line under it,
/// in white, as they sit on the game's red. Scrollable, so a pull still
/// refreshes.
class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({required this.icon, required this.title, this.message});

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: palette.panel,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 34, color: palette.ink),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        message!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.ink,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
