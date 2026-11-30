import 'package:attune/features/auth/sign_up/presentation/widgets/flow_mark.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/url_launcher_utils.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/safety/presentation/providers/support_resources_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// X1 · Attune is for adults (Spec 1 §3.6). Never animated: the route opens
/// with no transition and nothing on it moves. No retry, no hint of the
/// cut-off. [serverRefused] is the variant after complete_sign_up refused
/// (`signup:not_eligible`): the client has already signed out.
class UnderAgeStopScreen extends StatelessWidget {
  const UnderAgeStopScreen({
    super.key,
    this.serverRefused = false,
    this.accountHeld = false,
  });

  final bool serverRefused;

  /// Spec 1 W3a: the catch-up date of birth of an existing account was
  /// under 18; the account is on hold and the client has signed out.
  final bool accountHeld;

  /// Before W7's country list: the international helpline directory.
  static const youthSupportUrl = 'https://findahelpline.com';

  /// Spec 1 W7a (§3.6): the youth help for this phone's country, with the
  /// directory as its fallback, on the Support screen.
  static final youthSupportLocation =
      '${RouteNames.safetyResources}?focus=youth';

  /// support_resources_v2, read when the link is tapped. No ProviderScope
  /// (a bare test frame) reads as off: the directory, as before W7.
  static bool _supportV2(BuildContext context) {
    try {
      return ProviderScope.containerOf(
        context,
        listen: false,
      ).read(supportResourcesV2Provider);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final body =
        accountHeld
            ? loc.flow_ageStopAccountBody
            : serverRefused
            ? '${loc.flow_ageStopServerLead} ${loc.flow_ageStopBody}'
            : loc.flow_ageStopBody;
    // Everything in the middle, still (owner 2026-11-30): the mark, the
    // words, then help one tap away on a card like the flow's others.
    return FlowFrame(
      centered: true,
      header: const FlowMark.text('18+'),
      title: loc.flow_ageStopTitle,
      hint: body,
      body: _SupportCard(
        title: loc.flow_ageStopYouthLink,
        line: loc.flow_ageStopYouthLine,
        onTap:
            () =>
                _supportV2(context)
                    ? context.push(youthSupportLocation)
                    : UrlLauncherUtils.launchUrlWithFeedback(
                      context: context,
                      url: youthSupportUrl,
                    ),
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_close,
          // The intro (2026-11-26): Welcome's paths all lead back here.
          onPressed: () => context.go(RouteNames.start),
        ),
      ],
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.title,
    required this.line,
    required this.onTap,
  });

  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      child: CardInkWell(
        onTap: onTap,
        margin: EdgeInsets.zero,
        elevation: 0.5,
        borderRadius: BorderRadiusTokens.xlAll,
        borderColor: Colors.transparent,
        color: scheme.surface,
        padding: EdgeInsets.all(Spacing.md.w),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.favorite_outline_rounded,
                size: IconSizes.md,
                color: flowAccent(context),
              ),
            ),
            SizedBox(width: Spacing.md.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: Spacing.sm.w),
            Icon(
              Icons.chevron_right_rounded,
              size: IconSizes.md,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
