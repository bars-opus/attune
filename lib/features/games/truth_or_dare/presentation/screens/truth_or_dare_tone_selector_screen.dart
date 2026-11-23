import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/community/presentation/widgets/community_questions_entry.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TruthOrDareToneSelectorScreen extends ConsumerStatefulWidget {
  const TruthOrDareToneSelectorScreen({super.key});

  @override
  ConsumerState<TruthOrDareToneSelectorScreen> createState() =>
      _TruthOrDareToneSelectorScreenState();
}

class _TruthOrDareToneSelectorScreenState
    extends ConsumerState<TruthOrDareToneSelectorScreen> {
  String _selectedTone = 'connecting';
  bool _isStarting = false;

  Future<void> _startGame() async {
    if (_isStarting) return;
    // Busy before the first wait, so a second tap meanwhile starts nothing.
    setState(() => _isStarting = true);
    try {
      final sessionId = await startTruthOrDare(
        context,
        ref,
        tone: _selectedTone,
      );
      if (sessionId == null || !mounted) return;
      // pushReplacementNamed, not Navigator.pushReplacement with a
      // MaterialPageRoute: this screen is a GoRouter page-based route, and
      // completing one imperatively throws
      //
      //   'A page-based route cannot be completed using imperative api'
      //
      // The session was already created by then, so the game existed and
      // only the navigation failed -- which surfaced as "Could not start
      // Truth or Dare right now."
      context.pushReplacementNamed(
        'truthOrDareSessionRouter',
        extra: sessionId,
      );
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Palette follows the CURRENT selection, so tapping a tone repaints
    // the whole screen in it. The choice is otherwise invisible until the
    // game has already started, which makes it feel like a label rather
    // than a decision.
    final palette = TruthOrDarePalette.of(context, tone: _selectedTone);
    final textTheme = Theme.of(context).textTheme;

    return TruthOrDareScaffold(
      title: 'Set the tone',
      tone: _selectedTone,
      scrollable: true,
      bottom: TruthOrDarePrimaryAction(
        label: 'Start the game',
        icon: Icons.play_arrow_rounded,
        busy: _isStarting,
        onPressed: _isStarting ? null : _startGame,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'How light or deep should this one get?',
            style: textTheme.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          Gap(Spacing.xs.h),
          Text(
            'You can pick a different tone next time.',
            style: textTheme.bodySmall?.copyWith(color: palette.mutedInk),
          ),
          Gap(Spacing.lg.h),
          ...truthOrDareTones.map((tone) {
            final selected = _selectedTone == tone.id;
            final accent =
                TruthOrDarePalette.of(context, tone: tone.id).toneAccent;

            return Padding(
              padding: EdgeInsets.only(bottom: Spacing.sm.h),
              child: Semantics(
                button: true,
                selected: selected,
                label: tone.label,
                child: GestureDetector(
                  onTap: () {
                    if (_selectedTone == tone.id) return;
                    setState(() => _selectedTone = tone.id);
                    ref.read(hapticsProvider).selection();
                    ref.read(soundServiceProvider).play(AppSound.gameTap);
                  },
                  child: AnimatedContainer(
                    duration:
                        reduceMotionOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.all(Spacing.md.w),
                    decoration: BoxDecoration(
                      color:
                          selected
                              ? accent.withValues(alpha: 0.12)
                              : palette.panel,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? accent : palette.line,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(tone.emoji, style: const TextStyle(fontSize: 26)),
                        Gap(Spacing.md.w),
                        Expanded(
                          child: Text(
                            tone.label,
                            style: textTheme.titleMedium?.copyWith(
                              color: palette.ink,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                        AnimatedScale(
                          scale: selected ? 1 : 0,
                          duration:
                              reduceMotionOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: accent,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          Gap(Spacing.lg.h),
          const CommunityQuestionsEntry(typeFilter: 'Truth'),
        ],
      ),
    );
  }
}
