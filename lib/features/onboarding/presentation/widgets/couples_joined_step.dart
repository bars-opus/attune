import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/chat/domain/seen_receipts.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_info_tile.dart';
import 'package:attune/features/onboarding/presentation/widgets/onboarding_step_frame.dart';

class CouplesJoinedStep extends StatelessWidget {
  const CouplesJoinedStep({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) { final colorScheme = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    return OnboardingStepFrame(
      title: loc.onboarding_couplesJoinedTitle,
      icon: Icons.favorite_outlined,
      subtitle:
          loc.onboarding_couplesJoinedSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingInfoTile(
            icon: Icons.check_circle_outline,
            title: loc.onboarding_couplesJoinedLinkTitle,
            subtitle: loc.onboarding_couplesJoinedLinkBody,
          ),
          OnboardingInfoTile(
            icon: Icons.chat_bubble_outline,
            title: loc.onboarding_couplesJoinedSpaceTitle,
            subtitle: loc.onboarding_couplesJoinedSpaceBody,
          ),
          // F4 (4): new couples start with seen-state off; say so once, here.
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Spacing.xs.w),
            child: Text(
              seenReceiptsAsk1Line,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          // Fixed gap rather than Spacer: Spacer needs a bounded height, which
          // conflicts with the card.s scroll fallback on short screens.
          Gap(Spacing.xl.h),
          AppButton(
            label: loc.onboarding_couplesJoinedEnter,
            onPressed: onFinish,
            size: ButtonSize.small, textColor: colorScheme.surface,
            height: OnboardingTokens.actionButtonHeight.h,
          ),
        ],
      ),
    );
  }
}
