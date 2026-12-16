// lib/features/healing/presentation/screens/healing_portrait_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/features/healing/services/healing_generation_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/healing_providers.dart';
import '../providers/healing_support_providers.dart';
import '../widgets/healing_support.dart';
import 'package:attune/core/ui/text/large_text.dart';

class HealingPortraitScreen extends ConsumerStatefulWidget {
  final HealingJourney journey;

  const HealingPortraitScreen({super.key, required this.journey});

  @override
  ConsumerState<HealingPortraitScreen> createState() =>
      _HealingPortraitScreenState();
}

class _HealingPortraitScreenState extends ConsumerState<HealingPortraitScreen> {
  final TextEditingController _reflectionController = TextEditingController();
  bool _isGenerating = false;
  String? _portrait;
  String? _reflectionPrompt;
  bool _isComplete = false;
  bool _hasSkipped = false;

  @override
  void initState() {
    super.initState();
    _checkExistingStatus();
    // Spec 1 W9e: a match for this stage, from any request, hides the
    // AI text this screen shows at once.
    ref.listenManual(
      healingSupportProvider.select((s) => s.hidden.contains(_supportKey)),
      (_, hidden) {
        if (hidden && mounted) setState(_dropAiText);
      },
    );
  }

  /// Spec 1 W9e: this journey's stage in the support state.
  late final HealingSupportKey _supportKey = (
    journeyId: widget.journey.id,
    stage: HealingAiStage.portrait,
  );

  /// Spec 1 W9e: drops the AI text this screen holds. A saved stage then
  /// shows as having none (plan P-9); an unsaved answer can be asked
  /// for again. The person's own words stay.
  void _dropAiText() {
    final hadText = _portrait != null;
    _portrait = null;
    _reflectionPrompt = null;
    if (hadText && _isComplete && !_hasSkipped) {
      if (widget.journey.portraitStatus == 'completed') {
        _hasSkipped = true;
      } else {
        _isComplete = false;
      }
    }
  }

  void _checkExistingStatus() {
    // Spec 1 W9e: AI text the crisis check matched this run is never
    // shown, and a completed stage whose AI text was removed shows as
    // having none.
    final hidden = ref.read(healingSupportProvider).hidden.contains(
      _supportKey,
    );
    final saved = widget.journey.portraitText;
    if (widget.journey.portraitStatus == 'completed' &&
        !hidden &&
        saved != null &&
        saved.trim().isNotEmpty) {
      setState(() {
        _portrait = widget.journey.portraitText;
        _reflectionController.text = widget.journey.portraitReflection ?? '';
        _reflectionPrompt = widget.journey.portraitPrompt;
        _isComplete = true;
      });
    } else if (widget.journey.portraitStatus == 'completed' ||
        widget.journey.portraitStatus == 'skipped' ||
        widget.journey.portraitStatus == 'insufficient_evidence') {
      setState(() {
        _hasSkipped = true;
        _isComplete = true;
      });
    }
  }

