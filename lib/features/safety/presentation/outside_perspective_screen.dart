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
                  'A trained outside perspective',
                  style: text.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                "Seeing someone together isn't a sign that something is "
                'broken. Many couples go to understand each other better, '
                'long before things get hard.',
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              section(
                icon: Icons.forum_outlined,
                title: 'What couples counselling is',
                children: [
                  Text(
                    'You and your partner meet someone trained to help two '
                    'people really hear each other. It is usually an hour a '
                    'week for a few months, in person or online. Plenty of '
                    'couples go while things are fine, to keep them that '
                    'way.',
                    style: body,
                  ),
                ],
              ),
              section(
                icon: Icons.fact_check_outlined,
                title: 'What makes a good fit',
                children: [
                  Text('Look for someone who:', style: body),
                  point(
                    'Works in a way with good evidence behind it. Three '
                    'common ones: emotionally focused therapy (EFT), about '
                    'the feelings under the arguments; integrative '
                    'behavioural couple therapy (IBCT), about accepting each '
                    'other while you both change; and behavioural couple '
                    'therapy (BCT), about new ways to talk and solve '
                    'problems.',
                  ),
                  point(
                    'Meets each of you on your own at least once, so either '
                    'of you can say what is hard to say together.',
                  ),
                  point(
                    "Feels easy to talk to. If they don't, it's fine to try "
                    'someone else.',
                  ),
                ],
              ),
              section(
                icon: Icons.travel_explore_rounded,
                title: 'Where to find someone',
                children: [
                  Text(
                    '[DRAFT] In Ghana, ask a clinic or your doctor for a '
                    'counselling psychologist. Elsewhere, your national '
                    'psychology or counselling association keeps a list.',
                    style: body,
                  ),
                  // Room before the rows (owner 2026-12-02).
                  const SizedBox(height: Spacing.md),
                  link('Relate (UK)', 'relate.org.uk', 'https://www.relate.org.uk'),
                  link(
                    'BACP therapist directory (UK)',
                    'bacp.co.uk',
                    'https://www.bacp.co.uk/search/Therapists',
                  ),
                  link(
                    'AAMFT therapist locator (US)',
                    'aamft.org',
                    'https://www.aamft.org/Directories/Find_a_Therapist.aspx',
                    last: true,
                  ),
                ],
              ),
              section(
                icon: Icons.person_outline_rounded,
                title: 'Going on your own',
                children: [
                  Text(
                    'You can see someone by yourself, whatever your partner '
                    'decides. It is often where things start to change.',
                    style: body,
                  ),
                ],
              ),
              section(
                icon: Icons.favorite_border_rounded,
                title: 'When your partner is struggling',
                children: [
                  Text(
                    '[DRAFT] If they might be in danger, call your local '
                    'emergency number now. Otherwise, stay close and listen '
                    'more than you advise. Look after yourself too: you can '
                    'support them without carrying it alone.',
                    style: body,
                  ),
                  const SizedBox(height: Spacing.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: InfoRowWidget(
                      title: 'Find support',
                      subtitle: 'Helplines near you',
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
