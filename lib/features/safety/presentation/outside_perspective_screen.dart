import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/safety/presentation/screens/support_resources_v2_screen.dart'
    show openSupportLinkConfirmed;
import 'package:attune/features/safety/self_check/safety_self_check_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Every way into this card (Pulse, Settings, the Understand footer, the
/// supporter card) is closed until its content is signed off: it shares the
/// private safety check's flag (Spec 8, plan review P1, M10).
final outsidePerspectiveEnabledProvider = Provider<bool>(
  (ref) => ref.watch(safetySelfCheckEnabledProvider).valueOrNull ?? false,
);

/// Research 06 B10: "a trained outside perspective". A resource, never an
/// insight: it is never framed as "recommended for your relationship", and
/// CTAs say "a trained outside perspective", not "therapist" (CLINICAL
/// §9.3). Reworded and laid out as the app's cards (owner 2026-12-02). Where
/// to find someone and "When your partner is struggling" await clinician
/// authorship, so they ship as [DRAFT].
class OutsidePerspectiveScreen extends ConsumerWidget {
  const OutsidePerspectiveScreen({super.key});

  static const routeName = '/support/outside-perspective';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final body = text.bodyMedium?.copyWith(color: scheme.onSurface);
    final l = AppLocalizations.of(context)!;

    Widget section({
      required IconData icon,
      required String title,
      required List<Widget> children,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CardInkWell(
        margin: EdgeInsets.zero,
        enableFeedback: false,
        // Flat (owner 2026-12-02).
        elevation: 0,
        // Settings' groups' height.
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 22, color: scheme.primary),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            ...children,
          ],
        ),
      ),
    );

    Widget point(String words) => Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Text('•  ', style: body)),
          Expanded(child: Text(words, style: body)),
        ],
      ),
    );

    // Leaves the app the way Find support does: asked first, with what it
    // may leave behind.
    Widget link(
      String title,
      String site,
      String url, {
      bool last = false,
    }) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: InfoRowWidget(
        title: title,
        subtitle: site,
        icon: Icons.open_in_new_rounded,
        // A line between the links, none under the last.
        showDivider: !last,
        showTrailingArrow: true,
        onTap: () => openSupportLinkConfirmed(context, ref, url),
      ),
    );

    return Scaffold(
      appBar: const CircleAppBar(),
      body: SafeArea(
        child: AppContentWidth(
          child: ListView(
            // A little room above the title (owner 2026-12-02).
            padding: const EdgeInsets.fromLTRB(
              Spacing.md,
              Spacing.lg,
              Spacing.md,
              Spacing.xl,
            ),
            children: [
              // The title on the page, not in the bar (owner 2026-12-02).
              Semantics(
                header: true,
                child: Text(
                  l.safety_outsideTitle,
                  style: text.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l.safety_outsideIntro,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              section(
                icon: Icons.forum_outlined,
                title: l.safety_outsideWhatTitle,
                children: [
                  Text(
                    l.safety_outsideWhatBody,
                    style: body,
                  ),
                ],
              ),
              section(
                icon: Icons.fact_check_outlined,
                title: l.safety_outsideFitTitle,
                children: [
                  Text(l.safety_outsideFitLead, style: body),
                  point(l.safety_outsideFitMethods),
                  point(l.safety_outsideFitSeparate),
                  point(l.safety_outsideFitEasy),
                ],
              ),
              section(
                icon: Icons.travel_explore_rounded,
                title: l.safety_outsideFindTitle,
                children: [
                  Text(
                    l.safety_outsideFindBody,
                    style: body,
                  ),
                  // Room before the rows (owner 2026-12-02).
                  const SizedBox(height: Spacing.md),
                  link(
                    l.safety_outsideLinkRelate,
                    'relate.org.uk',
                    'https://www.relate.org.uk',
                  ),
                  link(
                    l.safety_outsideLinkBacp,
                    'bacp.co.uk',
                    'https://www.bacp.co.uk/search/Therapists',
                  ),
                  link(
                    l.safety_outsideLinkAamft,
                    'aamft.org',
                    'https://www.aamft.org/Directories/Find_a_Therapist.aspx',
                    last: true,
                  ),
                ],
              ),
              section(
                icon: Icons.person_outline_rounded,
                title: l.safety_outsideAloneTitle,
                children: [
                  Text(
                    l.safety_outsideAloneBody,
                    style: body,
                  ),
                ],
              ),
              section(
                icon: Icons.favorite_border_rounded,
                title: l.safety_outsideStrugglingTitle,
                children: [
                  Text(
                    l.safety_outsideStrugglingBody,
                    style: body,
                  ),
                  const SizedBox(height: Spacing.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: InfoRowWidget(
                      title: l.safety_outsideFindSupport,
                      subtitle: l.safety_outsideFindSupportSub,
                      icon: Icons.support_rounded,
                      showDivider: false,
                      showTrailingArrow: true,
                      onTap: () => context.push(RouteNames.safetyResources),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
