import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:attune/core/ui/text/large_text.dart';

class IntroGuideWidget extends StatelessWidget {
  final DocumentationModule module;

  /// The card's square side, before ScreenUtil scaling. The intro and login
  /// screens use the default; the empty chat uses a smaller card so the row
  /// still fits above the message bar with the keyboard open.
  final double size;

  const IntroGuideWidget({super.key, required this.module, this.size = 250});

  @override
  Widget build(BuildContext context) => GuideCard(
    icon: module.icon,
    title: module.getTitle(context),
    subtitle: module.getSubtitle(context),
    size: size,
    onTap: () {
      BottomSheetUtils.showDocumentationBottomSheet(
        context: context,
        showButtons: false,
        widget: DocumentationTabView(
          module: module,
          showDocumentationFirst: true,
        ),
      );
    },
  );
}

/// The guide card's look (a square card: an icon in a ring, a title, up to
/// three lines under it), shared by [IntroGuideWidget] (a manual topic) and
/// any other card in the same row, such as the empty chat's About us card
/// (journal onboarding Spec 1). With [onDismiss], a close button in the top
/// corner, labelled [dismissLabel] for screen readers and as its tooltip.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.size = 250,
    this.onDismiss,
    this.dismissLabel,
  }) : assert(onDismiss == null || dismissLabel != null);

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// As [IntroGuideWidget.size].
  final double size;
  final VoidCallback? onDismiss;
  final String? dismissLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    // A smaller card (the empty chat's) keeps its text room by trimming
    // the padding and the icon; the default 250 card is unchanged.
    final compact = size < 250;
    final iconBox = compact ? 44.0 : 60.0;

    // One node, heard as its title and lines, that taps: at large text
    // the card's content scrolls (ScrollWhenTall), which would otherwise
    // leave the tappable card with no label of its own.
    final card = Semantics(
      // Its own node wherever it is placed (in a Column too, not only in a
      // list item), so it never merges into the page's.
      container: true,
      button: true,
      label: '$title\n$subtitle', // i18n-ignore
      onTap: onTap,
      excludeSemantics: true,
      child: CardInkWell(
        onTap: onTap,
        padding: EdgeInsets.all((compact ? Spacing.md : Spacing.xl).h),
        // color: colorScheme.background,
        child: ScrollWhenTall(
          child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: iconBox.w,
              height: iconBox.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colorScheme.onBackground.withOpacity(.5),
                ),
              ),
              child: Icon(
                icon,
                size: (compact ? IconSizes.md : IconSizes.lg).h,
                color: colorScheme.onBackground.withOpacity(.5),
              ),
            ),
            Gap(Spacing.md.h),
            // Title
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onBackground,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Gap(Spacing.xs.h),
            Expanded(
              child: Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onBackground.withOpacity(0.8),
                  fontSize: 12.sp,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        ),
      ),
    );
    final dismiss = onDismiss;
    return Container(
      width: size.w,
      height: size.h,
      margin: EdgeInsets.only(right: Spacing.sm.w),
      child:
          dismiss == null
              ? card
              : Stack(
                fit: StackFit.expand,
                children: [
                  card,
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: IconButton(
                      tooltip: dismissLabel,
                      onPressed: dismiss,
                      // On its own surface, so the card's words never show
                      // under it when they scroll at large text.
                      style: IconButton.styleFrom(
                        backgroundColor: colorScheme.surface,
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        size: IconSizes.md,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
