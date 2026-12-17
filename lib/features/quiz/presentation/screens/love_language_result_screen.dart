// lib/features/quiz/presentation/screens/love_language_result_screen.dart
//
// Spec 5 (R5-5): what feels loving right now, grouped by how much. No type,
// no primary; it can be changed, and shared only by the explicit share.
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_page.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:attune/features/quiz/presentation/widgets/share_quiz_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/quiz_data_use.dart';
import 'package:url_launcher/url_launcher.dart';

class LoveLanguageResultScreen extends ConsumerStatefulWidget {
  const LoveLanguageResultScreen({
    super.key,
    required this.result,
    this.reveal = false,
  });

  final LoveLanguageResult result;

  /// True right after finishing: the result card is revealed first.
  final bool reveal;

  @override
  ConsumerState<LoveLanguageResultScreen> createState() =>
      _LoveLanguageResultScreenState();
}

class _LoveLanguageResultScreenState
    extends ConsumerState<LoveLanguageResultScreen> {
  bool _showDetails = false;

  LoveLanguageResult get result => widget.result;

  /// The card's line: the ways that help most, as one phrase
  /// ("Words, time together and help"), never a type.
  (String, String?) _cardLine(AppLocalizations loc) {
    for (final (rating, note) in [
      (LovingRating.aLot, loc.quiz_loveHelpALot),
      (LovingRating.aLittle, loc.quiz_loveHelpALittle),
    ]) {
      final ways = result.rated(rating);
      if (ways.isEmpty) continue;
      // The first way as its own name, the rest inside the phrase.
      final phrase = lovingJoin(loc, [
        ways.first.labelFor(loc),
        for (final w in ways.skip(1)) w.inlineLabelFor(loc),
      ]);
      return (phrase, note);
    }
    return (loc.quiz_lovingSummaryNone, null);
  }

  @override
  Widget build(BuildContext context) {
    final isInCouplesMode =
        ref.watch(userRelationshipModeProvider).valueOrNull == 'couples';
    final loc = AppLocalizations.of(context)!;
    final (title, subtitle) = _cardLine(loc);

    return QuizResultPage(
      // Back to wherever it was opened from (final review M-3).
      onClose: () => Navigator.maybePop(context),
      header: [
        // Your card (owner 2026-12-16).
        QuizResultReveal(
          icon: Icons.volunteer_activism_outlined,
          eyebrow: loc.quiz_loveResultTitle,
          title: title,
          subtitle: subtitle,
          reveal: widget.reveal,
          onRevealed: () {
            if (mounted) setState(() => _showDetails = true);
          },
        ),
        Gap(Spacing.xl.h),
        // Each way, as tall as how much it helps; never a type.
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _showDetails ? 1 : 0),
          duration: const Duration(milliseconds: 800),
          builder: (context, grow, _) => QuizSpectrumStrip(
            animation: AlwaysStoppedAnimation(grow),
            items: [
              for (final way in LovingWay.values)
                QuizSpectrumItem(
                  label: way.labelFor(loc),
                  value: switch (result.ratings[way]) {
                    LovingRating.aLot => 100,
                    LovingRating.aLittle => 55,
                    _ => 12,
                  },
                  main: result.ratings[way] == LovingRating.aLot,
                  valueLabel: (result.ratings[way] ?? LovingRating.notReally)
                      .labelFor(loc),
                ),
            ],
          ),
        ),
      ],
      sheet: AnimatedOpacity(
        opacity: _showDetails ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: _showDetails
            ? _details(context, isInCouplesMode)
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _details(BuildContext context, bool isInCouplesMode) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result.fromEarlierVersion) ...[
          Text(
            loc.quiz_loveEarlier,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        Gap(Spacing.lg.h),
        // One plain sentence, not chips (owner 2026-12-17).
        if (result.moments.isNotEmpty) ...[
          Text(
            lovingMomentsSentence(loc, result.moments),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge,
          ),
          Gap(Spacing.lg.h),
        ],
        if (isInCouplesMode) ...[
          ShareQuizButton(quizType: 'love_language', result: result),
          Gap(Spacing.md.h),
        ],
        AppButton(
          label: loc.quiz_loveChange,
          onPressed: () => context.pushReplacementNamed(
            'loveLanguageQuiz',
            extra: result,
          ),
          size: ButtonSize.medium,
          // Outlined in the primary colour, as the other results' Retake
          // (owner 2026-12-17).
          variant: ButtonVariant.outline,
        ),
        // Under Change, centred (owner 2026-12-17): what the framework is,
        // a link to read about it, then how the answers are used.
        Gap(Spacing.lg.h),
        Text(
          loc.quiz_frameworkNote,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => frameworkPageOpener(loveLanguagesFrameworkUrl),
            child: Text(
              loc.quiz_loveSeeFramework,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors(
                  Theme.of(context).brightness == Brightness.dark,
                ).info,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        QuizDataUseLink(
          label: loc.quiz_loveDataUseLink,
          notes: lovingDataUseNotes(loc),
        ),
      ],
    );
  }
}

/// "A lot / A little / Not really" with the ways under each; shared with the
/// partner's view of a share.
class LovingWayGroups {
  const LovingWayGroups({required this.result});

  final LoveLanguageResult result;

  List<Widget> build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;
    return [
      for (final rating in LovingRating.values.reversed)
        if (result.rated(rating).isNotEmpty) ...[
          Text(rating.labelFor(loc), style: textTheme.titleMedium),
          Gap(Spacing.xs.h),
          Text(
            result.rated(rating).map((w) => w.labelFor(loc)).join(', '),
            style: textTheme.bodyLarge,
          ),
          Gap(Spacing.lg.h),
        ],
    ];
  }
}

/// A neutral page on the framework, research limits included, rather than
/// the book's own site (owner 2026-12-17: "See the framework").
final loveLanguagesFrameworkUrl = Uri.parse(
  'https://en.wikipedia.org/wiki/The_Five_Love_Languages',
);

/// Opens [loveLanguagesFrameworkUrl] in the in-app browser. Tests replace it.
@visibleForTesting
Future<bool> Function(Uri url) frameworkPageOpener = defaultFrameworkPageOpener;

Future<bool> defaultFrameworkPageOpener(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
  } catch (_) {
    return false;
  }
}
