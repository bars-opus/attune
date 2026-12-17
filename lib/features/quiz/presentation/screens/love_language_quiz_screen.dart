// lib/features/quiz/presentation/screens/love_language_quiz_screen.dart
//
// Spec 5 (R5-5): "What feels loving to me right now". One screen, five
// ratings and optional moments; it can be changed at any time, so there is
// no quiz progress to resume.

import 'dart:async';
import 'package:attune/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_processing_view.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_deck_body.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoveLanguageQuizScreen extends ConsumerStatefulWidget {
  const LoveLanguageQuizScreen({
    super.key,
    this.initial,
    this.save,
    this.onSaved,
  });

  /// The current answers, when changing them.
  final LoveLanguageResult? initial;

  /// Stores the answers; the default writes them for the signed-in person.
  final Future<void> Function(LoveLanguageResult result)? save;

  /// After a save; the default opens the result in place of this screen.
  final void Function(LoveLanguageResult result)? onSaved;

  @override
  ConsumerState<LoveLanguageQuizScreen> createState() =>
      _LoveLanguageQuizScreenState();
}

class _LoveLanguageQuizScreenState
    extends ConsumerState<LoveLanguageQuizScreen> {
  late final Map<LovingWay, LovingRating> _ratings = {
    ...?widget.initial?.ratings,
  };
  late final Set<LovingMoment> _moments = {...?widget.initial?.moments};
  bool _saving = false;

  /// Changing answers already saved: nothing is analysed, so no analysing
  /// screen and straight back to the result (owner 2026-12-17).
  bool get _changing => widget.initial != null;

  Future<void> _save() async {
    final result = LoveLanguageResult(
      ratings: Map.of(_ratings),
      moments: Set.of(_moments),
      updatedAt: DateTime.now().toUtc(),
    );
    setState(() => _saving = true);
    final started = DateTime.now();
    try {
      final save = widget.save;
      if (save != null) {
        await save(result);
      } else {
        await ref.read(saveLoveLanguageResultProvider(result).future);
        ref.invalidate(userQuizzesStatusProvider);
      }
      if (!mounted) return;
      final onSaved = widget.onSaved;
      if (onSaved != null) {
        onSaved(result);
      } else {
        if (!_changing) {
          // As long on the analysing screen as the other quizzes (2.5 s).
          final left =
              const Duration(milliseconds: 2500) -
              DateTime.now().difference(started);
          if (left > Duration.zero) await Future<void>.delayed(left);
          if (!mounted) return;
        }
        // The first time, the result is revealed; a change opens it as is.
        context.pushReplacementNamed(
          'loveLanguageResult',
          queryParameters: _changing ? const {} : quizRevealParams,
          extra: result,
        );
      }
    } catch (e) {
      // The dialog every quiz shows, with the technical detail (owner
      // 2026-12-17). Not awaited: the editor comes back underneath it.
      if (mounted) {
        unawaited(
          showQuizSaveFailedDialog(
            context,
            error: e,
            onBack: () {},
            onRetry: _save,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Saving: the analysing screen every quiz shows (owner 2026-12-17).
    if (_saving && !_changing) {
      return QuizProcessingView(
        caption: AppLocalizations.of(context)!.quiz_loadingLove,
        semanticsLabel: AppLocalizations.of(context)!.quiz_loadingLoveSemantics,
      );
    }
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // The app's neutral, so the answers' white card shows (owner
    // 2026-12-16).
    return Scaffold(
      backgroundColor: colorScheme.neutral,
      // The title lives in the header below, as the other quizzes.
      appBar: CircleAppBar(backgroundColor: colorScheme.neutral),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Spacing.lg.w),
          children: [
            // The other quizzes' header: icon, title, what it is about
            // (owner 2026-12-17).
            InfoRowWidget(
              title: loc.quiz_loveLanguageTitle,
              subtitle: loc.quiz_loveIntro,
              icon: Icons.volunteer_activism_outlined,
              iconSize: 40.h,
              avatarRadius: 25.h,
              onTap: () {},
              subTitleFontSize: 14,
              iconHeroTag: quizIconHeroTag('love_language'),
              disableTrailing: true,
              showAvatar: false,
              showDivider: false,
              showTrailingArrow: false,
            ),
            // Centred and close to the card, which it is about (owner
            // 2026-12-17).
            Gap(Spacing.lg.h),
            Text(
              loc.quiz_frameworkNote,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Gap(Spacing.xs.h),
            // Every answer, Words to Especially, in one card (owner
            // 2026-12-16).
            CardInkWell(
              padding: EdgeInsets.all(Spacing.md.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            for (final way in LovingWay.values) ...[
              Text(way.labelFor(loc), style: textTheme.titleMedium),
              Gap(Spacing.xs.h),
              Text(
                way.exampleFor(loc),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Gap(Spacing.sm.h),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<LovingRating>(
                  emptySelectionAllowed: true,
                  showSelectedIcon: false,
                  segments: [
                    for (final rating in LovingRating.values)
                      ButtonSegment(
                        value: rating,
                        label: Text(
                          rating.labelFor(loc),
                          key: ValueKey('loving-${way.key}-${rating.name}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  selected:
                      _ratings[way] == null
                          ? const <LovingRating>{}
                          : {_ratings[way]!},
                  // The app's light tap on each choice, as the chips below
                  // (owner 2026-12-16).
                  onSelectionChanged: withSelectionHaptic(
                      (s) => setState(() {
                        if (s.isEmpty) {
                          _ratings.remove(way);
                        } else {
                          _ratings[way] = s.first;
                        }
                      }),
                  ),
                ),
              ),
              Gap(Spacing.lg.h),
            ],
            Text(loc.quiz_loveEspeciallyOptional, style: textTheme.titleMedium),
            Gap(Spacing.sm.h),
            Wrap(
              spacing: Spacing.sm.w,
              runSpacing: Spacing.sm.h,
              children: [
                for (final m in LovingMoment.values)
                  FilterChip(
                    label: Text(m.labelFor(loc)),
                    selected: _moments.contains(m),
                    onSelected:
                        withSelectionHaptic((on) => setState(
                          () => on ? _moments.add(m) : _moments.remove(m),
                        )),
                  ),
              ],
            ),
                ],
              ),
            ),
          ],
        ),
      ),
      // Always in reach, whatever the text size.
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(
          Spacing.lg.w,
          Spacing.sm.h,
          Spacing.lg.w,
          Spacing.lg.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Why Save waits, then how far along (owner 2026-12-17).
            Text(
              _ratings.isEmpty
                  ? loc.quiz_loveRateOne
                  : loc.quiz_loveRatedCount(
                      _ratings.length,
                      LovingWay.values.length,
                    ),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Gap(Spacing.sm.h),
            AppButton(
              label: loc.commonSave,
              onPressed: _saving || _ratings.isEmpty ? null : _save,
              // Changing answers saves in place, busy on the button.
              isLoading: _saving && _changing,
              size: ButtonSize.medium,
            ),
          ],
        ),
      ),
    );
  }
}
