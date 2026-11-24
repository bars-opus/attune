// lib/features/games/truth_or_dare/presentation/widgets/custom_truth_or_dare_card.dart
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One of the player's prompts, or one their partner shared, on a dark
/// panel.
///
/// Each write reads a provider that keeps its answer for the app's life,
/// keyed by what it was asked: asked the same thing twice -- making a
/// prompt private a second time, say -- it would hand back the first
/// answer without writing. So each write drops the cached answer first.
class CustomTruthOrDareCard extends ConsumerStatefulWidget {
  final CustomTruthOrDareQuestion question;
  final bool isOwnQuestion;
  final VoidCallback? onDeleted;
  final VoidCallback? onPrivacyChanged;
  final VoidCallback? onSharedChanged;
  final VoidCallback? onReported;

  const CustomTruthOrDareCard({
    super.key,
    required this.question,
    required this.isOwnQuestion,
    this.onDeleted,
    this.onPrivacyChanged,
    this.onSharedChanged,
    this.onReported,
  });

  @override
  ConsumerState<CustomTruthOrDareCard> createState() =>
      _CustomTruthOrDareCardState();
}

enum _PromptAction { privacy, delete, report }

/// Delete's red on the dark menu: Material's red A100. The app's error red,
/// #C62828, is too dark to read on this ground; this one reaches well over
/// 4.5:1 on it.
const Color _deleteRed = Color(0xFFFF8A80);

class _CustomTruthOrDareCardState extends ConsumerState<CustomTruthOrDareCard> {
  bool _busy = false;

  CustomTruthOrDareQuestion get question => widget.question;

  String get _toneDisplay {
    for (final tone in truthOrDareTones) {
      if (tone.id == question.tone) return '${tone.emoji} ${tone.label}';
    }
    return truthOrDareToneLabel(question.tone);
  }

  String get _typeDisplay {
    return question.questionType == 'truth' ? '🗣 Truth' : '🎯 Dare';
  }

  /// Runs one write, once at a time, and says so in plain words if it
  /// does not go through.
  Future<void> _run(
    Future<void> Function() write,
    VoidCallback? onSuccess,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    var written = false;
    try {
      await write();
      written = true;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That change did not go through. Try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    // Outside the try: a throw from the parent's callback is the parent's,
    // not a write that failed.
    if (written) onSuccess?.call();
  }

  Future<void> _delete() async {
    final error = gameMaterialTheme(context, truthOrDareTheme).colorScheme.error;
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => truthOrDareDarkTheme(
            dialogContext,
            child: AlertDialog(
              title: const Text('Delete question?'),
              content: const Text(
                'This question will be removed for you and your partner.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: TextButton.styleFrom(foregroundColor: error),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
    );
    if (confirm != true || !mounted) return;
    final delete = deleteCustomTruthOrDareQuestionProvider(question.id);
    await _run(() {
      ref.invalidate(delete);
      return ref.read(delete.future);
    }, widget.onDeleted);
  }

  Future<void> _togglePrivacy() {
    final toggle = toggleCustomTruthOrDarePrivacyProvider((
      id: question.id,
      isPrivate: !question.isPrivate,
    ));
    return _run(() {
      ref.invalidate(toggle);
      return ref.read(toggle.future);
    }, widget.onPrivacyChanged);
  }

  Future<void> _report() async {
    final reason = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => truthOrDareDarkTheme(
            dialogContext,
            child: AlertDialog(
              title: const Text('Report question'),
              content: const Text('Why are you reporting this question?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, null),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, 'inappropriate'),
                  child: const Text('Inappropriate'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, 'offensive'),
                  child: const Text('Offensive'),
                ),
              ],
            ),
          ),
    );
    if (reason == null || !mounted) return;
    final report = reportCustomTruthOrDareQuestionProvider((
      id: question.id,
      reason: reason,
    ));
    await _run(() {
      ref.invalidate(report);
      return ref.read(report.future);
    }, widget.onReported);
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final kindColor = palette.accentFor(question.questionType);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with type, tone and menu
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Badge(text: _typeDisplay, color: kindColor),
                    _Badge(
                      text: _toneDisplay,
                      color:
                          TruthOrDarePalette.of(
                            context,
                            tone: question.tone,
                          ).toneAccent,
                    ),
                  ],
                ),
              ),
              if (_busy)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox.square(
                    dimension: 18,
                    // Under reduced motion it holds still, as a ring with a
                    // gap, as the games' white button does.
                    child: CircularProgressIndicator(
                      value: reduceMotionOf(context) ? 0.75 : null,
                      strokeWidth: 2,
                      color: palette.ink,
                    ),
                  ),
                )
              else
                // The menu takes its theme from here; wrapped, it is dark
                // wherever the card is drawn.
                truthOrDareDarkTheme(
                  context,
                  child: PopupMenuButton<_PromptAction>(
                    tooltip: 'Question actions',
                    icon: Icon(
                      Icons.more_vert,
                      size: 20,
                      color: palette.mutedInk,
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case _PromptAction.privacy:
                          _togglePrivacy();
                        case _PromptAction.delete:
                          _delete();
                        case _PromptAction.report:
                          _report();
                      }
                    },
                    itemBuilder:
                        (_) =>
                            widget.isOwnQuestion
                                ? [
                                  PopupMenuItem(
                                    value: _PromptAction.privacy,
                                    child: Text(
                                      question.isPrivate
                                          ? 'Share with your partner'
                                          : 'Make private',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: _PromptAction.delete,
                                    child: Text(
                                      'Delete',
                                      style: TextStyle(color: _deleteRed),
                                    ),
                                  ),
                                ]
                                : const [
                                  PopupMenuItem(
                                    value: _PromptAction.report,
                                    child: Text('Report'),
                                  ),
                                ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Content
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              question.content,
              style: textTheme.titleMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Usage count
          Row(
            children: [
              if (question.isPrivate) ...[
                _Badge(text: 'Private', color: palette.mutedInk),
                const SizedBox(width: 8),
              ],
              Text(
                'Used ${question.timesUsed} time${question.timesUsed != 1 ? 's' : ''}',
                style: textTheme.bodySmall?.copyWith(color: palette.mutedInk),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small label on a faint fill of [color], with a dot of it.
///
/// The words are white, not [color]: on the dark panel the faintest tone,
/// Intimate's violet, fell under 4.5:1 at this size. The colour is still
/// what tells the badges apart.
class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            text,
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
