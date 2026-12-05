import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SchimmerSkeleton extends StatelessWidget {
  final double? width;
  final double? height;
  final int? raduis;

  final BoxShape? shape;

  const SchimmerSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape,
    this.raduis = 12,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCircle = shape == BoxShape.circle;

    return Container(
      width: width ?? double.infinity,
      height: height ?? 400.h,
      decoration: BoxDecoration(
        shape: shape ?? BoxShape.rectangle,
        color: colorScheme.onBackground.withOpacity(.1),
        // Only apply borderRadius if shape is NOT circle
        borderRadius:
            isCircle ? null : BorderRadius.circular( raduis!.r),
      ),
    );
  }
}

/// A few skeleton lines, the last shorter, for a block of words still on
/// its way (owner 2026-12-02: the app's skeleton in place of a spinner or a
/// bar). [semanticsLabel] is read out once in their place.
class SchimmerSkeletonLines extends StatelessWidget {
  const SchimmerSkeletonLines({
    super.key,
    this.lines = 3,
    required this.semanticsLabel,
  });

  final int lines;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: semanticsLabel,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            FractionallySizedBox(
              widthFactor: i == lines - 1 ? 0.6 : 1,
              child: const SchimmerSkeleton(height: 14, raduis: 6),
            ),
          ],
        ],
      ),
    ),
  );
}

/// A grey bar [widthFactor] of the row's width, centred in a text line
/// [lineHeight] tall, so a skeleton row is as tall as the real one.
class SchimmerSkeletonBar extends StatelessWidget {
  const SchimmerSkeletonBar({
    super.key,
    required this.widthFactor,
    this.barHeight = 12,
    this.lineHeight = 20,
  });

  final double widthFactor;
  final double barHeight;
  final double lineHeight;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: lineHeight,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: SchimmerSkeleton(height: barHeight, raduis: 6),
      ),
    ),
  );
}

/// An InfoRowWidget's title and subtitle lines, as it lays them out:
/// [title] and [subtitle] are each line's share of the row's width.
class SchimmerSkeletonRowLines extends StatelessWidget {
  const SchimmerSkeletonRowLines({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final double title;
  final double subtitle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(height: Spacing.xs.h),
      SchimmerSkeletonBar(widthFactor: title),
      SizedBox(height: Spacing.xs.h),
      SchimmerSkeletonBar(widthFactor: subtitle, barHeight: 10, lineHeight: 17),
    ],
  );
}
