// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): the
// Patterns tab's "Where you're starting" card, while there aren't enough
// entries. It offers the ungated quizzes (What feels loving, attachment)
// through their existing routes, never the clinical-gated two, and shows a
// finished one as a first private insight, in words about the writer only.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show userQuizzesStatusProvider;
import 'package:attune/features/reflection_journal/presentation/journal_starting_point.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_onboarding_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class JournalStartingPointCard extends ConsumerWidget {
  const JournalStartingPointCard({super.key});

  /// Opens a quiz or a result; on the way back the results are read again
  /// (a quiz may have been finished), even when the journal was left.
  static Future<void> _open(
    BuildContext context,
    String name, {
    Object? extra,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.pushNamed(name, extra: extra);
    container.invalidate(userQuizzesStatusProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = ref.watch(journalStartingPointProvider);
    // Can't be read (offline): no card; the empty state stays.
    if (point.hasError && !point.hasValue) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = point.valueOrNull;

    // Each row is one labelled button for a screen reader: InfoRowWidget's
    // own label leaves its text in a child node at times (its text column
    // scrolls), so the row says it here, as AppChoiceCard does.
    Widget button(String label, VoidCallback onTap, Widget row) => Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: row,
    );

    Widget offer({
      required IconData icon,
      required String title,
      required String hint,
      required VoidCallback onTap,
    }) => button(
      '$title. $hint',
      onTap,
      InfoRowWidget(
        icon: icon,
        title: title,
        subtitle: hint,
        onTap: onTap,
        showTrailingArrow: true,
        showDivider: false,
        pinAvatar: false,
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      ),
    );

    // "See more" sits under the line, which wraps as far as it needs:
    // nothing is cut off at any text size (fix round 1, I-2).
    Widget insight({
      required IconData icon,
      required String line,
      required VoidCallback onTap,
    }) => button(
      '$line ${loc.journalStart_seeMore}',
      onTap,
      InfoRowWidget(
        icon: icon,
        title: line,
        subtitle: loc.journalStart_seeMore,
        subtitleStyle: theme.textTheme.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        titleMaxLines: 1000,
        onTap: onTap,
        disableTrailing: true,
        showDivider: false,
        pinAvatar: false,
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      ),
    );

    // A row that changes (a finished quiz's line replacing its offer)
    // cross-fades (owner 2026-12-04); a plain swap under reduce motion.
    final still = MediaQuery.disableAnimationsOf(context);
    // Keyed by quiz, so a row keeps its place when another one goes.
    Widget fade(String key, Widget row) => KeyedSubtree(
      key: ValueKey('journal-start-${key.split('-').first}'),
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : journalStartCrossFade,
        layoutBuilder:
            (current, previous) => Stack(
              alignment: AlignmentDirectional.topStart,
              children: [...previous, if (current != null) current],
            ),
        child: KeyedSubtree(key: ValueKey(key), child: row),
      ),
    );

    final rows = <Widget>[];
    var insights = 0;
    if (value != null) {
      final loving = value.loving;
      if (loving == null) {
        rows.add(
          fade(
            'loving-offer',
            offer(
              icon: Icons.favorite_border_rounded,
              title: loc.journalStart_lovingOffer,
              hint: loc.journalStart_lovingOfferHint,
              onTap: () => _open(context, 'loveLanguageQuiz'),
            ),
          ),
        );
      } else if (lovingWays(loc, loving) case final ways?) {
        // Nothing rated as helping: no line for it (fix round 1, M-4).
        insights++;
        rows.add(
          fade(
            'loving-line',
            insight(
              icon: Icons.favorite_border_rounded,
              line:
                  ways.little
                      ? loc.journalStart_lovingLineLittle(ways.ways)
                      : loc.journalStart_lovingLine(ways.ways),
              onTap: () => _open(context, 'loveLanguageResult', extra: loving),
            ),
          ),
        );
      }
      final attachment = value.attachment;
      if (attachment == null) {
        rows.add(
          fade(
            'attachment-offer',
            offer(
              icon: Icons.spa_outlined,
              title: loc.journalStart_attachmentOffer,
              hint: loc.journalStart_attachmentOfferHint,
              onTap: () => _open(context, 'quizEntry', extra: 'attachment'),
            ),
          ),
        );
      } else if (attachmentSentence(loc, attachment.resultType) case final sentence
          when sentence.isNotEmpty) {
        // A type with no words of its own: no line (fix round 1, M-5).
        insights++;
        rows.add(
          fade(
            'attachment-line',
            insight(
              icon: Icons.spa_outlined,
              line: loc.journalStart_attachmentLine(sentence),
              onTap:
                  () => _open(
                    context,
                    'attachmentQuizResult',
                    extra: (result: attachment, quizType: 'attachment'),
                  ),
            ),
          ),
        );
      }
      // Nothing to offer or say: no card.
      if (rows.isEmpty) return const SizedBox.shrink();
    }

    // The card settles in once when it first appears (owner 2026-12-04).
    return SettleIn(
      child: CardInkWell(
        margin: EdgeInsets.zero,
        enableFeedback: false,
        padding: const EdgeInsets.all(Spacing.md),
        // A Card merges what it holds into one node; here each line is its
        // own (the title a heading, each row its own button).
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  loc.journalStart_title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xs),
              if (value == null) ...[
                const SizedBox(height: Spacing.sm),
                SchimmerSkeletonLines(semanticsLabel: loc.journalStart_loading),
              ] else ...[
                Text(
                  insights > 0
                      ? loc.journalStart_bodySome
                      : loc.journalStart_bodyNone,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                ...rows,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How long a finished quiz's line takes to fade in over its offer.
const journalStartCrossFade = Duration(milliseconds: 250);
