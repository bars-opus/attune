// The first page of an intro (owner 2026-12-16, shared): the moving ring
// and a big icon, the title large and bold, its line, then the words. Used
// by a feature's intro (FeatureIntroBriefPage) and by a quiz's start page.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/animated_circle.dart';
import 'package:attune/core/widgets/icon_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class IntroBriefLayout extends StatelessWidget {
  const IntroBriefLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.paragraph,
    this.subtitleColor,
    this.footer = const [],
    this.iconHeroTag,
  });

  /// Set when the next screen shows the same icon (a quiz header): the icon
  /// flies there. Null: no flight.
  final Object? iconHeroTag;

  final IconData icon;

  /// Large and bold, as Dating's "Ready to meet someone?".
  final String title;
  final String subtitle;
  final String paragraph;

  /// Null: the words' colour, a little faded.
  final Color? subtitleColor;

  /// Under the words (e.g. a quiz's privacy line).
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Spacing.xl.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Gap(Spacing.xxl.h),
          AnimatedCircle(
            size: 30,
            stroke: 2,
            animateSize: true,
            animateShape: true,
            firstColor: Colors.transparent,
            secondColor: Colors.transparent,
          ),
          if (iconHeroTag == null)
            Icon(icon, size: 80.h, color: colorScheme.primary)
          else
            IconHero(
              tag: iconHeroTag!,
              icon: icon,
              color: colorScheme.primary,
              child: Icon(icon, size: 80.h, color: colorScheme.primary),
            ),
          Gap(Spacing.lg.h),
          Text(
            title,
            // As Dating's "Ready to meet someone?" (owner 2026-12-16).
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
              fontSize: 34,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color:
                  subtitleColor ?? colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          Gap(Spacing.lg.h),
          Text(
            paragraph,
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
            // Centred under the title (owner 2026-12-16).
            textAlign: TextAlign.center,
          ),
          ...footer,
        ],
      ),
    );
  }
}