  Future<void> _generatePortrait() async {
    setState(() => _isGenerating = true);
    // Spec 1 W9e: taken now; the answer may land after the screen or
    // the account is gone.
    final support = ref.read(healingSupportProvider.notifier);
    final account = ref.read(healingAccountProvider);
    final request = support.begin();

    try {
      final service = ref.read(healingGenerationServiceProvider);

      final result = await service.generatePortrait(
        journeyId: widget.journey.id,
      );

      // Spec 1 W9e: the crisis check matched. Nothing is saved; any AI
      // text held for this stage is hidden and the card shows instead.
      // An answer that lands after the account changed is dropped (D8).
      if (result != null && result['status'] == 'support_offered') {
        if (support.account != account) return;
        support.offer(_supportKey);
        if (!mounted) return;
        setState(() {
          _portrait = null;
          _reflectionPrompt = null;
          _isGenerating = false;
        });
        return;
      }
      // Spec 1 W9e (D8): every other answer that lands after the
      // account changed is dropped too: never shown, never saved.
      if (support.account != account) return;
      if (result != null && result['status'] == 'completed') {
        // Spec 1 W9e: an answer to a request sent before this stage's
        // latest match is stale: never shown, never saved.
        if (support.isStale(_supportKey, request)) {
          if (mounted) setState(() => _isGenerating = false);
          return;
        }
        support.completed(_supportKey); // Spec 1 W9e
        setState(() {
          _portrait = result['portrait'];
          _reflectionPrompt = result['reflection_prompt'] as String?;
          _isComplete = true;
          _isGenerating = false;
        });
      } else {
        await ref.read(
          completePortraitProvider((
            journeyId: widget.journey.id,
            status: 'insufficient_evidence',
            portraitText: null,
            portraitReflection: null,
            reflectionPrompt: null,
          )).future,
        );

        setState(() {
          _isComplete = true;
          _hasSkipped = true;
          _isGenerating = false;
        });
      }
    } catch (e) {
      setState(() => _isGenerating = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              healingGenerationErrorText(AppLocalizations.of(context)!, e),
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveAndComplete() async {
    setState(() => _isGenerating = true);

    try {
      await ref.read(
        completePortraitProvider((
          journeyId: widget.journey.id,
          status: 'completed',
          portraitText: _portrait,
          portraitReflection:
              _reflectionController.text.isNotEmpty
                  ? _reflectionController.text
                  : null,
          reflectionPrompt: _reflectionPrompt,
        )).future,
      );

      if (mounted) {
        setState(() => _isGenerating = false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isGenerating = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(
            content: Text(
              AppLocalizations.of(context)!.healing_saveFailed('$e'),
            ),
          ),);
      }
    }
  }

  Future<void> _skipStage() async {
    await ref.read(
      completePortraitProvider((
        journeyId: widget.journey.id,
        status: 'skipped',
        portraitText: null,
        portraitReflection: null,
        reflectionPrompt: null,
      )).future,
    );

    if (mounted) {
      setState(() {
        _hasSkipped = true;
        _isComplete = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;
    // Spec 1 W9e: the crisis check's card for this stage, this run.
    final supportOffered = ref.watch(
      healingSupportProvider.select((s) => s.offered.contains(_supportKey)),
    );

    return Scaffold(
      appBar: CircleAppBar(
        title: Text(loc.healing_portraitTitle),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: ScrollWhenTall(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.healing_stageOfFive(4),
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.md.h),
            Text(
              loc.healing_stageTitlePortrait,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            if (_isGenerating) ...[
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    Gap(Spacing.md.h),
                    Text(
                      loc.healing_portraitCreating,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ] else if (supportOffered) ...[
              // Spec 1 W9e: the card instead of the AI text.
              Gap(Spacing.md.h),
              ScrollsInPlaceUnlessScaledUp(child: HealingSupportCard(
                    onNotNow:
                        () => ref
                            .read(healingSupportProvider.notifier)
                            .notNow(_supportKey),
                  )),
            ] else if (_isComplete && _portrait != null) ...[
              Gap(Spacing.xl.h),
              Container(
                padding: EdgeInsets.all(Spacing.md.w),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.healing_portraitHowYouShowUp,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Gap(Spacing.md.h),
                    Text(_portrait!, style: textTheme.bodyLarge),
                  ],
                ),
              ),
              Gap(Spacing.xl.h),
              Text(
                _reflectionPrompt ?? loc.healing_portraitFamiliar,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap(Spacing.sm.h),
              AppTextFormField(
                controller: _reflectionController,
                label: '',
                hintText: loc.healing_portraitHint,
                maxLines: 3,
                maxLength: 500,
              ),
            ] else if (_isComplete && _hasSkipped) ...[
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 48,
                      color: colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                    Gap(Spacing.md.h),
                    Text(
                      loc.healing_portraitNone,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    Gap(Spacing.sm.h),
                    Text(
                      loc.healing_portraitContinueOwnPace,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ] else ...[
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    Text(
                      loc.healing_portraitReady,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    Gap(Spacing.md.h),
                    Text(
                      loc.healing_stageDescPortrait,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],

            Gap(Spacing.md.h),

            if (_isComplete && _portrait != null) ...[
              AppButton(
                label: loc.healing_portraitSave,
                onPressed: _isGenerating ? null : _saveAndComplete,
                size: ButtonSize.medium,
                isLoading: _isGenerating,
              ),
            ] else if (!_isComplete) ...[
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: loc.healing_skip,
                      onPressed: _isGenerating ? null : _skipStage,
                      size: ButtonSize.medium,
                      customColor: colorScheme.surfaceContainerHighest,
                      textColor: colorScheme.onSurface,
                    ),
                  ),
                  Gap(Spacing.md.w),
                  Expanded(
                    child: AppButton(
                      label: loc.healing_portraitGenerate,
                      onPressed: _isGenerating ? null : _generatePortrait,
                      size: ButtonSize.medium,
                      isLoading: _isGenerating,
                    ),
                  ),
                ],
              ),
            ] else ...[
              AppButton(
                label: loc.healing_continueArrow,
                onPressed: () => Navigator.pop(context, true),
                size: ButtonSize.medium,
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
}
