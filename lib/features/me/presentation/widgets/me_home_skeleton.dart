import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/dating/section/dating_faces_art.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:flutter/material.dart';

/// Me on the Dating path while Dating's first read is on the way (owner
/// 2026-12-16: the screen's own shape, as the Couples screen has): the
/// "Ready to meet someone?" card (the faces, the two-line heading, its
/// line and Read more, the two buttons) over the Your space tiles, each
/// where the real one lands. Screen readers hear "Loading" once.
class MeHomeSkeleton extends StatelessWidget {
  const MeHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.me_loading,
    child: ExcludeSemantics(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppContentWidth.padded(
          context,
          const EdgeInsets.all(Spacing.md),
        ),
        children: const [
          _DatingCardSkeleton(),
          // Healing across the top, then two (owner 2026-12-17).
          SpaceGrid(
            wideFirst: true,
            children: [
              SpaceTileSkeleton(),
              SpaceTileSkeleton(),
              SpaceTileSkeleton(),
            ],
          ),
        ],
      ),
    ),
  );
}

/// The Set up Dating card, at its padding and heights.
class _DatingCardSkeleton extends StatelessWidget {
  const _DatingCardSkeleton();

  @override
  Widget build(BuildContext context) => CardInkWell(
    borderRadius: BorderRadiusTokens.floatingNavAll,
    enableFeedback: false,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.lg,
      vertical: Spacing.xl,
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: Spacing.lg),
        _FacesSkeleton(),
        SizedBox(height: Spacing.md),
        // "Ready to / meet someone?" at 26 (about 29 a line).
        _Centred(0.4, 22),
        SizedBox(height: 7),
        _Centred(0.62, 22),
        SizedBox(height: Spacing.sm),
        // Its line, about four lines long, then Read more.
        _Centred(0.92, 12),
        SizedBox(height: 8),
        _Centred(0.88, 12),
        SizedBox(height: 8),
        _Centred(0.9, 12),
        SizedBox(height: 8),
        _Centred(0.55, 12),
        SizedBox(height: 8),
        _Centred(0.25, 12),
        SizedBox(height: Spacing.lg),
        SchimmerSkeleton(height: 48, raduis: 24),
        SizedBox(height: Spacing.sm),
        SchimmerSkeleton(height: 48, raduis: 24),
        SizedBox(height: Spacing.lg),
      ],
    ),
  );
}

/// The faces' circles as the art lays them out: two at the sides, the
/// larger middle one lower and in front, ringed in the card's colour.
class _FacesSkeleton extends StatelessWidget {
  const _FacesSkeleton();

  static const double _height = DatingFacesArt.maxHeight;
  static const double _width = _height * 288 / 148;
  static const double _side = _height * 0.71;
  static const double _middle = _height * 0.89;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        children: [
          const PositionedDirectional(
            start: 0,
            top: 0,
            child: SchimmerSkeleton(
              width: _side,
              height: _side,
              shape: BoxShape.circle,
            ),
          ),
          const PositionedDirectional(
            end: 0,
            top: 0,
            child: SchimmerSkeleton(
              width: _side,
              height: _side,
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            left: (_width - _middle) / 2,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
              ),
              child: const Padding(
                padding: EdgeInsets.all(3),
                child: SchimmerSkeleton(
                  width: _middle - 6,
                  height: _middle - 6,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A centred grey line [widthFactor] of the card's width.
class _Centred extends StatelessWidget {
  const _Centred(this.widthFactor, this.height);

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) => Center(
    child: FractionallySizedBox(
      widthFactor: widthFactor,
      child: SchimmerSkeleton(height: height, raduis: 6),
    ),
  );
}
