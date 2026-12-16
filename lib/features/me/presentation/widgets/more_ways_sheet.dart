import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// J4 · "More ways to use Attune" (Spec 1 §3.10, research 09 P19): one
/// neutral row that opens Settings' How you use Attune (owner 2026-12-16:
/// one screen for choosing how you use Attune, not a second sheet).
class MoreWaysRow extends ConsumerWidget {
  const MoreWaysRow({super.key, required this.home});

  /// The home the screen shows; the row waits for its live path.
  final HomeSnapshot home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (home.path == null) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    return SpaceRow(
      title: loc.flow_moreWays,
      subtitle: '',
      icon: Icons.alt_route_outlined,
      tone: 'teal',
      // Ruling M-4 (09 P15): inside an ending window, no Dating offered.
      onTap:
          () => context.push(
            home.link == LinkState.endedWindow
                ? '${RouteNames.howYouUseAttune}?dating=0'
                : RouteNames.howYouUseAttune,
          ),
    );
  }
}
