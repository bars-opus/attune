// lib/features/quiz/presentation/screens/love_language_quiz_screen.dart
//
// Spec 5 (R5-5): "What feels loving to me right now". One screen, five
// ratings and optional moments; it can be changed at any time, so there is
// no quiz progress to resume.

import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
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

  Future<void> _save() async {
    final result = LoveLanguageResult(
      ratings: Map.of(_ratings),
      moments: Set.of(_moments),
      updatedAt: DateTime.now().toUtc(),
    );
    setState(() => _saving = true);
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
        context.pushReplacementNamed('loveLanguageResult', extra: result);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.quiz_loveSaveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CircleAppBar(title: Text(AppLocalizations.of(context)!.quiz_loveLanguageTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(Spacing.lg.w),
          children: [
            Text(
              AppLocalizations.of(context)!.quiz_loveIntro,
              style: textTheme.bodyLarge,
            ),
            Gap(Spacing.sm.h),
            Text(
              AppLocalizations.of(context)!.quiz_frameworkNote,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Gap(Spacing.lg.h),
            for (final way in LovingWay.values) ...[
              Text(way.labelFor(AppLocalizations.of(context)!), style: textTheme.titleMedium),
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
                          rating.labelFor(AppLocalizations.of(context)!),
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
                  onSelectionChanged:
                      (s) => setState(() {
                        if (s.isEmpty) {
                          _ratings.remove(way);
                        } else {
                          _ratings[way] = s.first;
                        }
                      }),
                ),
              ),
              Gap(Spacing.lg.h),
            ],
            Text(AppLocalizations.of(context)!.quiz_loveEspeciallyOptional, style: textTheme.titleMedium),
            Gap(Spacing.sm.h),
            Wrap(
              spacing: Spacing.sm.w,
              runSpacing: Spacing.sm.h,
              children: [
                for (final m in LovingMoment.values)
                  FilterChip(
                    label: Text(m.labelFor(AppLocalizations.of(context)!)),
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
      // Always in reach, whatever the text size.
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(
          Spacing.lg.w,
          Spacing.sm.h,
          Spacing.lg.w,
          Spacing.lg.h,
        ),
        child: AppButton(
          label: AppLocalizations.of(context)!.commonSave,
          onPressed: _saving || _ratings.isEmpty ? null : _save,
          size: ButtonSize.medium,
        ),
      ),
    );
  }
}
